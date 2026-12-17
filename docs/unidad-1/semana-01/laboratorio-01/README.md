# Laboratorio 01 — Archivos de trabajo

Código de apoyo del [Laboratorio 01](../03-laboratorio-01-entorno.md) de la Semana 1.

| Archivo | Descripción |
|---|---|
| `app.py` | Microservicio de catálogo. Solo biblioteca estándar de Python: no requiere instalar dependencias. |
| `Dockerfile` | Construcción de la imagen, comentada paso a paso. |
| `.dockerignore` | Exclusiones del contexto de construcción. |
| `compose.yaml` | Tres réplicas del mismo servicio en los puertos 8001, 8002 y 8003. |
| `construir.ps1` | Atajo para Windows: comprueba los archivos, corrige extensiones `.txt` y construye. |
| `construir.sh` | Lo mismo para Linux y macOS. |

## Atajo

Si algo falla, este script se sitúa solo en la carpeta correcta, corrige el `Dockerfile.txt`
que crea Windows y construye la imagen.

```bash
.\construir.ps1
```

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
bash construir.sh
```

## Uso rápido

Ejecutar sin Docker:

```bash
python3 app.py
```

Construir la imagen:

```bash
docker build -t servicio-catalogo:1.0 .
```

Ejecutar un contenedor:

```bash
docker run --rm -d --name catalogo -p 8000:8000 -e INSTANCIA=prueba servicio-catalogo:1.0
```

Levantar las tres réplicas:

```bash
docker compose up --build -d
```

Apagar y limpiar:

```bash
docker compose down
```

## Endpoints

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/health` | Estado e identificación de la instancia |
| GET | `/api/productos` | Catálogo (estado de solo lectura) |
| GET | `/api/visitas` | Contador en memoria |
| POST | `/api/visitas` | Incrementa el contador |

## Variables de entorno

| Variable | Valor por defecto | Descripción |
|---|---|---|
| `PUERTO` | `8000` | Puerto de escucha |
| `INSTANCIA` | nombre del host | Identificador que devuelven las respuestas y la cabecera `X-Instancia` |

> El contador de visitas se guarda **en memoria del proceso**. Es deliberadamente
> incorrecto para una aplicación cloud: el paso 6 del laboratorio consiste en comprobar por
> qué.
