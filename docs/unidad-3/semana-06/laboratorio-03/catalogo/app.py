"""
servicio-catalogo v2 — Laboratorio 03
Arquitecturas cloud y microservicios · Maestría en Ingeniería de Software · IBERO

QUÉ CAMBIA RESPECTO AL LABORATORIO 01
-------------------------------------
Una sola cosa, y es la importante: EL CONTADOR YA NO VIVE AQUÍ.

    Laboratorio 01 y 02          Laboratorio 03
    -------------------          --------------
    visitas = 0                  (no existe)
    visitas += 1                 pide a servicio-contador que incremente
    devuelve su propio número    devuelve el número que le dio el contador

Consecuencia: las tres réplicas del catálogo informan el MISMO total, porque
ninguna de ellas lo guarda. Es el arreglo del defecto que arrastramos desde la
Semana 2.

Consecuencia secundaria, y es el tema de esta semana: el catálogo ahora DEPENDE
de otro servicio por la red. Ha ganado corrección y ha perdido autonomía. Si el
contador no responde, el catálogo tiene que decidir qué hacer. Los pasos 7 y 8
del laboratorio tratan de esa decisión.

ENDPOINTS
---------
    GET  /health                 Estado del servicio e identificación de la instancia
    GET  /api/productos          Catálogo completo
    GET  /api/productos/<id>     Un producto, o 404 si no existe
    GET  /api/visitas            Consulta el contador (preguntando al contador)
    POST /api/visitas            Incrementa el contador (pidiéndoselo al contador)

VARIABLES DE ENTORNO
--------------------
    PUERTO            Puerto de escucha. Por omisión 8000.
    INSTANCIA         Nombre con el que el servicio se identifica.
    CONTADOR_URL      Dirección base del servicio-contador.
                      Por omisión http://contador:8000
    TIEMPO_ESPERA_MS  Milisegundos que se espera al contador antes de rendirse.
                      Por omisión 2000.
    REINTENTOS        Cuántas veces se vuelve a intentar una llamada fallida.
                      Por omisión 0 (ninguno).
"""

import json
import os
import socket
import urllib.error
import urllib.request
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())
CONTADOR_URL = os.environ.get("CONTADOR_URL", "http://contador:8000").rstrip("/")
TIEMPO_ESPERA_MS = int(os.environ.get("TIEMPO_ESPERA_MS", "2000"))
REINTENTOS = int(os.environ.get("REINTENTOS", "0"))

# Estado de solo lectura: idéntico en todas las réplicas, igual que antes.
PRODUCTOS = [
    {"id": 1, "nombre": "Teclado mecánico", "precio": 249000},
    {"id": 2, "nombre": "Monitor 27 pulgadas", "precio": 1150000},
    {"id": 3, "nombre": "Audífonos con cancelación de ruido", "precio": 680000},
]


class ErrorDependencia(Exception):
    """La llamada a otro servicio no se pudo completar.

    Tiene nombre propio a propósito: un fallo de un servicio del que dependemos
    no es lo mismo que un error nuestro, y no se debe informar con el mismo
    código de estado. Ver el método _responder_error_dependencia.
    """

    def __init__(self, motivo, intentos, codigo=None):
        super().__init__(motivo)
        self.motivo = motivo
        self.intentos = intentos
        # None = no hubo respuesta (red o espera agotada).
        # Un número = el otro servicio respondió con ese código de error.
        self.codigo = codigo


def llamar(metodo, url, correlacion, cuerpo=None):
    """Llama a otro servicio por HTTP, con tiempo de espera y reintentos.

    Esta función es el corazón conceptual del laboratorio. Tres decisiones
    están tomadas aquí, y cada una se puede observar en los pasos 6 a 8:

    1. TIEMPO DE ESPERA. Nunca se espera indefinidamente. Sin esto, un servicio
       lento deja de ser un problema suyo y se convierte en un problema nuestro:
       nuestros hilos se quedan bloqueados esperándole.

    2. REINTENTOS. Un fallo de red puede ser momentáneo. Reintentar tiene
       sentido... y también tiene un precio: si la operación no es idempotente,
       un reintento puede duplicar trabajo. El paso 8 lo demuestra.

    3. CORRELACIÓN. El identificador de la petición original viaja en una
       cabecera. Así los registros de los cuatro servicios se pueden empalmar.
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
            # o un 400 no sirve de nada: la respuesta será la misma.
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
        """Identificador de la petición. Si no viene, lo creamos nosotros.

        Quien primero recibe la petición del usuario es quien lo inventa; a
        partir de ahí solo se propaga. Se memoriza en _corr para que dé el
        mismo valor si se consulta varias veces, y para que log_message()
        pueda escribirlo: sin eso, los registros de los cuatro servicios no se
        pueden empalmar y el rastreo del Laboratorio 04 no funciona.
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

    def _responder_error_dependencia(self, e, correlacion):
        """Informa un fallo de una dependencia con 503, no con 500.

        La diferencia importa y es materia de examen:
          500 = me equivoqué yo.
          503 = yo estoy bien, pero algo de lo que dependo no está disponible.
        Un cliente bien escrito reintenta un 503 y no reintenta un 500.
        """
        self._responder(503, {
            "error": "dependencia no disponible",
            "dependencia": "servicio-contador",
            "motivo": e.motivo,
            "intentos": e.intentos,
            "instancia": INSTANCIA,
        }, correlacion)

    def _producto(self, texto_id):
        try:
            identificador = int(texto_id)
        except ValueError:
            return None
        for p in PRODUCTOS:
            if p["id"] == identificador:
                return p
        return None

    # -------------------------------------------------------------------- verbos

    def do_GET(self):
        correlacion = self._correlacion()

        if self.path == "/health":
            # La sonda NO consulta al contador. Si lo hiciera, una caída del
            # contador haría que Kubernetes reiniciara el catálogo, que está
            # perfectamente sano. Un fallo de una dependencia se informa en la
            # respuesta, no en la sonda de vida.
            self._responder(200, {"estado": "ok", "instancia": INSTANCIA}, correlacion)
            return

        if self.path == "/api/productos":
            self._responder(200, {"instancia": INSTANCIA, "productos": PRODUCTOS},
                            correlacion)
            return

        if self.path.startswith("/api/productos/"):
            producto = self._producto(self.path.rsplit("/", 1)[-1])
            if producto is None:
                self._responder(404, {"error": "producto no encontrado",
                                      "instancia": INSTANCIA}, correlacion)
            else:
                self._responder(200, {"instancia": INSTANCIA, "producto": producto},
                                correlacion)
            return

        if self.path == "/api/visitas":
            try:
                r = llamar("GET", f"{CONTADOR_URL}/api/contador/visitas", correlacion)
            except ErrorDependencia as e:
                self._responder_error_dependencia(e, correlacion)
                return
            self._responder(200, {"instancia": INSTANCIA, "visitas": r["valor"],
                                  "contador": r["instancia"]}, correlacion)
            return

        self._responder(404, {"error": "recurso no encontrado", "ruta": self.path},
                        correlacion)

    def do_POST(self):
        correlacion = self._correlacion()

        if self.path == "/api/visitas":
            try:
                r = llamar("POST", f"{CONTADOR_URL}/api/contador/visitas", correlacion)
            except ErrorDependencia as e:
                self._responder_error_dependencia(e, correlacion)
                return
            self._responder(201, {"instancia": INSTANCIA, "visitas": r["valor"],
                                  "contador": r["instancia"]}, correlacion)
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
    print(f"[{INSTANCIA}] servicio-catalogo v2 escuchando en el puerto {PUERTO}", flush=True)
    print(f"[{INSTANCIA}] contador en {CONTADOR_URL} · espera {TIEMPO_ESPERA_MS} ms · "
          f"reintentos {REINTENTOS}", flush=True)
    servidor.serve_forever()
