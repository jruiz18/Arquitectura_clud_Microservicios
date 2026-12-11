"""
observabilidad.py — biblioteca interna compartida
Laboratorio 04 · Arquitecturas cloud y microservicios · IBERO

QUÉ ES ESTE ARCHIVO Y POR QUÉ EXISTE
------------------------------------
En el Laboratorio 03, la función `llamar()` estaba escrita dos veces: una en el
catálogo y otra en pedidos. Los comentarios del código lo señalaban y decían que
en un proyecto real sería una biblioteca interna.

Este archivo es esa biblioteca. Los tres servicios lo copian en su imagen y lo
importan. Una sola implementación de las métricas y del registro, no tres.

EL PRECIO DE COMPARTIR CÓDIGO ENTRE SERVICIOS
---------------------------------------------
No es gratis, y conviene saberlo antes de hacerlo:

  - Cambiar este archivo obliga a RECONSTRUIR LAS TRES IMÁGENES. El acoplamiento
    que se quitó del código aparece en el proceso de despliegue.
  - Si un servicio necesita una versión distinta, hay que versionar la
    biblioteca, y entonces conviven varias versiones en producción.
  - Una biblioteca compartida que crece acaba arrastrando a todos los servicios
    a las mismas decisiones. Es una de las formas de llegar a un monolito
    distribuido sin darse cuenta.

La regla práctica: compartir código **técnico** (registro, métricas, clientes
HTTP) suele estar bien. Compartir código de **negocio** entre servicios casi
siempre es un error, porque elimina la independencia que justificaba separarlos.

QUÉ OFRECE
----------
    anotar(ruta, codigo, segundos)   registra una petición atendida
    anotar_fallo(dependencia)        registra un fallo al llamar a otro servicio
    texto_metricas(servicio)         devuelve las métricas en formato Prometheus
    registrar(...)                   escribe una línea de registro en JSON
    normalizar_ruta(ruta)            agrupa rutas con identificador variable
"""

import json
import threading
import time
from datetime import datetime, timezone

# ---------------------------------------------------------------- métricas
#
# Contadores en memoria. Se exponen en /metrics con el formato de texto de
# Prometheus, que es deliberadamente simple: una métrica por línea.
#
# POR QUÉ A MANO Y SIN BIBLIOTECA. El formato es tan sencillo que escribirlo
# enseña más que instalar un cliente, y mantiene el laboratorio sin
# dependencias. En producción se usaría `prometheus_client`, que además maneja
# correctamente los histogramas y los percentiles.
#
# POR QUÉ EN MEMORIA, Y QUÉ IMPLICA. Si el pod se reinicia, los contadores
# vuelven a cero. No es un defecto: es cómo funcionan las métricas de este
# tipo. El sistema de recolección las consulta cada pocos segundos y calcula
# las tasas; un reinicio se detecta porque el contador baja, y se trata como
# tal. Las métricas NO son el registro: no sirven para investigar un caso
# concreto, sirven para ver tendencias.

_peticiones = {}          # (ruta, codigo) -> cuenta
_duracion_suma = {}       # ruta -> segundos acumulados
_duracion_cuenta = {}     # ruta -> número de peticiones
_fallos = {}              # dependencia -> cuenta
_arranque = time.time()
_candado = threading.Lock()


def normalizar_ruta(ruta):
    """Agrupa las rutas que son la misma operación con distinto identificador.

    /api/productos/1 y /api/productos/2 son LA MISMA operación. Si se contaran
    por separado, la métrica crecería sin límite: una serie nueva por cada
    identificador que alguien consulte.

    Eso tiene nombre —**explosión de cardinalidad**— y es la forma más común de
    tumbar un sistema de métricas. Un atacante, o un cliente mal escrito, puede
    generar millones de series pidiendo identificadores inventados.

    La solución es sustituir la parte variable por un marcador:
        /api/productos/42  ->  /api/productos/{id}
    """
    if ruta.startswith("/api/productos/"):
        return "/api/productos/{id}"
    if ruta.startswith("/api/pedidos/"):
        return "/api/pedidos/{id}"
    if ruta.startswith("/api/contador/"):
        return "/api/contador/{clave}"
    # Cualquier otra cosa se agrupa en un cajón único, por el mismo motivo.
    if ruta not in ("/health", "/metrics", "/api/productos", "/api/pedidos",
                    "/api/visitas"):
        return "/otra"
    return ruta


def anotar(ruta, codigo, segundos):
    """Registra una petición atendida."""
    clave = (normalizar_ruta(ruta), str(codigo))
    with _candado:
        _peticiones[clave] = _peticiones.get(clave, 0) + 1
        r = clave[0]
        _duracion_suma[r] = _duracion_suma.get(r, 0.0) + segundos
        _duracion_cuenta[r] = _duracion_cuenta.get(r, 0) + 1


def anotar_fallo(dependencia):
    """Registra un fallo al llamar a otro servicio."""
    with _candado:
        _fallos[dependencia] = _fallos.get(dependencia, 0) + 1


def texto_metricas(servicio, extra=None):
    """Devuelve las métricas en el formato de texto de Prometheus.

    El formato tiene tres partes por métrica:
        # HELP nombre  descripción en lenguaje humano
        # TYPE nombre  counter | gauge | histogram
        nombre{etiqueta="valor"} numero

    `counter` solo sube (peticiones atendidas). `gauge` sube y baja (pods
    activos, memoria en uso). La distinción importa: sobre un counter se
    calculan tasas; sobre un gauge, no tendría sentido.
    """
    lineas = []

    with _candado:
        peticiones = dict(_peticiones)
        suma = dict(_duracion_suma)
        cuenta = dict(_duracion_cuenta)
        fallos = dict(_fallos)

    lineas.append("# HELP peticiones_total Peticiones HTTP atendidas por este servicio.")
    lineas.append("# TYPE peticiones_total counter")
    for (ruta, codigo), n in sorted(peticiones.items()):
        lineas.append(
            f'peticiones_total{{servicio="{servicio}",ruta="{ruta}",codigo="{codigo}"}} {n}')

    lineas.append("# HELP duracion_segundos_suma Segundos acumulados atendiendo peticiones.")
    lineas.append("# TYPE duracion_segundos_suma counter")
    for ruta, s in sorted(suma.items()):
        lineas.append(f'duracion_segundos_suma{{servicio="{servicio}",ruta="{ruta}"}} {s:.6f}')

    lineas.append("# HELP duracion_segundos_cuenta Peticiones medidas.")
    lineas.append("# TYPE duracion_segundos_cuenta counter")
    for ruta, n in sorted(cuenta.items()):
        lineas.append(f'duracion_segundos_cuenta{{servicio="{servicio}",ruta="{ruta}"}} {n}')

    # La división suma/cuenta da la LATENCIA MEDIA. Es un dato limitado y hay
    # que decirlo: la media esconde los casos lentos. Si 99 peticiones tardan
    # 10 ms y una tarda 10 s, la media son 110 ms y nadie ve el problema. Para
    # eso existen los percentiles (p95, p99), que necesitan un histograma.
    lineas.append("# HELP dependencia_fallos_total Fallos al llamar a otro servicio.")
    lineas.append("# TYPE dependencia_fallos_total counter")
    if not fallos:
        lineas.append(f'dependencia_fallos_total{{servicio="{servicio}",dependencia="ninguna"}} 0')
    for dep, n in sorted(fallos.items()):
        lineas.append(
            f'dependencia_fallos_total{{servicio="{servicio}",dependencia="{dep}"}} {n}')

    lineas.append("# HELP tiempo_en_pie_segundos Segundos desde que arrancó este proceso.")
    lineas.append("# TYPE tiempo_en_pie_segundos gauge")
    lineas.append(f'tiempo_en_pie_segundos{{servicio="{servicio}"}} {time.time() - _arranque:.1f}')

    # Métricas propias de cada servicio: el contador expone su total, pedidos
    # expone cuántos pedidos tiene. Se pasan como diccionario.
    if extra:
        for nombre, (valor, ayuda, tipo) in sorted(extra.items()):
            lineas.append(f"# HELP {nombre} {ayuda}")
            lineas.append(f"# TYPE {nombre} {tipo}")
            lineas.append(f'{nombre}{{servicio="{servicio}"}} {valor}')

    return "\n".join(lineas) + "\n"


# ---------------------------------------------------------------- registro
#
# POR QUÉ JSON Y NO TEXTO CORRIDO.
#
# En el Laboratorio 03 los registros eran así:
#     [catalogo-7c9d] corr=abc123 "GET /api/productos HTTP/1.1" 200 -
#
# Se leen bien con los ojos y se buscan con grep. Pero no se pueden CONSULTAR.
# No hay forma de preguntar «¿cuántas peticiones tardaron más de 500 ms?» sin
# escribir una expresión regular frágil.
#
# En JSON, cada línea es un objeto con campos nombrados. Un recolector de
# registros —Loki, Elasticsearch, CloudWatch— los indexa y permite consultas
# reales. El precio es que son menos agradables de leer a ojo; para eso existe
# `jq`, y el laboratorio enseña a usarlo.
#
# UNA LÍNEA POR OBJETO, sin saltos dentro. Es el formato "JSON lines". Los
# recolectores leen línea a línea; un objeto repartido en varias líneas se
# rompe.

def registrar(servicio, instancia, correlacion, metodo, ruta, codigo,
              segundos, **campos):
    """Escribe una línea de registro estructurado en la salida estándar.

    En un contenedor, la salida estándar ES el registro: no se escribe en
    archivos. El motor de contenedores la recoge y `kubectl logs` la lee.
    Escribir en un archivo dentro del contenedor es un error clásico: el
    archivo desaparece con el pod y nadie lo recoge.
    """
    linea = {
        "ts": datetime.now(timezone.utc).isoformat(timespec="milliseconds"),
        "servicio": servicio,
        "instancia": instancia,
        "corr": correlacion,
        "metodo": metodo,
        "ruta": ruta,
        "codigo": codigo,
        "ms": round(segundos * 1000, 2),
    }
    linea.update(campos)
    # ensure_ascii=False conserva los acentos; separators sin espacios ahorra
    # bytes, que a millones de líneas se notan en la factura de almacenamiento.
    print(json.dumps(linea, ensure_ascii=False, separators=(",", ":")), flush=True)
