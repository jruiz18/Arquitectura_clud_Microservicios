"""
servicio-contador — Laboratorio 03
Arquitecturas cloud y microservicios · Maestría en Ingeniería de Software · IBERO

QUÉ RESUELVE ESTE SERVICIO
--------------------------
En los Laboratorios 01 y 02 el contador de visitas vivía en la memoria de cada
réplica del catálogo. Resultado: tres réplicas, tres contadores distintos, y
ningún sitio donde consultar el total.

Este servicio existe para arreglarlo. El contador deja de estar en el catálogo y
pasa a tener UN SOLO DUEÑO: este servicio, desplegado con UNA SOLA réplica. El
catálogo ya no cuenta; pregunta.

HONESTIDAD SOBRE LA LIMITACIÓN
------------------------------
Este servicio guarda los contadores en memoria y corre con una sola réplica. Eso
basta para que todas las réplicas del catálogo informen el mismo número, que es
el punto arquitectónico del laboratorio.

Pero NO es lo que se usa en producción, y conviene saber por qué:

  - Si este pod se reinicia, los contadores vuelven a cero.
  - No se puede escalar a dos réplicas: volverían dos contadores distintos.
  - Es un punto único de fallo.

En un sistema real este papel lo hace una base de datos o un almacén como Redis,
que persisten en disco y se replican. Aquí usamos un servicio propio para no
añadir dependencias de instalación al laboratorio. El paso de análisis le pide
justamente razonar sobre esta diferencia.

ENDPOINTS
---------
    GET  /health                  Estado del servicio
    GET  /api/contador/<clave>    Valor actual de un contador
    POST /api/contador/<clave>    Incrementa en 1 y devuelve el valor nuevo

VARIABLES DE ENTORNO
--------------------
    PUERTO       Puerto de escucha. Por omisión 8000.
    INSTANCIA    Nombre con el que el servicio se identifica.
    RETARDO_MS   Milisegundos de espera artificial antes de responder.
                 Por omisión 0. Sirve para provocar tiempos de espera
                 agotados en el paso 7 del laboratorio.
"""

import json
import os
import socket
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())
RETARDO_MS = int(os.environ.get("RETARDO_MS", "0"))

# El estado mutable de todo el sistema vive aquí, y solo aquí.
_contadores = {}

# Un candado: varias peticiones pueden llegar a la vez y el incremento
# debe ser atómico. Sin esto, dos peticiones simultáneas pueden leer el
# mismo valor y escribir el mismo resultado, perdiendo un incremento.
_candado = threading.Lock()


class Manejador(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    # ---------------------------------------------------------------- utilidades

    def _correlacion(self):
        """Identificador que acompaña una petición a través de todos los servicios.

        Si quien nos llama ya trae uno, lo conservamos. Así una misma petición
        del usuario se puede seguir por los registros de los cuatro servicios.
        """
        return self.headers.get("X-Correlacion", "-")

    def _responder(self, codigo, cuerpo):
        datos = json.dumps(cuerpo, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.send_header("X-Instancia", INSTANCIA)
        self.send_header("X-Correlacion", self._correlacion())
        self.end_headers()
        self.wfile.write(datos)

    def _clave(self):
        """Extrae la clave de una ruta como /api/contador/visitas."""
        partes = self.path.strip("/").split("/")
        if len(partes) == 3 and partes[0] == "api" and partes[1] == "contador":
            return partes[2]
        return None

    def _esperar_si_toca(self):
        """Retardo artificial, para poder provocar fallos a propósito."""
        if RETARDO_MS > 0:
            time.sleep(RETARDO_MS / 1000.0)

    # -------------------------------------------------------------------- verbos

    def do_GET(self):
        if self.path == "/health":
            # La sonda de salud NO espera el retardo artificial: si lo hiciera,
            # Kubernetes mataría el pod cada vez que simulamos lentitud.
            self._responder(200, {"estado": "ok", "instancia": INSTANCIA,
                                  "contadores": len(_contadores)})
            return

        clave = self._clave()
        if clave is None:
            self._responder(404, {"error": "recurso no encontrado", "ruta": self.path})
            return

        self._esperar_si_toca()
        with _candado:
            valor = _contadores.get(clave, 0)
        self._responder(200, {"instancia": INSTANCIA, "clave": clave, "valor": valor})

    def do_POST(self):
        clave = self._clave()
        if clave is None:
            self._responder(404, {"error": "recurso no encontrado", "ruta": self.path})
            return

        self._esperar_si_toca()
        with _candado:
            _contadores[clave] = _contadores.get(clave, 0) + 1
            valor = _contadores[clave]
        self._responder(201, {"instancia": INSTANCIA, "clave": clave, "valor": valor})

    def log_message(self, formato, *args):
        print(f"[{INSTANCIA}] corr={self._correlacion()} {formato % args}", flush=True)


if __name__ == "__main__":
    servidor = ThreadingHTTPServer(("0.0.0.0", PUERTO), Manejador)
    print(f"[{INSTANCIA}] servicio-contador escuchando en el puerto {PUERTO}", flush=True)
    if RETARDO_MS:
        print(f"[{INSTANCIA}] AVISO: retardo artificial de {RETARDO_MS} ms activo", flush=True)
    servidor.serve_forever()
