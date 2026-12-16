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
"""

import json
import os
import socket
import threading
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())
CATALOGO_URL = os.environ.get("CATALOGO_URL", "http://catalogo:8000").rstrip("/")
TIEMPO_ESPERA_MS = int(os.environ.get("TIEMPO_ESPERA_MS", "2000"))
REINTENTOS = int(os.environ.get("REINTENTOS", "0"))

# El token de la operación administrativa. NO está en el código ni en la imagen:
# llega desde un Secret de Kubernetes, montado como variable de entorno. Si el
# Secret no está, la variable queda vacía y la operación se niega (paso 15).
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

    raise ErrorDependencia(ultimo_motivo, intentos)


class Manejador(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    # ---------------------------------------------------------------- utilidades

    def handle_one_request(self):
        """Se ejecuta una vez por petición, y ahí está el detalle importante.

        Una conexión HTTP/1.1 puede traer VARIAS peticiones seguidas
        (keep-alive), y Python reutiliza el mismo objeto manejador para todas.
        Si no se descarta aquí el identificador memorizado, la segunda petición
        de una conexión heredaría la correlación de la primera: dos operaciones
        distintas quedarían registradas bajo el mismo identificador y el
        rastreo del paso 10 mezclaría peticiones que no tienen nada que ver.

        Es un fallo silencioso: todo parece funcionar hasta que se intenta
        diagnosticar algo.
        """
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

    def _responder(self, codigo, cuerpo, correlacion):
        datos = json.dumps(cuerpo, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.send_header("X-Instancia", INSTANCIA)
        self.send_header("X-Correlacion", correlacion)
        self.end_headers()
        self.wfile.write(datos)

    def _leer_cuerpo(self):
        largo = int(self.headers.get("Content-Length") or 0)
        if largo == 0:
            return {}
        return json.loads(self.rfile.read(largo).decode("utf-8"))

    # -------------------------------------------------------------------- verbos

    def do_GET(self):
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
        """Borra todos los pedidos. Operación administrativa, protegida con token.

        Es una operación destructiva: borra el estado de todo el servicio. Hasta
        el paso 15 estuvo abierta, y era cómodo y era un agujero: cualquiera con
        acceso a la red interna podía vaciar el sistema sin acreditarse.
        """
        correlacion = self._correlacion()
        if self.path == "/api/pedidos":
            # Fallar cerrado: sin token configurado, la operación no existe. La
            # alternativa —dejar pasar porque falta la configuración— convierte
            # un despiste de despliegue en una puerta abierta.
            if not TOKEN_ADMIN:
                self._responder(503, {
                    "error": "operacion administrativa no configurada",
                    "detalle": "falta el Secret con TOKEN_ADMIN",
                }, correlacion)
                return

            cabecera = self.headers.get("Authorization", "")
            if cabecera != f"Bearer {TOKEN_ADMIN}":
                # 401 y no 403: 401 significa «no se ha acreditado»; 403, «se
                # acreditó, pero no tiene permiso». Aquí es lo primero.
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
        # El identificador de correlación va en CADA línea de registro. Es lo
        # que permite reconstruir el recorrido de una petición por los cuatro
        # servicios con un solo grep.
        print(f"[{INSTANCIA}] corr={self._correlacion()} {formato % args}", flush=True)


if __name__ == "__main__":
    servidor = ThreadingHTTPServer(("0.0.0.0", PUERTO), Manejador)
    print(f"[{INSTANCIA}] servicio-pedidos escuchando en el puerto {PUERTO}", flush=True)
    print(f"[{INSTANCIA}] catálogo en {CATALOGO_URL} · espera {TIEMPO_ESPERA_MS} ms · "
          f"reintentos {REINTENTOS}", flush=True)
    servidor.serve_forever()
