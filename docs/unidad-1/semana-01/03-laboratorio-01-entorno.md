# Laboratorio 01 — Preparación del entorno y primer contenedor

**Semana 1 · Unidad 1 · Duración estimada: 70 min en clase + 4 h de trabajo independiente**

## Propósito

Dejar el entorno de trabajo del módulo verificado y funcionando, y comprobar
experimentalmente una de las conclusiones centrales de la teoría de esta semana: **una
aplicación que guarda estado en memoria no puede escalar horizontalmente**.

No se trata de aprender Docker a fondo —eso es la Semana 3— sino de tener el entorno listo y
de ver con datos propios por qué el diseño de la aplicación condiciona su capacidad de
aprovechar la nube.

## Resultados esperados

Al terminar el laboratorio usted habrá:

- [ ] Verificado Git, Docker, el editor y un cliente HTTP.
- [ ] Ejecutado su primer contenedor.
- [ ] Construido una imagen propia a partir de un `Dockerfile`.
- [ ] Ejecutado tres réplicas del mismo servicio.
- [ ] Comprobado que el estado en memoria se fragmenta entre réplicas y se pierde al
      reiniciar.
- [ ] Redactado una conclusión breve que relaciona lo observado con la característica NIST
      de *elasticidad rápida*.

## Antes de empezar: descargue los archivos

**No cree los archivos a mano ni los copie uno a uno.** Clone el repositorio: así los cuatro
archivos del laboratorio llegan con su nombre exacto. Crear un `Dockerfile` con el Bloc de
notas produce `Dockerfile.txt`, y Docker no lo reconoce.

### Opción recomendada: clonar

El comando crea una carpeta nueva **donde usted esté parado**, así que elija el sitio
primero. En Windows, por ejemplo en Documentos:

```bash
cd $HOME\Documents
```

En Linux o macOS:

```bash
cd ~/Documentos
```

Y ahora sí:

```bash
git clone https://github.com/jruiz18/Arquitectura_clud_Microservicios.git
```

> **Por qué clonar y no copiar los archivos a mano:** los nombres llegan exactos —nada de
> `Dockerfile.txt`— y después basta un `git pull` para recibir las correcciones del curso.

### La carpeta de trabajo es la que contiene el Dockerfile

No importa cómo haya obtenido el material: la carpeta de trabajo de este laboratorio es
**aquella en la que están `Dockerfile` y `app.py`**. Identifíquela por su contenido.

**Si clonó el repositorio:**

```
...\Arquitectura_clud_Microservicios\docs\unidad-1\semana-01\laboratorio-01
```

**Si solo copió la carpeta `docs` a su equipo:**

```
C:\Users\<su-usuario>\docs\unidad-1\semana-01\laboratorio-01
```

### Si no sabe dónde quedó

En Windows (PowerShell):

```bash
Get-ChildItem -Path $HOME -Recurse -Filter Dockerfile | Select-Object FullName
```

En Linux o macOS:

```bash
find ~ -name Dockerfile
```

Quite el nombre del archivo del resultado y lo que queda es su carpeta de trabajo.

### Sitúese ahí y compruebe

Pegue **su** ruta:

```bash
cd C:\Users\<su-usuario>\docs\unidad-1\semana-01\laboratorio-01
```

No siga sin ver `Dockerfile` y `app.py` en la lista:

```bash
dir
```

```bash
ls
```

> ⚠️ **Si ve `Dockerfile.txt` en vez de `Dockerfile`**, Windows le añadió la extensión al
> crear el archivo a mano. Está explicado en el Paso 5, con la solución.

## Vocabulario que se usa en este laboratorio

Términos que aparecen en los comandos y conviene tener claros antes de empezar.

| Término | Definición |
|---|---|
| **Imagen** | Artefacto inmutable y versionado con la aplicación y sus dependencias. No se ejecuta: se almacena y se distribuye. |
| **Contenedor** | Instancia en ejecución de una imagen: procesos aislados mediante *namespaces* y limitados mediante *cgroups* del kernel anfitrión. |
| **Capa** | Resultado de cada instrucción de construcción. Son de solo lectura; el contenedor añade encima una capa escribible que se descarta al destruirlo. |
| **Registro** | Repositorio del que se descargan y al que se publican imágenes. Docker Hub es el registro público por defecto. |
| **API** | Conjunto de operaciones que un componente expone, con sus formatos de entrada y salida. Es el contrato completo. |
| **Endpoint** | Punto concreto donde una operación de la API está disponible: **un verbo más una ruta**. `GET /api/visitas` y `POST /api/visitas` son dos endpoints distintos. |
| **Recurso** | La entidad del dominio que la API expone. `/api/visitas` no es un archivo en disco: es un nombre que el servicio interpreta. |
| **JSON** | *JavaScript Object Notation*. Formato de intercambio de datos basado en texto: pares de clave y valor, y listas ordenadas (RFC 8259). |
| **curl** | *Client URL*. Cliente HTTP de línea de comandos: emite la petición y muestra la respuesta cruda, sin interpretarla. |
| **Puerto** | Número que identifica a qué proceso de una máquina va dirigida una petición. El contenedor tiene su propio espacio de puertos. |
| **nginx** | Servidor web y **proxy inverso** de código abierto. Un proxy inverso recibe peticiones en nombre de los servidores que están detrás y las reenvía. Puede además repartir la carga entre varias copias. |
| **alpine** | Etiqueta que indica una variante de la imagen construida sobre Alpine Linux, una distribución mínima. `nginx:alpine` pesa unos 20 MB frente a los ~190 MB de la imagen completa. |

## Archivos del laboratorio

Están en la carpeta [`laboratorio-01/`](laboratorio-01/):

| Archivo | Contenido |
|---|---|
| `app.py` | Microservicio de catálogo escrito con la biblioteca estándar de Python |
| `Dockerfile` | Receta de construcción de la imagen |
| `.dockerignore` | Archivos excluidos del contexto de construcción |
| `compose.yaml` | Definición de tres réplicas del servicio |

---

## Paso 1 — Verificar las herramientas

Ejecute cada comando y anote la versión obtenida.

```bash
git --version
```

```bash
docker --version
```

```bash
docker compose version
```

```bash
curl --version o curl.exe --version
```

| Herramienta | Versión mínima recomendada | Si falta |
|---|---|---|
| Git | 2.30 | https://git-scm.com/downloads |
| Docker Engine | 24.0 | Docker Desktop (Windows/macOS) o Docker Engine (Linux) |
| Docker Compose | v2 (subcomando `docker compose`) | Viene incluido en Docker Desktop |
| curl | cualquiera reciente | Preinstalado en Windows 10+, macOS y Linux |

> **Windows.** Docker Desktop requiere WSL 2. Si `docker --version` responde pero
> `docker run` falla, abra Docker Desktop y espere a que el indicador de estado quede en
> verde: el cliente está instalado pero el *daemon* no está activo.
>
> **Diferencias de Windows que afectan a este laboratorio.** Los comandos de Docker y de
> Git son idénticos en los tres sistemas; estos tres no:
>
> | Linux y macOS | Windows (PowerShell) |
> |---|---|
> | `curl ...` | `curl.exe ...` — `curl` a secas es un alias de PowerShell y no acepta las mismas opciones |
> | `python3 app.py` | `python app.py` (o `py app.py`) |
> | `ls` | `dir` |

---

## Paso 2 — Comprobar que el motor de contenedores responde

```bash
docker info
```

Si el comando devuelve información del cliente **y** del servidor, el motor está activo. Si
devuelve `Cannot connect to the Docker daemon`, el servicio no está corriendo: inicie Docker
Desktop, o en Linux ejecute `sudo systemctl start docker`.

---

## Paso 3 — Ejecutar el primer contenedor

```bash
docker run --rm hello-world
```

**Qué acaba de ocurrir, en orden:**

1. Docker buscó la imagen `hello-world` localmente y no la encontró.
2. La descargó desde el registro público Docker Hub.
3. Creó un contenedor a partir de ella.
4. Ejecutó su proceso, que imprimió un mensaje.
5. El proceso terminó, el contenedor se detuvo y `--rm` lo eliminó.

Observe el punto 5: **un contenedor vive mientras viva su proceso principal.** No es una
máquina virtual que se queda encendida. Esta diferencia explica buena parte del
comportamiento que verá en el resto del módulo.

Ahora uno que sí se queda corriendo:

```bash
docker run --rm -d --name web-prueba -p 8080:80 nginx:alpine
```

```bash
curl http://localhost:8080
```

```bash
docker ps
```

```bash
docker stop web-prueba
```

> **Qué es `nginx:alpine`.** `nginx` es un servidor web: arranca, se queda escuchando y
> responde. Lo usamos aquí porque es el contenedor más simple que **no termina de
> inmediato**, a diferencia de `hello-world`, y permite probar la publicación de puertos.
> El sufijo `:alpine` es la *etiqueta* de la imagen e indica una variante mínima,
> construida sobre Alpine Linux: unos 20 MB en lugar de ~190 MB.
>
> **`-p 8080:80`** publica el puerto 80 *del contenedor* en el puerto 8080 *del anfitrión*.
> Sin esta publicación el contenedor funciona, pero es inalcanzable desde fuera. Un
> contenedor está aislado de la red del anfitrión salvo que se indique lo contrario.

---

## Paso 4 — Revisar el código del servicio

Abra [`laboratorio-01/app.py`](laboratorio-01/app.py). Es un microservicio de catálogo con
cuatro **endpoints** —cada uno es un verbo más una ruta—:

| Método | Ruta | Respuesta |
|---|---|---|
| GET | `/health` | Estado del servicio e identificación de la instancia |
| GET | `/api/productos` | Catálogo de productos |
| GET | `/api/visitas` | Valor actual del contador de visitas |
| POST | `/api/visitas` | Incrementa el contador y devuelve el nuevo valor |

Preste atención a dos decisiones deliberadas en el código:

```python
PUERTO = int(os.environ.get("PUERTO", "8000"))
INSTANCIA = os.environ.get("INSTANCIA", socket.gethostname())
```

La configuración **no está incrustada en el código**: se inyecta por variables de entorno.
Es la práctica que exige el entorno cloud (sección 7 de la teoría) y la que permite que la
misma imagen sirva en desarrollo, pruebas y producción.

```python
visitas = 0   # estado mutable EN MEMORIA
```

Esto, en cambio, es **deliberadamente incorrecto** para una aplicación cloud. El paso 6
consiste en comprobar por qué.

Puede ejecutarlo sin Docker para familiarizarse. **Sitúese primero en la carpeta del
laboratorio**, partiendo de la raíz del repositorio:

```bash
cd C:\Users\<su-usuario>\docs\unidad-1\semana-01\laboratorio-01
```

Ahora ejecútelo. En Linux y macOS:

```bash
python3 app.py
```

En Windows, el intérprete no se llama `python3`:

```bash
python app.py
```

> Si `python` tampoco responde, pruebe con `py app.py`. En Windows, `python3` solo existe
> si se instaló expresamente con ese nombre.

**Este comando no devuelve el control:** el servicio queda escuchando y el cursor se queda
quieto. Es correcto, no está colgado. Deje esa terminal abierta y **abra una segunda**:

```bash
curl http://localhost:8000/health
```

Detenga el servicio con `Ctrl+C` antes de continuar.

---

## Paso 5 — Construir la imagen

Revise [`laboratorio-01/Dockerfile`](laboratorio-01/Dockerfile). Está comentado paso a paso;
conviene leerlo antes de construir.

### 5.1 · Sitúese en la carpeta correcta

Este es el paso donde más gente se atasca. `docker build` **no busca el `Dockerfile` en el
repositorio: lo busca en la carpeta donde usted está parado**. Si no está ahí, falla con:

```
failed to read dockerfile: open Dockerfile: no such file or directory
```

Sitúese en la carpeta que contiene el `Dockerfile` —la misma del paso 4—:

```bash
cd C:\Users\<su-usuario>\docs\unidad-1\semana-01\laboratorio-01
```

### 5.2 · Compruebe antes de construir

No ejecute el siguiente comando sin haber visto `Dockerfile` y `app.py` en la lista. En
Linux y macOS:

```bash
ls
```

En Windows:

```bash
dir
```

> **¿No aparecen?** Entonces no está en la carpeta correcta. En Windows, para localizarla:
> `Get-ChildItem -Recurse -Filter Dockerfile | Select-Object FullName`
> En Linux o macOS: `find . -name Dockerfile`
> Después haga `cd` a la carpeta que le indique el resultado.

> ⚠️ **¿Ve `Dockerfile.txt` en lugar de `Dockerfile`?** Es el problema más frecuente en
> Windows y produce **el mismo mensaje de error**, aunque el archivo esté delante de sus
> ojos. El archivo debe llamarse `Dockerfile`, **sin ninguna extensión**.
>
> Windows oculta por defecto las extensiones conocidas, así que el Explorador le muestra
> `Dockerfile` mientras el nombre real es `Dockerfile.txt`. Ocurre al crear el archivo con
> el Bloc de notas o al descargarlo suelto en vez de clonar el repositorio.
>
> **Compruébelo** en PowerShell, que sí muestra el nombre real:
>
> ```
> Get-ChildItem Dockerfile*
> ```
>
> **Solución recomendada**, renombrar:
>
> ```
> Rename-Item Dockerfile.txt Dockerfile
> ```
>
> **Alternativa**, si prefiere no renombrar, indíquele a Docker qué archivo usar con `-f`:
>
> ```
> docker build -f Dockerfile.txt -t servicio-catalogo:1.0 .
> ```
>
> **Para que no vuelva a pasar**, active la vista de extensiones en el Explorador:
> pestaña *Vista* → marcar *Extensiones de nombre de archivo*.
>
> **La forma de evitarlo del todo** es clonar el repositorio con Git en vez de crear o
> descargar los archivos a mano: así los cuatro archivos del laboratorio llegan con su
> nombre correcto.

### 5.3 · Construya

```bash
docker build -t servicio-catalogo:1.0 .
```

> **El punto final es parte del comando.** Significa «el contexto de construcción es esta
> carpeta». Sin él, el comando no funciona.

Observe la salida: Docker ejecuta las instrucciones en orden y **cada una genera una capa**.

```bash
docker images servicio-catalogo
```

> **La imagen no es un archivo de su carpeta.** No la busque con `dir`: no está ahí.
> Docker la guarda en un almacén interno propio, y la única forma de verla es
> `docker images`. Lo mismo vale para los contenedores, que se listan con `docker ps`.
> Esto desconcierta la primera vez y explica por qué el Laboratorio 02 necesita un paso
> entero solo para pasar la imagen al clúster.

```bash
docker history servicio-catalogo:1.0
```

Ejecute el contenedor:

```bash
docker run --rm -d --name catalogo -p 8000:8000 -e INSTANCIA=prueba servicio-catalogo:1.0
```

```bash
curl http://localhost:8000/health
```

Respuesta esperada:

```json
{
  "estado": "ok",
  "instancia": "prueba"
}
```

Vea los registros y deténgalo:

```bash
docker logs catalogo
```

```bash
docker stop catalogo
```

> **Sobre los logs.** La aplicación no escribe en ningún archivo: imprime en salida estándar
> y el motor de contenedores la captura. En un contenedor, **la salida estándar es el log**.
> Escribir logs en archivos dentro del contenedor es un antipatrón: se pierden cuando el
> contenedor desaparece.

### Comprobar la caché de capas

Vuelva a construir sin cambiar nada:

```bash
docker build -t servicio-catalogo:1.0 .
```

La construcción es casi instantánea: todas las capas vienen de la caché (`CACHED`). Ahora
cambie una línea de `app.py` —por ejemplo, agregue un producto— y reconstruya. Solo se
rehacen las capas desde `COPY app.py` en adelante.

**Por qué importa.** El orden de las instrucciones del `Dockerfile` determina la velocidad
de las reconstrucciones. Lo que cambia poco va arriba; lo que cambia en cada commit, abajo.
En un pipeline de integración continua esto es la diferencia entre segundos y minutos.

---

## Paso 6 — El experimento: estado en memoria frente a escalamiento horizontal

Aquí se conecta la práctica con la teoría de la semana.

Levante **tres réplicas de la misma imagen**:

```bash
docker compose up --build -d
```

```bash
docker compose ps
```

Debe ver `catalogo-1`, `catalogo-2` y `catalogo-3` en los puertos 8001, 8002 y 8003. Son
tres contenedores **idénticos**, creados a partir de la misma imagen, diferenciados solo por
variables de entorno. Así es como se escala horizontalmente.

### 6.1 El estado de solo lectura se comporta bien

```bash
curl -s http://localhost:8001/api/productos
```

```bash
curl -s http://localhost:8002/api/productos
```

Las tres réplicas devuelven el mismo catálogo. Para datos de solo lectura, replicar no
presenta ningún problema.

### 6.2 El estado mutable en memoria se fragmenta

Envíe tres incrementos, uno a cada réplica —simulando un balanceador que reparte peticiones:

```bash
curl -s -X POST http://localhost:8001/api/visitas
```

```bash
curl -s -X POST http://localhost:8002/api/visitas
```

```bash
curl -s -X POST http://localhost:8003/api/visitas
```

Se registraron **tres visitas en total**. Consulte ahora el contador:

```bash
curl -s http://localhost:8001/api/visitas
```

```bash
curl -s http://localhost:8002/api/visitas
```

```bash
curl -s http://localhost:8003/api/visitas
```

| Réplica | Valor devuelto |
|---|---|
| catalogo-1 | `{"instancia": "catalogo-1", "visitas": 1}` |
| catalogo-2 | `{"instancia": "catalogo-2", "visitas": 1}` |
| catalogo-3 | `{"instancia": "catalogo-3", "visitas": 1}` |

**Cada réplica cree que hubo una sola visita.** Ninguna conoce el total real. El estado se
fragmentó entre instancias.

Piense qué pasaría si en lugar de un contador fuera el carrito de compras de un cliente, o
su sesión autenticada: el usuario vería un comportamiento errático según la réplica que le
tocara en cada petición.

### 6.3 El estado en memoria además es efímero

```bash
curl -s -X POST http://localhost:8001/api/visitas
```

```bash
curl -s -X POST http://localhost:8001/api/visitas
```

```bash
curl -s http://localhost:8001/api/visitas
```

Reinicie esa réplica y vuelva a consultar:

```bash
docker compose restart catalogo-1
```

```bash
curl -s http://localhost:8001/api/visitas
```

El contador volvió a cero. En un entorno elástico, donde las instancias se crean y destruyen
continuamente según la demanda, **cualquier dato guardado solo en memoria desaparece sin
aviso**.

### 6.4 Limpieza

```bash
docker compose down
```

> **Hábito que vale la nota.** Apagar lo que no se usa es exactamente lo que el RAE 3 llama
> *manejo responsable de los recursos de infraestructura*. En su máquina solo cuesta memoria
> RAM; en la nube de la Actividad 6, cuesta dinero real.

---

## Paso 7 — Análisis y conclusión

Responda por escrito. Estas respuestas alimentan el Cuestionario 1 de la Semana 2 y son un
buen insumo para la Actividad 2.

1. En el paso 6.2 se enviaron tres peticiones y ninguna réplica reportó tres visitas.
   Explique por qué, en términos de **escalamiento horizontal** y **estado local**.

2. ¿Dónde debería almacenarse el contador para que las tres réplicas compartieran el mismo
   valor? Proponga al menos dos alternativas e indique qué introduce cada una en la
   arquitectura.

3. En el paso 6.3 el contador se perdió al reiniciar. Relacione esta observación con la
   característica NIST de **elasticidad rápida**: ¿qué exige la elasticidad respecto del
   estado de la aplicación?

4. La configuración del servicio llega por variables de entorno y no está escrita en el
   código. ¿Qué ventaja concreta aporta esto cuando la misma imagen debe correr en
   desarrollo, pruebas y producción?

5. Los tres contenedores se crearon a partir de **la misma imagen**. ¿Qué propiedad de los
   contenedores lo hace posible y por qué es relevante para desplegar microservicios?

**Conclusión (un párrafo, 5–8 líneas).** A partir de lo observado, argumente por qué la
capacidad de aprovechar la elasticidad de la nube depende más del **diseño de la
aplicación** que de la **infraestructura contratada**.

---

## Problemas frecuentes

> Esta imagen se construyó y se ejecutó correctamente con Docker 29 sobre `python:3.12-slim`:
> tamaño final 119 MB, proceso como `appuser` y comprobación de salud en estado `healthy`.
> Si a usted le falla, la causa casi siempre está en esta tabla.

### Errores al construir la imagen (`docker build`)

| Mensaje de error | Causa | Solución |
|---|---|---|
| `failed to compute cache key: "/app.py": not found` | Está ejecutando el comando **desde otra carpeta**. `COPY app.py` busca el archivo en la carpeta actual. | `cd docs/unidad-1/semana-01/laboratorio-01` y vuelva a intentarlo. Compruebe con `dir` (Windows) o `ls` que ve `Dockerfile` y `app.py`. |
| `failed to read dockerfile: open Dockerfile: no such file or directory` | **Dos causas posibles.** (a) No hay `Dockerfile` en la carpeta actual. (b) El archivo se llama `Dockerfile.txt`: Windows oculta las extensiones y el Explorador se lo muestra como `Dockerfile`. | (a) `cd` a la carpeta correcta. (b) `Rename-Item Dockerfile.txt Dockerfile`, o construir con `docker build -f Dockerfile.txt -t servicio-catalogo:1.0 .` |
| `error during connect: ... The system cannot find the file specified` | Docker Desktop no está corriendo. | Ábralo y espere a que el indicador quede en verde. |
| `429 Too Many Requests` | Límite de descargas anónimas de Docker Hub. | Espere unos minutos y reintente, o inicie sesión con `docker login`. |
| `failed to resolve source metadata for docker.io/library/python:3.12-slim` | Sin acceso a Docker Hub: red, proxy corporativo o VPN. | Compruebe la conexión. Tras un proxy corporativo, configúrelo en Docker Desktop → Settings → Resources → Proxies. |
| `exec /usr/local/bin/python: no such file or directory` al **ejecutar** | El archivo se clonó con finales de línea de Windows (CRLF). | El repositorio incluye `.gitattributes` para evitarlo. Si ya clonó antes: `git rm --cached -r . && git reset --hard`. |
| `permission denied` en Linux | Su usuario no está en el grupo `docker`. | `sudo usermod -aG docker $USER` y reiniciar sesión. |

> **El punto final del comando es parte del comando.** `docker build -t servicio-catalogo:1.0 .`
> Ese punto indica «el contexto de construcción es esta carpeta». Sin él, el comando falla.

### Otros problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Cannot connect to the Docker daemon` | El motor no está corriendo | Abrir Docker Desktop; en Linux `sudo systemctl start docker` |
| `port is already allocated` | Otro proceso usa el puerto | Cambiar el puerto del anfitrión: `-p 8010:8000` |
| `curl: (7) Failed to connect` | El contenedor arrancó pero el puerto no se publicó | Verificar la opción `-p`; revisar `docker ps` |
| El contenedor arranca y se detiene de inmediato | El proceso principal terminó o falló | `docker logs <nombre>` para ver el error |
| `permission denied` al usar docker en Linux | El usuario no está en el grupo `docker` | `sudo usermod -aG docker $USER` y reiniciar sesión |
| La reconstrucción no toma los cambios | Caché de capas | `docker build --no-cache -t servicio-catalogo:1.0 .` |

## Comandos de referencia

| Acción | Comando |
|---|---|
| Listar contenedores activos | `docker ps` |
| Listar todos los contenedores | `docker ps -a` |
| Listar imágenes | `docker images` |
| Ver registros | `docker logs <nombre>` |
| Seguir registros en vivo | `docker logs -f <nombre>` |
| Abrir una shell en el contenedor | `docker exec -it <nombre> /bin/bash` |
| Detener y eliminar | `docker rm -f <nombre>` |
| Espacio ocupado por Docker | `docker system df` |
| Liberar espacio no utilizado | `docker system prune` |

---

| ← | Semana 1 | → |
|---|---|---|
| [Teoría](01-fundamentos-cloud.md) | **Laboratorio 01** | [Recursos](04-recursos.md) |
