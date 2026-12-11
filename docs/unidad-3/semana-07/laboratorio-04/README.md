# Laboratorio 04 — Archivos

Código, manifiestos y herramientas del Laboratorio 04 (Semana 7).

**La guía paso a paso está en
[`../03-laboratorio-04-despliegue-cloud.md`](../03-laboratorio-04-despliegue-cloud.md).**
Esta página es solo el inventario: qué es cada archivo y cómo se usa.

---

## Qué hay aquí

```
laboratorio-04/
├── comun/
│   └── observabilidad.py      biblioteca compartida por los tres servicios de Python
├── contador/
│   ├── app.py                 servicio-contador: dueño único del estado mutable
│   └── Dockerfile
├── catalogo/
│   ├── app.py                 servicio-catalogo: productos y visitas
│   └── Dockerfile
├── pedidos/
│   ├── app.py                 servicio-pedidos: crea pedidos, valida contra el catálogo
│   └── Dockerfile
├── puerta/
│   ├── nginx.conf             API Gateway, con registro en JSON
│   └── Dockerfile
├── k8s/
│   ├── 00-ajustes.yaml        ConfigMap: parámetros no secretos
│   ├── 00-secreto.yaml        Secret: token administrativo
│   ├── 01-contador.yaml       Deployment (1 réplica) + Service ClusterIP
│   ├── 02-catalogo.yaml       Deployment (3 réplicas) + Service ClusterIP
│   ├── 03-pedidos.yaml        Deployment (2 réplicas) + Service ClusterIP
│   ├── 04-puerta.yaml         Deployment (2 réplicas) + Service NodePort 30080
│   └── 05-autoescalado.yaml   HorizontalPodAutoscaler del catálogo
├── .dockerignore              qué NO entra en las imágenes
├── contrato.yaml              especificación OpenAPI 3.0 de la API pública
├── costos.md                  plantilla de estimación de costos, para rellenar
├── construir.sh / .ps1        construye las cuatro imágenes
├── desplegar.sh / .ps1        carga las imágenes y aplica los siete manifiestos
└── medir.sh   / .ps1          genera carga, lee métricas y compara consumo con lo reservado
```

---

## Inicio rápido

Desde **esta** carpeta.

En Windows (PowerShell):

```bash
.\construir.ps1
```

```bash
.\desplegar.ps1
```

```bash
.\medir.ps1 60
```

En Linux o macOS:

```bash
bash construir.sh
```

```bash
bash desplegar.sh
```

```bash
bash medir.sh 60
```

> Los seis scripts **se sitúan solos**: funcionan desde cualquier directorio. El resto de los
> comandos del laboratorio, no.

Antes de `desplegar`, hace falta `metrics-server` en el clúster. Compruébelo con
`kubectl top nodes`; si falla, vea el paso 0.3 de la guía.

---

## El cambio de contexto de construcción

**Es el error más frecuente de este laboratorio.** En el Laboratorio 03 se construía con el
contexto en la carpeta del servicio:

```bash
docker build -t servicio-catalogo:1.0 catalogo
```

Aquí **no sirve**, porque los tres servicios de Python copian `comun/observabilidad.py`, que
está fuera de su carpeta. El comando correcto es:

```bash
docker build -t servicio-catalogo:2.0 -f catalogo/Dockerfile .
```

| Parte | Significado |
|---|---|
| `-f catalogo/Dockerfile` | Dónde está el Dockerfile |
| `.` | El contexto de construcción: **esta** carpeta |

Si lo olvida, el error es `"/comun/observabilidad.py": not found`, que no significa que falte
el archivo, sino que está fuera del contexto.

---

## Imágenes que se construyen

| Imagen | Origen | Contexto | Tamaño aprox. |
|---|---|---|---|
| `servicio-contador:2.0` | `contador/Dockerfile` | la carpeta del laboratorio | 119 MB |
| `servicio-catalogo:2.0` | `catalogo/Dockerfile` | la carpeta del laboratorio | 119 MB |
| `servicio-pedidos:2.0` | `pedidos/Dockerfile` | la carpeta del laboratorio | 119 MB |
| `puerta:2.0` | `puerta/Dockerfile` | la carpeta del laboratorio | 48 MB |

Todas con la versión fija (`python:3.12-slim`, `nginx:1.27-alpine`): una imagen base sin
versión cambia bajo los pies del proyecto.

---

## Variables de entorno

### `servicio-contador`

| Variable | Omisión | Para qué |
|---|---|---|
| `PUERTO` | `8000` | Puerto de escucha |
| `INSTANCIA` | nombre del host | Identifica la réplica en registros y métricas |
| `RETARDO_MS` | `0` | Retardo artificial. Se usa en el paso 5.4 para provocar un problema de latencia |

### `servicio-catalogo`

| Variable | Omisión | Para qué |
|---|---|---|
| `PUERTO` | `8000` | Puerto de escucha |
| `INSTANCIA` | nombre del host | Identifica la réplica |
| `CONTADOR_URL` | `http://contador:8000` | Dónde está el contador |
| `TIEMPO_ESPERA_MS` | `2000` | Tiempo máximo de espera a una dependencia |
| `REINTENTOS` | `0` | Reintentos ante un fallo de red |

### `servicio-pedidos`

| Variable | Omisión | Para qué |
|---|---|---|
| `PUERTO` | `8000` | Puerto de escucha |
| `INSTANCIA` | nombre del host | Identifica la réplica |
| `CATALOGO_URL` | `http://catalogo:8000` | Dónde está el catálogo |
| `TIEMPO_ESPERA_MS` | `2000` | Tiempo máximo de espera |
| `REINTENTOS` | `0` | Reintentos |
| `TOKEN_ADMIN` | *(vacío)* | Token del `DELETE`. **Vacío ⇒ la operación devuelve 503** (fallar cerrado) |

Los cinco primeros llegan desde el ConfigMap `ajustes`; `TOKEN_ADMIN`, desde el Secret
`credenciales`.

---

## Rutas de la API

Por la puerta (`http://localhost:30080`), o desde dentro del clúster
(`http://puerta:8080`):

| Método | Ruta | Servicio | Notas |
|---|---|---|---|
| `GET` | `/health` | puerta | Responde la puerta, sin consultar a nadie |
| `GET` | `/api/productos` | catálogo | No sale a la red: no depende de nadie |
| `GET` | `/api/productos/{id}` | catálogo | 404 si no existe |
| `GET` · `POST` | `/api/visitas` | catálogo | **Sí** sale a la red: consulta al contador |
| `GET` | `/api/pedidos` | pedidos | En memoria de cada réplica (defecto deliberado) |
| `POST` | `/api/pedidos` | pedidos | Valida contra el catálogo. Admite `Idempotency-Key` |
| `GET` | `/api/pedidos/{id}` | pedidos | |
| `DELETE` | `/api/pedidos` | pedidos | **Exige `Authorization: Bearer <token>`** |

Rutas internas, **no** expuestas por la puerta:

| Ruta | Dónde | Para qué |
|---|---|---|
| `/metrics` | los tres servicios de Python | Formato de texto de Prometheus |
| `/api/contador/{clave}` | contador | Solo el catálogo lo usa |
| `/nginx_status` | puerta | Solo desde redes privadas |

---

## Qué cambió respecto al Laboratorio 03

| | Lab 03 | Lab 04 |
|---|---|---|
| Registro | Texto corrido | JSON, una línea por petición, con duración |
| Métricas | Ninguna | `/metrics` en los tres servicios |
| Réplicas de la puerta | 1 | 2 |
| Sistema de archivos | Escribible | `readOnlyRootFilesystem: true` |
| Usuario | Del Dockerfile | Exigido también por el manifiesto (`runAsNonRoot`) |
| `DELETE /api/pedidos` | Abierto | Protegido con un token de un Secret |
| Escalado | Manual | HPA por consumo de CPU |
| Contexto de construcción | Carpeta del servicio | Carpeta del laboratorio |

La **lógica de negocio no cambió**: las mismas rutas, el mismo comportamiento.

---

## Ejecutar sin Kubernetes

Útil para depurar rápido, con cuatro terminales abiertas en esta carpeta.

Terminal 1:

```bash
PYTHONPATH=comun PUERTO=8001 python3 contador/app.py
```

Terminal 2:

```bash
PYTHONPATH=comun PUERTO=8002 CONTADOR_URL=http://localhost:8001 python3 catalogo/app.py
```

Terminal 3:

```bash
PYTHONPATH=comun PUERTO=8003 CATALOGO_URL=http://localhost:8002 TOKEN_ADMIN=prueba python3 pedidos/app.py
```

Terminal 4:

```bash
curl http://localhost:8002/metrics
```

En Windows, `$env:PYTHONPATH="comun"; $env:PUERTO="8001"; python contador\app.py`, y `python`
en lugar de `python3`.

> `PYTHONPATH=comun` es necesario porque fuera del contenedor `observabilidad.py` no está al
> lado de `app.py`. Dentro de la imagen sí lo está, porque el Dockerfile lo copia a `/app`.
> La puerta no se puede levantar así sin nginx instalado; para probarla, use Docker.

---

## Defectos deliberados que quedan en pie

Son los que la pregunta 14 y la 15 del análisis piden resolver. **No son errores de este
material**; están documentados en el código.

| Defecto | Dónde | Por qué importa |
|---|---|---|
| Los pedidos viven en memoria de cada réplica | `pedidos/app.py` | Con 2 réplicas, un `GET` puede no encontrar un pedido recién creado |
| La tabla de claves de idempotencia también está en memoria | `pedidos/app.py` | La idempotencia solo funciona si el reintento cae en la misma réplica |
| El contador no se puede replicar | `contador/app.py` | Punto único de fallo. La solución es un almacén externo |
| La latencia se reporta como media, no como percentil | `comun/observabilidad.py` | La media esconde los casos lentos |
| El token del Secret está en texto plano en el repositorio | `k8s/00-secreto.yaml` | Es exactamente lo que no se debe hacer; el archivo lo explica |

---

| ← | Laboratorio 04 | → |
|---|---|---|
| [Guía del laboratorio](../03-laboratorio-04-despliegue-cloud.md) | **Archivos** | [Plantilla de costos](costos.md) |
