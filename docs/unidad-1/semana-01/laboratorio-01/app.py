"""
Servicio de catálogo — Laboratorio 01
Arquitecturas cloud y microservicios · Maestría en Ingeniería de Software · IBERO

Microservicio mínimo construido solo con la biblioteca estándar de Python.
No requiere instalar dependencias: así el laboratorio se concentra en los
conceptos de contenerización y no en la gestión de paquetes.

Endpoints:
    GET  /health         Estado del servicio e identificación de la instancia
    GET  /api/productos  Catálogo de productos (estado de solo lectura)
    GET  /api/visitas    Contador de visitas EN MEMORIA  <-- estado local
    POST /api/visitas    Incrementa el contador de visitas
"""

import json
import os
import socket
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())

# Estado de solo lectura: idéntico en todas las réplicas.
PRODUCTOS = [
    {"id": 1, "nombre": "Teclado mecánico", "precio": 249000},
    {"id": 2, "nombre": "Monitor 27 pulgadas", "precio": 1150000},
    {"id": 3, "nombre": "Audífonos con cancelación de ruido", "precio": 680000},
]

# Estado mutable EN MEMORIA.
# Es deliberadamente incorrecto para una aplicación cloud: cada réplica
# mantiene su propio contador y el valor se pierde al reiniciar el contenedor.
# El paso 6 del laboratorio consiste en comprobarlo.
visitas = 0


class Manejador(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def _responder(self, codigo, cuerpo):
        datos = json.dumps(cuerpo, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(datos)))
        self.send_header("X-Instancia", INSTANCIA)
        self.end_headers()
        self.wfile.write(datos)

    def do_GET(self):
        global visitas
        if self.path == "/health":
            self._responder(200, {"estado": "ok", "instancia": INSTANCIA})
        elif self.path == "/api/productos":
            self._responder(200, {"instancia": INSTANCIA, "productos": PRODUCTOS})
        elif self.path == "/api/visitas":
            self._responder(200, {"instancia": INSTANCIA, "visitas": visitas})
        else:
            self._responder(404, {"error": "recurso no encontrado", "ruta": self.path})

    def do_POST(self):
        global visitas
        if self.path == "/api/visitas":
            visitas += 1
            self._responder(201, {"instancia": INSTANCIA, "visitas": visitas})
        else:
            self._responder(404, {"error": "recurso no encontrado", "ruta": self.path})

    def log_message(self, formato, *args):
        # Registro en consola: en un contenedor, la salida estándar ES el log.
        print(f"[{INSTANCIA}] {formato % args}", flush=True)


if __name__ == "__main__":
    servidor = ThreadingHTTPServer(("0.0.0.0", PUERTO), Manejador)
    print(f"[{INSTANCIA}] servicio-catalogo escuchando en el puerto {PUERTO}", flush=True)
    servidor.serve_forever()
