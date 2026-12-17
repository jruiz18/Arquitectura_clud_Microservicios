# Archivos del Laboratorio 03

Código y manifiestos del sistema de cuatro servicios. La guía paso a paso está en
[`03-laboratorio-03-comunicacion.md`](../03-laboratorio-03-comunicacion.md), y cubre **las
Semanas 6 y 7**: los pasos 0 a 12 en la primera y los pasos 13 a 20 en la segunda, sobre este
mismo sistema.

## Qué hay aquí

| Carpeta o archivo | Contenido |
|---|---|
| [`ARRANQUE.md`](ARRANQUE.md) | **Hoja de arranque.** En qué orden encender todo al empezar una sesión y qué hacer con las cuatro trampas conocidas. |
| `contador/` | `servicio-contador`: el único dueño del estado mutable. 1 réplica, y es a propósito. |
| `catalogo/` | `servicio-catalogo` versión 2: ya no cuenta visitas, las pregunta. |
| `pedidos/` | `servicio-pedidos`: servicio nuevo que depende del catálogo para validar productos. |
| `puerta/` | La puerta de entrada única: nginx con una configuración, sin código propio. |
| `k8s/` | Los siete manifiestos, numerados en el orden en que se aplican. |
| `contrato.yaml` | La API pública en OpenAPI 3.0. Se puede abrir en editor.swagger.io. |
| `construir.sh` · `construir.ps1` | Construyen las cuatro imágenes. Se sitúan solos. |
| `desplegar.sh` · `desplegar.ps1` | Cargan las imágenes y aplican los manifiestos en orden. |
| `medir.sh` · `medir.ps1` | Consumo real frente a capacidad reservada. Se usan en el paso 13. |
| `cargar.sh` · `cargar.ps1` | Carga sostenida en paralelo y vigilancia del autoescalador. Paso 14. |
| `reiniciar.sh` · `reiniciar.ps1` | Dejan el clúster vacío y vuelven a desplegar. `-SoloLimpiar` borra sin desplegar. Paso 19. |
| `parche-metrics-server.json` | Añade `--kubelet-insecure-tls` a `metrics-server`. Se aplica a mano en el paso 13.1. |
| `costos.md` | Plantilla del análisis de costos. Es un entregable de la Actividad 6 (paso 17). |

## Arranque rápido

En Windows (PowerShell):

> **Si Windows dice «la ejecución de scripts está deshabilitada en este sistema»**
> (`UnauthorizedAccess`), no le falta ningún permiso: es la directiva de ejecución de
> PowerShell. Escriba esto una vez en esa ventana y vuelva a intentarlo:
>
> ```bash
> Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
> ```
>
> Vale solo para esa ventana; al cerrarla, Windows vuelve a su configuración de siempre.


```bash
.\construir.ps1
```

```bash
.\desplegar.ps1
```

En Linux o macOS:

```bash
bash construir.sh
```

```bash
bash desplegar.sh
```

Los cuatro scripts se sitúan solos en esta carpeta, así que se pueden invocar desde
cualquier sitio. **El resto de los comandos del laboratorio, no**: hay que hacer `cd` aquí.

## Las cuatro imágenes

| Imagen | Base | Tamaño aproximado |
|---|---|---|
| `servicio-contador:1.0` | `python:3.12-slim` | ~177 MB |
| `servicio-catalogo:2.0` | `python:3.12-slim` | ~177 MB |
| `servicio-pedidos:2.0` | `python:3.12-slim` | ~177 MB |
| `puerta:1.0` | `nginx:1.27-alpine` | ~74 MB |

> **El tamaño varía según la versión de Docker** y cómo guarde las imágenes: con el
> almacenamiento moderno de Docker Desktop la misma imagen se reporta más grande porque la
> cifra incluye metadatos de procedencia. No se alarme si sus números no coinciden; lo que
> importa es la proporción: la imagen de nginx pesa menos de la mitad que las de Python.

> **Dos de las cuatro son `2.0`, y por la misma razón.** El catálogo cambió respecto al
> Laboratorio 01, y pedidos cambió en el paso 15, cuando aprendió a exigir un token para
> borrar. Reutilizar una etiqueta para código distinto es la forma más rápida de no saber
> nunca qué está corriendo: con `imagePullPolicy: IfNotPresent`, un clúster que ya tenga la
> etiqueta descargada sigue usando la imagen vieja sin avisar. En el caso de pedidos eso
> significaba un servicio que aceptaba borrados sin credencial mientras el manifiesto decía
> lo contrario.

## Ninguno necesita instalar dependencias

Los tres servicios de Python usan **solo la biblioteca estándar**: ni `pip install` ni
archivos de requisitos. Es una decisión del laboratorio para que el tiempo se vaya en los
conceptos y no en la gestión de paquetes.

## Probar sin Kubernetes

Los tres servicios de Python se pueden correr directamente, útil para depurar. Cada uno en
una terminal distinta:

```bash
PUERTO=9001 INSTANCIA=contador-1 python3 contador/app.py
```

```bash
PUERTO=9002 INSTANCIA=catalogo-a CONTADOR_URL=http://127.0.0.1:9001 python3 catalogo/app.py
```

```bash
PUERTO=9003 INSTANCIA=pedidos-1 CATALOGO_URL=http://127.0.0.1:9002 python3 pedidos/app.py
```

En Windows, `python` en lugar de `python3`, y las variables se ponen antes, por separado:

```bash
$env:PUERTO=9001; $env:INSTANCIA="contador-1"; python contador\app.py
```

Después:

```bash
curl http://127.0.0.1:9002/api/visitas
```

> La puerta nginx **no** se puede probar así: espera resolver los nombres `catalogo` y
> `pedidos`, que solo existen dentro del clúster.

## Variables de entorno

| Variable | Servicios | Por omisión | Para qué |
|---|---|---|---|
| `PUERTO` | los tres | `8000` | Puerto de escucha |
| `INSTANCIA` | los tres | nombre del host | Con qué nombre se identifica el servicio |
| `RETARDO_MS` | contador | `0` | Retardo artificial. El paso 8 lo usa para provocar esperas agotadas |
| `TOKEN_ADMIN` | pedidos | *(vacío)* | Token de la operación de borrado. Viene del Secret `credenciales`, no del ConfigMap. Si falta, la operación devuelve 503 (paso 15) |
| `CONTADOR_URL` | catálogo | `http://contador:8000` | Dónde está el contador |
| `CATALOGO_URL` | pedidos | `http://catalogo:8000` | Dónde está el catálogo |
| `TIEMPO_ESPERA_MS` | catálogo, pedidos | `2000` | Cuánto se espera a una dependencia |
| `REINTENTOS` | catálogo, pedidos | `0` | Cuántas veces se reintenta una llamada fallida |

En el clúster, las cuatro últimas se leen del ConfigMap `ajustes`, no están escritas en los
manifiestos. Así se cambian sin reconstruir imágenes.

## Defectos deliberados

Dos, y están en `pedidos`:

1. **Los pedidos viven en memoria**, en cada una de las dos réplicas. La lista depende de
   quién responda.
2. **La tabla de claves de idempotencia también vive en memoria**, así que un reintento que
   caiga en la otra réplica duplica el pedido igualmente.

No son descuidos: son el problema que la
[Actividad 6](../../../actividades/actividad-6-tarea-3.md) pide analizar y resolver. El paso 12
los saca a la luz y la pregunta 12 del paso 20 pide una solución para cada uno.

Hay un tercero, más sutil, en la infraestructura: **la puerta tiene una sola réplica**, así que
todo el sistema depende de un pod. Lo plantea la pregunta 13 del paso 20.

## Los siete manifiestos

| Archivo | Qué crea | Cuándo se aplica |
|---|---|---|
| `00-ajustes.yaml` | ConfigMap `ajustes`: tiempos de espera y reintentos | Paso 2 |
| `00-secreto.yaml` | Secret `credenciales`: el token administrativo | Paso 2 |
| `01-contador.yaml` | Deployment (1 réplica) + Service `contador` | Paso 2 |
| `02-catalogo.yaml` | Deployment (3 réplicas) + Service `catalogo` | Paso 2 |
| `03-pedidos.yaml` | Deployment (2 réplicas) + Service `pedidos` | Paso 2 |
| `04-puerta.yaml` | Deployment (1 réplica) + Service NodePort 30080 | Paso 2 |
| `05-autoescalado.yaml` | HorizontalPodAutoscaler del catálogo | **Paso 14**, a mano |

`desplegar.ps1` y `desplegar.sh` aplican los seis primeros. El séptimo no: el autoescalado se
aplica cuando el estudiante ya ha medido el consumo real, porque configurarlo sobre `requests`
sin comprobar es automatizar una decisión sin dato.
