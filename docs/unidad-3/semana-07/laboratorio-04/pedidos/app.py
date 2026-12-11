"""
servicio-pedidos — Laboratorio 03
Arquitecturas cloud y microservicios · Maestría en Ingeniería de Software · IBERO

QUÉ HACE ESTE SERVICIO
----------------------
Registra pedidos. Para aceptar uno necesita saber que el producto existe y
cuánto cuesta, y esa información no la tiene: la tiene el catálogo. Así que
pregunta.

Con esto el sistema deja de ser «un servicio replicado» y pasa a ser una
aplicación distribuida de verdad: hay servicios que dependen de otros servicios
para poder responder.

POR QUÉ ESTE SERVICIO ES EL INTERESANTE
---------------------------------------
Crear un pedido es una operación que CAMBIA ESTADO. Eso lo hace distinto de
consultar un catálogo, y hace que el reintento automático pase de ser una buena
idea a ser peligroso:

    Pedidos llama al catálogo.
    El catálogo responde, pero la respuesta se pierde en la red.
    Pedidos cree que falló y reintenta.
    Resultado: dos pedidos donde el usuario pidió uno.

La defensa es la IDEMPOTENCIA: el cliente manda una cabecera
Idempotency-Key, y si llega dos veces la misma clave, se devuelve el pedido
que ya se creó en lugar de crear otro. El paso 8 del laboratorio lo demuestra
primero sin la cabecera y después con ella.

DEFECTO QUE SE DEJA A PROPÓSITO
-------------------------------
Los pedidos se guardan EN MEMORIA, en una sola réplica. Es el mismo defecto que
el contador tenía en el Laboratorio 01, y aquí no está arreglado.

No es un descuido: es el punto de partida de la Actividad 6. Arreglarlo —y
justificar cómo— es parte de lo que se evalúa. El análisis del laboratorio le
pide identificarlo por su cuenta.

ENDPOINTS
---------
    GET  /health              Estado del servicio
    GET  /api/pedidos         Lista de pedidos registrados
    GET  /api/pedidos/<id>    Un pedido, o 404
    POST /api/pedidos         Crea un pedido
                              Cuerpo: {"producto_id": 1, "cantidad": 2}
                              Cabecera opcional: Idempotency-Key

VARIABLES DE ENTORNO
--------------------
    PUERTO            Puerto de escucha. Por omisión 8000.
    INSTANCIA         Nombre con el que el servicio se identifica.
    CATALOGO_URL      Dirección base del servicio-catalogo.
                      Por omisión http://catalogo:8000
    TIEMPO_ESPERA_MS  Milisegundos que se espera al catálogo. Por omisión 2000.
    REINTENTOS        Cuántas veces se reintenta una llamada fallida.
                      Por omisión 0.

CAMBIO RESPECTO AL LABORATORIO 03
---------------------------------
Se le ha añadido observabilidad, y nada más: la lógica es la misma.

  - Registro en JSON, una linea por peticion, con la duracion medida.
  - Endpoint /metrics en formato de texto de Prometheus.
  - El codigo de ambas cosas vive en `observabilidad.py`, una biblioteca
    interna que los tres servicios comparten, en lugar de estar escrita tres
    veces.

El Laboratorio 04 trata de poder RESPONDER PREGUNTAS sobre el sistema. Hasta
ahora se podia ver si funcionaba; ahora se puede medir cuanto tarda, cuanto
consume y cuanto cuesta.
"""

import json
import os
import socket
import threading
import time
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

# Biblioteca interna compartida por los tres servicios. El Dockerfile la
# copia junto a app.py, así que se importa por su nombre sin más.
import observabilidad as obs

# De quién depende este servicio. Es la etiqueta de la métrica de fallos.
DEPENDENCIA = "catalogo"
SERVICIO = "pedidos"
PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())
CATALOGO_URL = os.environ.get("CATALOGO_URL", "http://catalogo:8000").rstrip("/")
TIEMPO_ESPERA_MS = int(os.environ.get("TIEMPO_ESPERA_MS", "2000"))
REINTENTOS = int(os.environ.get("REINTENTOS", "0"))

# Token para las operaciones administrativas. Viene de un Secret de Kubernetes,
# NO del codigo ni de la imagen. Si esta vacio, la operacion queda cerrada:
# un secreto ausente debe denegar, nunca permitir. Es la diferencia entre
# "fallar cerrado" y "fallar abierto", y la segunda es como se filtran los datos.
TOKEN_ADMIN = os.environ.get("TOKEN_ADMIN", "")

# Estado en memoria. Ver «DEFECTO QUE SE DEJA A PROPÓSITO», arriba.
_pedidos = []
_por_clave_idempotencia = {}
_candado = threading.Lock()


class ErrorDependencia(Exception):
    """La llamada a otro servicio no se pudo completar.

    El atributo `codigo` distingue dos situaciones que NO son lo mismo:

      codigo = None  ->  no hubo respuesta: la red falló o se agotó la espera.
                         No sabemos nada. Procede un 503 hacia nuestro cliente.
      codigo = 404   ->  el otro servicio respondió, y respondió que no existe.
                         Eso no es una avería: es un dato. Procede un 404.

    Confundir las dos es uno de los errores más comunes al integrar servicios:
    acaba informando «servicio no disponible» cuando en realidad el usuario
    pidió algo que no existe.
    """

    def __init__(self, motivo, intentos, codigo=None):
        super().__init__(motivo)
        self.motivo = motivo
        self.intentos = intentos
        self.codigo = codigo


def llamar(metodo, url, correlacion, cuerpo=None):
    """Igual que la del catálogo, a propósito.

    Está duplicada en los dos servicios en lugar de vivir en una biblioteca
    compartida. Es una decisión consciente del laboratorio: cada servicio se
    construye en su propia imagen, sin dependencias de código ajeno. En un
    proyecto real esta función sería una biblioteca interna o un cliente
    generado desde el contrato OpenAPI, y el análisis le pregunta por esa
    diferencia.
    """
    intentos = 0
    ultimo_motivo = "desconocido"
    datos = json.dumps(cuerpo).encode("utf-8") if cuerpo is not None else None

    while intentos <= REINTENTOS:
        intentos += 1
        peticion = urllib.request.Request(url, data=datos, method=metodo)
        peticion.add_header("X-Correlacion", correlacion)
        if datos is not None:
            peticion.add_header("Content-Type", "application/json")
        try:
            with urllib.request.urlopen(peticion, timeout=TIEMPO_ESPERA_MS / 1000.0) as r:
                return json.loads(r.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            # El otro servicio respondió, pero con un error. Reintentar un 404
            # o un 400 no sirve: la respuesta sería la misma. Se corta aquí.
            # Un 4xx del otro servicio es un dato, no una avería: no cuenta como
            # fallo de dependencia. Un 5xx sí: el otro servicio está roto.
            if e.code >= 500:
                obs.anotar_fallo(DEPENDENCIA)
            raise ErrorDependencia(f"HTTP {e.code} desde {url}", intentos, e.code)
        except socket.timeout:
            ultimo_motivo = f"tiempo de espera agotado ({TIEMPO_ESPERA_MS} ms)"
        except urllib.error.URLError as e:
            motivo = getattr(e, "reason", e)
            if isinstance(motivo, socket.timeout):
                ultimo_motivo = f"tiempo de espera agotado ({TIEMPO_ESPERA_MS} ms)"
            else:
                ultimo_motivo = f"no se pudo conectar: {motivo}"
        except OSError as e:
            ultimo_motivo = f"error de red: {e}"

        print(f"[{INSTANCIA}] corr={correlacion} intento {intentos} fallido "
              f"contra {url}: {ultimo_motivo}", flush=True)

    # Se agotaron los intentos. Se anota el fallo ANTES de lanzar la excepción,
    # porque quien la recibe puede decidir no informarla al cliente (por ejemplo
    # devolviendo un valor por defecto) y entonces el fallo quedaría invisible.
    obs.anotar_fallo(DEPENDENCIA)
    raise ErrorDependencia(ultimo_motivo, intentos)


class Manejador(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    # ---------------------------------------------------------------- utilidades

    def handle_one_request(self):
        """Se ejecuta una vez por petición. Prepara el cronómetro y el identificador.

        Una conexión HTTP/1.1 puede traer varias peticiones seguidas
        (keep-alive) y Python reutiliza el mismo objeto manejador para todas.
        Hay que reiniciar las dos cosas aquí:

          - `_inicio`: si no, todas las peticiones de una conexión medirían el
            tiempo desde la primera, y las duraciones serían absurdas.
          - `_corr`: si no, la segunda petición heredaría la correlación de la
            primera y el rastreo mezclaría operaciones distintas.

        Los dos son fallos silenciosos: nada se rompe, los datos simplemente
        mienten.
        """
        self._inicio = time.perf_counter()
        self._corr = None
        super().handle_one_request()

    def _correlacion(self):
        """Identificador de la petición, estable durante toda su atención.

        Se memoriza en el atributo _corr para dos motivos:
          - si se consulta varias veces, debe dar el MISMO valor;
          - log_message() lo necesita, y se ejecuta después de responder.
        """
        if getattr(self, "_corr", None) is None:
            self._corr = self.headers.get("X-Correlacion") or uuid.uuid4().hex[:12]
        return self._corr

    def _texto(self, codigo, cuerpo):
        """Responde texto plano. Lo usa /metrics.

        Las metricas NO van en JSON: Prometheus espera su propio formato de
        texto, una metrica por linea. Es uno de los pocos sitios donde el
        formato lo impone la herramienta que consume, no quien produce.
        """
        datos = cuerpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "text/plain; version=0.0.4; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.send_header("X-Instancia", INSTANCIA)
        self.end_headers()
        self.wfile.write(datos)
        self._observar(codigo)

    def _observar(self, codigo, **campos):
        """Anota la métrica y escribe la línea de registro. Una sola vez por respuesta.

        Se llama desde _responder, que es el único sitio por el que sale una
        respuesta. Si hubiera dos caminos de salida, habría que acordarse de
        anotar en los dos, y antes o después alguien se olvidaría.
        """
        segundos = time.perf_counter() - getattr(self, "_inicio", time.perf_counter())
        obs.anotar(self.path, codigo, segundos)
        obs.registrar(SERVICIO, INSTANCIA, self._correlacion(), self.command,
                      self.path, codigo, segundos, **campos)

    def _responder(self, codigo, cuerpo, correlacion):
        datos = json.dumps(cuerpo, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.send_header("X-Instancia", INSTANCIA)
        self.send_header("X-Correlacion", correlacion)
        self.end_headers()
        self.wfile.write(datos)
        self._observar(codigo)

    def _leer_cuerpo(self):
        largo = int(self.headers.get("Content-Length") or 0)
        if largo == 0:
            return {}
        return json.loads(self.rfile.read(largo).decode("utf-8"))

    # -------------------------------------------------------------------- verbos

    def do_GET(self):
        if self.path == "/metrics":
            with _candado:
                total = len(_pedidos)
                valor = sum(p["total"] for p in _pedidos)
            self._texto(200, obs.texto_metricas(SERVICIO, {
                "pedidos_registrados": (total,
                    "Pedidos guardados en ESTA replica. Ojo: en memoria.", "gauge"),
                "pedidos_valor_total": (valor,
                    "Suma del valor de los pedidos de esta replica, en pesos.", "gauge"),
            }))
            return

        correlacion = self._correlacion()

        if self.path == "/health":
            with _candado:
                total = len(_pedidos)
            self._responder(200, {"estado": "ok", "instancia": INSTANCIA,
                                  "pedidos": total}, correlacion)
            return

        if self.path == "/api/pedidos":
            with _candado:
                copia = list(_pedidos)
            self._responder(200, {"instancia": INSTANCIA, "total": len(copia),
                                  "pedidos": copia}, correlacion)
            return

        if self.path.startswith("/api/pedidos/"):
            buscado = self.path.rsplit("/", 1)[-1]
            with _candado:
                encontrado = next((p for p in _pedidos if p["id"] == buscado), None)
            if encontrado is None:
                self._responder(404, {"error": "pedido no encontrado",
                                      "instancia": INSTANCIA}, correlacion)
            else:
                self._responder(200, {"instancia": INSTANCIA, "pedido": encontrado},
                                correlacion)
            return

        self._responder(404, {"error": "recurso no encontrado", "ruta": self.path},
                        correlacion)

    def do_POST(self):
        correlacion = self._correlacion()

        if self.path != "/api/pedidos":
            self._responder(404, {"error": "recurso no encontrado", "ruta": self.path},
                            correlacion)
            return

        # ---- 1. Leer y validar la petición -----------------------------------
        try:
            cuerpo = self._leer_cuerpo()
        except (ValueError, json.JSONDecodeError):
            self._responder(400, {"error": "el cuerpo no es JSON válido"}, correlacion)
            return

        producto_id = cuerpo.get("producto_id")
        cantidad = cuerpo.get("cantidad", 1)

        if not isinstance(producto_id, int):
            self._responder(400, {"error": "falta producto_id, o no es un número entero",
                                  "recibido": cuerpo}, correlacion)
            return
        if not isinstance(cantidad, int) or cantidad < 1:
            self._responder(400, {"error": "cantidad debe ser un entero mayor o igual a 1",
                                  "recibido": cantidad}, correlacion)
            return

        # ---- 2. Idempotencia: ¿ya atendimos esta misma petición? --------------
        clave = self.headers.get("Idempotency-Key")
        if clave:
            with _candado:
                ya_existe = _por_clave_idempotencia.get(clave)
            if ya_existe is not None:
                # No se crea nada. Se devuelve el pedido que ya se creó.
                # 200, no 201: no hemos creado un recurso en esta llamada.
                self._responder(200, {"instancia": INSTANCIA, "pedido": ya_existe,
                                      "repetido": True,
                                      "nota": "clave de idempotencia ya usada; "
                                              "no se creó un pedido nuevo"},
                                correlacion)
                return

        # ---- 3. Preguntar al catálogo ----------------------------------------
        try:
            r = llamar("GET", f"{CATALOGO_URL}/api/productos/{producto_id}", correlacion)
        except ErrorDependencia as e:
            if e.codigo == 404:
                # El catálogo SÍ respondió: ese producto no existe. Es culpa de
                # la petición, no del sistema. 404, no 503.
                self._responder(404, {
                    "error": "el producto no existe en el catálogo",
                    "producto_id": producto_id,
                    "instancia": INSTANCIA,
                }, correlacion)
                return
            # No hubo respuesta. No sabemos si el producto existe, así que NO
            # creamos el pedido: aceptarlo sin validarlo sería inventarse un dato.
            self._responder(503, {
                "error": "no se pudo validar el producto",
                "dependencia": "servicio-catalogo",
                "motivo": e.motivo,
                "intentos": e.intentos,
                "instancia": INSTANCIA,
            }, correlacion)
            return

        if "producto" not in r:
            self._responder(422, {"error": "respuesta inesperada del catálogo",
                                  "recibido": r}, correlacion)
            return

        producto = r["producto"]

        # ---- 4. Crear el pedido ----------------------------------------------
        pedido = {
            "id": uuid.uuid4().hex[:8],
            "producto_id": producto["id"],
            "producto_nombre": producto["nombre"],
            "cantidad": cantidad,
            "precio_unitario": producto["precio"],
            "total": producto["precio"] * cantidad,
            "creado": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "atendido_por": INSTANCIA,
            "catalogo_consultado": r.get("instancia", "?"),
            "correlacion": correlacion,
        }

        with _candado:
            _pedidos.append(pedido)
            if clave:
                _por_clave_idempotencia[clave] = pedido

        self._responder(201, {"instancia": INSTANCIA, "pedido": pedido}, correlacion)

    def do_DELETE(self):
        """Borra todos los pedidos. Operacion administrativa, protegida con token.

        En el Laboratorio 03 esta ruta estaba abierta. Era comodo y era un
        agujero: cualquiera con acceso a la red interna podia borrar todos los
        pedidos del sistema sin acreditarse.

        Ahora exige una cabecera Authorization con un token que llega desde un
        Secret de Kubernetes. El token NO esta en el codigo ni en la imagen.
        """
        correlacion = self._correlacion()

        if self.path == "/api/pedidos":
            # Fallar cerrado: sin token configurado, la operacion no existe.
            if not TOKEN_ADMIN:
                self._responder(503, {
                    "error": "operacion administrativa no configurada",
                    "detalle": "falta el Secret con TOKEN_ADMIN",
                }, correlacion)
                return

            cabecera = self.headers.get("Authorization", "")
            if cabecera != f"Bearer {TOKEN_ADMIN}":
                # 401 y no 403: 401 significa "no se ha acreditado"; 403,
                # "se acredito, pero no tiene permiso". Aqui es lo primero.
                self._responder(401, {
                    "error": "se requiere autorizacion",
                    "como": "cabecera Authorization: Bearer <token>",
                }, correlacion)
                return

            with _candado:
                borrados = len(_pedidos)
                _pedidos.clear()
                _por_clave_idempotencia.clear()
            self._responder(200, {"instancia": INSTANCIA, "borrados": borrados},
                            correlacion)
            return
        self._responder(404, {"error": "recurso no encontrado", "ruta": self.path},
                        correlacion)

    def log_message(self, formato, *args):
        """Silenciado a propósito.

        El registro lo escribe ahora `_observar`, en JSON y con la duración
        medida. Si se dejara el registro por omisión de Python, cada petición
        saldría dos veces: una en JSON y otra en texto corrido.
        """
        return


if __name__ == "__main__":
    servidor = ThreadingHTTPServer(("0.0.0.0", PUERTO), Manejador)
    print(f"[{INSTANCIA}] servicio-pedidos escuchando en el puerto {PUERTO}", flush=True)
    print(f"[{INSTANCIA}] catálogo en {CATALOGO_URL} · espera {TIEMPO_ESPERA_MS} ms · "
          f"reintentos {REINTENTOS}", flush=True)
    servidor.serve_forever()
