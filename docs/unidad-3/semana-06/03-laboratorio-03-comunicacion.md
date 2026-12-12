# Laboratorio 03 — Comunicación entre microservicios

**Semana 6 · Unidad 3 · RAE 3 · 4 h en clase + 12 h de trabajo independiente**

## Propósito

Hasta ahora ha habido **un** servicio replicado tres veces. Al terminar este laboratorio
habrá **cuatro servicios distintos** que se hablan entre sí, con una sola puerta de entrada.

Y, por fin, el contador de visitas dará el mismo número en todas las réplicas. El defecto
que arrastramos desde la Semana 2 se arregla hoy.

> **Este laboratorio ES su proyecto.** Lo que construya aquí es el proyecto base de la
> **Actividad 6**. No hay un «proyecto aparte» que empiece después: empieza ahora. La tabla
> de la sección siguiente dice qué paso produce qué evidencia del informe final.

---

## Cómo este laboratorio se convierte en la Actividad 6

| Paso de hoy | Qué produce | Dónde se usa en la Actividad 6 |
|---|---|---|
| 1 y 2 | Cuatro imágenes y el sistema desplegado | Evidencia de contenerización y despliegue |
| 3 | Captura de la puerta respondiendo | Evidencia de funcionamiento |
| 4 | Comprobación de que el contador ya no se fragmenta | Justificación de la decisión de diseño sobre el estado |
| 5 y 6 | Pedido creado por comunicación entre servicios | Evidencia de aplicación distribuida funcional |
| 7 | Salida del sistema con una dependencia caída | Apartado de resiliencia del informe |
| 8 y 9 | Mediciones de tiempo de espera y reintentos | Justificación de los parámetros elegidos |
| 10 | `contrato.yaml` | Anexo de documentación de la API |
| 11 | El defecto que queda sin arreglar | **El problema que la Actividad 6 debe resolver** |
| 13 | Respuestas del análisis | Cuerpo argumentativo del informe técnico |

> **Guarde todo lo que salga en pantalla.** Las capturas de hoy son las evidencias de la
> entrega de la Semana 7. Un informe que afirma «el sistema es resiliente» sin una salida
> que lo demuestre no puntúa.

---

## Lo que va a construir

```mermaid
flowchart LR
    U["Usted<br/>curl"] -->|"puerto 30080"| P["<b>puerta</b><br/>nginx<br/>1 réplica"]
    P -->|"/api/productos<br/>/api/visitas"| C["<b>catalogo</b><br/>3 réplicas"]
    P -->|"/api/pedidos"| D["<b>pedidos</b><br/>2 réplicas"]
    C -->|"¿cuántas visitas?"| N["<b>contador</b><br/>1 réplica<br/>dueño del estado"]
    D -->|"¿existe el producto?"| C
```

Cuatro servicios, siete pods, una sola dirección pública. Fíjese en dos cosas del diagrama:

- **El contador tiene una sola réplica, y es a propósito.** Es el único dueño del estado
  mutable. Dos réplicas serían dos contadores otra vez.
- **Pedidos depende del catálogo.** Para aceptar un pedido necesita saber que el producto
  existe, y ese dato no lo tiene. Esa flecha es todo el tema de la semana.

---

## Resultados esperados

Al terminar usted habrá:

- [ ] Construido cuatro imágenes de contenedor, una por servicio.
- [ ] Desplegado un sistema de cuatro servicios con una puerta de entrada única.
- [ ] Comprobado que el contador **ya no se fragmenta** entre réplicas.
- [ ] Creado un pedido que exigió que dos servicios se hablaran.
- [ ] Visto el **descubrimiento por nombre**: ninguna dirección IP escrita a mano.
- [ ] Provocado la caída de una dependencia y observado **degradación parcial**.
- [ ] Medido el efecto de un tiempo de espera, con cronómetro.
- [ ] **Duplicado un pedido con un reintento**, y después impedido la duplicación.
- [ ] Rastreado una petición por los registros de tres servicios con un solo comando.
- [ ] Identificado el defecto que queda sin arreglar, que es su tarea de la Actividad 6.

---

## Archivos

Están en [`laboratorio-03/`](laboratorio-03/):

```
laboratorio-03/
├── contador/
│   ├── app.py            el dueño del estado mutable
│   └── Dockerfile
├── catalogo/
│   ├── app.py            versión 2: ya no cuenta, pregunta
│   └── Dockerfile
├── pedidos/
│   ├── app.py            servicio nuevo: depende del catálogo
│   └── Dockerfile
├── puerta/
│   ├── nginx.conf        el encaminamiento
│   └── Dockerfile
├── k8s/
│   ├── 00-ajustes.yaml   ConfigMap: tiempos de espera y reintentos
│   ├── 01-contador.yaml  Deployment (1 réplica) + Service interno
│   ├── 02-catalogo.yaml  Deployment (3 réplicas) + Service interno
│   ├── 03-pedidos.yaml   Deployment (2 réplicas) + Service interno
│   └── 04-puerta.yaml    Deployment + Service NodePort 30080
├── contrato.yaml         la API pública en OpenAPI 3.0
├── construir.sh   construir.ps1
└── desplegar.sh   desplegar.ps1
```

---

## Antes de empezar: dónde está cada cosa

Este laboratorio ejecuta comandos **desde una carpeta concreta**. Si los ejecuta desde otra,
fallarán aunque los archivos existan.

### La carpeta de trabajo es la que contiene `construir.sh` y la carpeta `k8s`

No importa dónde haya dejado el material. Identifique la carpeta **por su contenido**, no
por una ruta memorizada. Según cómo haya obtenido el material estará en uno de estos sitios:

**Si clonó el repositorio completo:**

```
...\Arquitectura_clud_Microservicios\docs\unidad-3\semana-06\laboratorio-03
```

**Si solo copió la carpeta `docs` a su equipo:**

```
C:\Users\<su-usuario>\docs\unidad-3\semana-06\laboratorio-03
```

Donde dice `<su-usuario>` va su nombre de usuario de Windows. Para verlo:

```bash
echo $env:USERNAME
```

### Si no sabe dónde quedó, pregúnteselo al sistema

En Windows (PowerShell):

```bash
Get-ChildItem -Path $HOME -Recurse -Filter contrato.yaml | Select-Object FullName
```

En Linux o macOS:

```bash
find ~ -name contrato.yaml
```

El resultado es la ruta completa del archivo. Quite el nombre del archivo y lo que queda es
su carpeta de trabajo.

### Sitúese ahí y compruebe

Pegue **su** ruta, la que acaba de obtener:

```bash
cd C:\Users\<su-usuario>\docs\unidad-3\semana-06\laboratorio-03
```

No siga sin ver esta lista. En Windows:

```bash
dir
```

En Linux o macOS:

```bash
ls
```

Debe aparecer: `catalogo`, `contador`, `pedidos`, `puerta`, `k8s`, `contrato.yaml`,
`construir.ps1`, `construir.sh`, `desplegar.ps1`, `desplegar.sh`.

> **Atajo.** Los cuatro scripts se sitúan solos donde deben, así que puede invocarlos desde
> cualquier sitio. **El resto de los comandos del laboratorio, no.**

### Dónde NO hay archivos que buscar

| Cosa | Dónde está en realidad |
|---|---|
| Las **imágenes** (`servicio-contador:1.0`, etc.) | En el almacén interno de Docker. Se consultan con `docker images`, no con `dir`. |
| Los **pods** | En el clúster, no en su disco. `kubectl get pods`. |
| El **ConfigMap** `ajustes` | En el clúster, una vez aplicado. `kubectl get configmap ajustes -o yaml`. |
| Los **registros** de los servicios | En el clúster, en memoria. `kubectl logs`. No son archivos. |

### Diferencias de Windows que le van a morder

| En los apuntes verá | En Windows (PowerShell) escriba | Por qué |
|---|---|---|
| `curl` | `curl.exe` | En PowerShell, `curl` es un alias de `Invoke-WebRequest`, que no entiende `-X POST` ni `-H`. |
| `ls` | `dir` | Comandos distintos. `ls` existe en PowerShell pero da otra salida. |
| `bash construir.sh` | `.\construir.ps1` | Son dos scripts equivalentes, uno por sistema. |
| `python3` | `python` | En Windows el ejecutable se llama `python`. |
| `/` en rutas | `\` | `k8s/00-ajustes.yaml` se escribe `k8s\00-ajustes.yaml`. |

> Si un script de PowerShell no arranca y dice que *la ejecución de scripts está
> deshabilitada*, ejecútelo así:
> ```bash
> powershell -ExecutionPolicy Bypass -File .\construir.ps1
> ```

---

## Paso 0 — Comprobar lo que ya tiene

Tres comprobaciones, treinta segundos. Si alguna falla, arréglela antes de seguir: todo lo
demás depende de ellas.

**¿Docker está corriendo?**

```bash
docker ps
```

Debe salir una tabla, aunque esté vacía. Si dice `cannot connect to the Docker daemon`,
abra Docker Desktop y espere a que el icono deje de moverse.

**¿Hay un clúster?**

```bash
kubectl get nodes
```

Debe aparecer un nodo en estado `Ready`. Si no:

```bash
minikube start --driver=docker
```

O, con Docker Desktop: Settings → Kubernetes → *Enable Kubernetes* → Apply & Restart.

**¿Qué clúster es?** Esto importa para saber cómo entrar al sistema más adelante. Anótelo:

```bash
kubectl config current-context
```

| Si responde | Su situación |
|---|---|
| `docker-desktop` | El NodePort se verá en `localhost`. El camino más fácil. |
| `minikube` | El NodePort **no** se ve en `localhost`. Hará falta `minikube service`. |
| `kind-algo` | Igual que minikube. |

**Limpie lo del laboratorio anterior.** El Service del Laboratorio 02 ocupaba el puerto
30080, que hoy necesita la puerta:

```bash
kubectl delete -f ../../unidad-1/semana-04/laboratorio-02/service.yaml --ignore-not-found
```

Si esa ruta no existe en su equipo, da igual, use esta otra:

```bash
kubectl delete service catalogo --ignore-not-found
```

> No borre el **Deployment** del Laboratorio 02; el `desplegar.sh` de hoy lo reemplaza con
> la versión 2.0 del catálogo. Solo hay que quitar el Service, por el puerto.

---

## Paso 1 — Construir las cuatro imágenes

Cada servicio es una imagen independiente. Eso **es** el modelo de microservicios: cuatro
artefactos que se versionan, despliegan y escalan por separado.

### 1.1 La forma corta

Desde su carpeta de trabajo. En Windows:

```bash
.\construir.ps1
```

En Linux o macOS:

```bash
bash construir.sh
```

El script hace tres cosas: corrige las extensiones `.txt` que Windows añade al guardar,
comprueba que no falte ningún archivo y construye las cuatro imágenes con sus etiquetas
correctas.

### 1.2 La forma larga, para entender qué hace el script

Si quiere ver los cuatro comandos uno por uno, son estos. Fíjese en que **el último
argumento es una carpeta**, no un archivo: Docker busca dentro un archivo llamado
`Dockerfile`.

```bash
docker build -t servicio-contador:1.0 contador
```

```bash
docker build -t servicio-catalogo:2.0 catalogo
```

```bash
docker build -t servicio-pedidos:1.0 pedidos
```

```bash
docker build -t puerta:1.0 puerta
```

> **¿Por qué el catálogo es `2.0` y no `1.0`?** Porque su código cambió: ya no guarda el
> contador. Una imagen es inmutable; una versión distinta del código es una etiqueta
> distinta. Reusar `1.0` para código diferente es la forma más rápida de no saber nunca qué
> está corriendo en producción.

### 1.3 Comprobar

```bash
docker images
```

Deben aparecer las cuatro:

```
REPOSITORY            TAG    SIZE
puerta                1.0    48.2MB
servicio-pedidos      1.0    119MB
servicio-catalogo      2.0    119MB
servicio-contador     1.0    119MB
```

> La puerta pesa la mitad porque no lleva Python: es nginx sobre Alpine, una distribución
> de Linux mínima. El tamaño de una imagen es una decisión de arquitectura, no un detalle.

---

## Paso 2 — Desplegar el sistema

### 2.1 La forma corta

En Windows:

```bash
.\desplegar.ps1
```

En Linux o macOS:

```bash
bash desplegar.sh
```

El script detecta qué clúster tiene, le mete las imágenes, borra el Service viejo si estaba,
aplica los cinco manifiestos en orden y espera a que los cuatro servicios estén listos.
Al final imprime cómo entrar.

### 2.2 La forma larga

**Primero, meter las imágenes en el clúster.** Esto sorprende y conviene entenderlo: *el
clúster no ve las imágenes de su Docker local*. Son dos almacenes distintos.

Con **minikube**:

```bash
minikube image load servicio-contador:1.0 servicio-catalogo:2.0 servicio-pedidos:1.0 puerta:1.0
```

Con **kind** (sustituya `kind-kind` por lo que le dijo `kubectl config current-context`):

```bash
kind load docker-image servicio-contador:1.0 servicio-catalogo:2.0 servicio-pedidos:1.0 puerta:1.0 --name kind
```

Con **Docker Desktop**: nada. Comparte el almacén.

**Después, aplicar los manifiestos.** En este orden, y el orden importa: la configuración
primero, porque los demás la leen; la puerta al final, porque nginx resuelve los nombres de
los servicios al arrancar y necesita que ya existan.

```bash
kubectl apply -f k8s/00-ajustes.yaml
```

```bash
kubectl apply -f k8s/01-contador.yaml
```

```bash
kubectl apply -f k8s/02-catalogo.yaml
```

```bash
kubectl apply -f k8s/03-pedidos.yaml
```

```bash
kubectl apply -f k8s/04-puerta.yaml
```

En Windows cambie `/` por `\` en las rutas: `k8s\00-ajustes.yaml`.

### 2.3 Comprobar

```bash
kubectl get pods
```

Espere hasta ver **siete pods en `1/1 Running`**. Tarda entre veinte segundos y dos minutos.

```
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-7c9d8f5b4-2kxmp    1/1     Running   0          45s
catalogo-7c9d8f5b4-7nqrt    1/1     Running   0          45s
catalogo-7c9d8f5b4-xz9vl    1/1     Running   0          45s
contador-5f8b6c9d7-k2mxp    1/1     Running   0          48s
pedidos-6d4f7a8b9-m3prs     1/1     Running   0          42s
pedidos-6d4f7a8b9-w8tvn     1/1     Running   0          42s
puerta-8a5c3d9e2-q7hkj      1/1     Running   0          38s
```

Y los servicios:

```bash
kubectl get services
```

```
NAME       TYPE        CLUSTER-IP      PORT(S)          AGE
catalogo   ClusterIP   10.96.142.31    8000/TCP         45s
contador   ClusterIP   10.96.201.88    8000/TCP         48s
pedidos    ClusterIP   10.96.77.104    8000/TCP         42s
puerta     NodePort    10.96.33.219    8080:30080/TCP   38s
```

> **Lea esa tabla con atención, porque es el patrón entero en cuatro líneas.** Tres
> servicios son `ClusterIP`: existen solo dentro del clúster y **no hay forma de alcanzarlos
> desde fuera**. Uno es `NodePort`: es la única puerta. En el Laboratorio 02, el catálogo
> era NodePort y estaba expuesto; ahora no lo está, y eso es una mejora de seguridad que no
> costó código, solo una decisión.

---

## Paso 3 — Entrar por la puerta

Aquí es donde el Laboratorio 02 nos dio problemas, así que vamos con el método que funciona
**siempre**, y después los atajos.

### 3.1 El método universal: una terminal dentro del clúster

Funciona en Docker Desktop, en minikube, en kind y en la nube. Si algo falla, vuelva aquí.

```bash
kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh
```

Tarda unos segundos en bajar la imagen y le deja un símbolo `~ $`. **Ya está dentro del
clúster.** Desde aquí los nombres de los servicios se resuelven.

Pruebe:

```bash
curl http://puerta:8080/health
```

```
{"estado":"ok","servicio":"puerta"}
```

> **Deje esta terminal abierta.** Casi todos los pasos que siguen se hacen desde aquí. Si
> la cierra con `exit`, el pod se borra solo y tendrá que volver a lanzarlo.
>
> Para trabajar cómodo, abra una **segunda ventana de terminal** para los comandos
> `kubectl`, y use esta solo para los `curl`.

### 3.2 Los atajos, según su clúster

> **Antes de nada: `localhost:30080` NO funciona en todos los clústeres.** Solo lo hace con
> Docker Desktop. Con minikube o kind, el NodePort vive en la IP interna del nodo y un
> `curl` a `localhost:30080` responde
> `Failed to connect to localhost:30080: Could not connect to server`.
> Es el error más frecuente de este laboratorio y no significa que algo esté mal desplegado.

Para no tener que acordarse en cada paso, **guarde la dirección de la puerta en una
variable** y úsela en todos los `curl` del resto del laboratorio.

**Docker Desktop.** El NodePort sí se ve en `localhost`.

En PowerShell:

```bash
$PUERTA = "http://localhost:30080"
```

En Linux o macOS:

```bash
PUERTA=http://localhost:30080
```

**minikube.** No publica el NodePort en `localhost`. Pida la dirección al propio minikube.

En PowerShell:

```bash
$PUERTA = (minikube service puerta --url)
```

En Linux o macOS:

```bash
PUERTA=$(minikube service puerta --url)
```

Devuelve algo como `http://192.168.49.2:31234`. Compruebe que la variable quedó bien:

```bash
echo $PUERTA
```

> **Si `minikube service puerta --url` se queda colgado sin devolver el prompt**, no está
> fallando: con el driver de Docker en Windows abre un túnel, y **la dirección solo vive
> mientras esa ventana siga abierta**. Déjela abierta y abra una segunda terminal para los
> `curl`. En esa segunda terminal tendrá que volver a definir `$PUERTA` con la dirección
> que imprimió la primera.

**kind.** Igual que minikube; si no funciona, use el método universal del 3.1.

**Compruebe que la puerta responde**, sea cual sea su clúster:

```bash
curl.exe "$PUERTA/health"
```

```bash
curl "$PUERTA/health"
```

```
{"estado":"ok","servicio":"puerta"}
```

> A partir de aquí, cada vez que el laboratorio escriba `$PUERTA` se refiere a esta
> variable. Si abre una terminal nueva, vuelva a definirla: las variables no sobreviven al
> cierre de la ventana.

### 3.3 Las cuatro rutas

Desde el pod `probador`:

```bash
curl http://puerta:8080/api/productos
```

```bash
curl http://puerta:8080/api/productos/2
```

```bash
curl http://puerta:8080/api/visitas
```

```bash
curl http://puerta:8080/api/pedidos
```

La segunda devuelve esto, y es una salida real del sistema:

```json
{
  "instancia": "catalogo-7c9d8f5b4-2kxmp",
  "producto": {
    "id": 2,
    "nombre": "Monitor 27 pulgadas",
    "precio": 1150000
  }
}
```

### 3.4 Lo que la puerta NO deja pasar

Pruebe a llegar al contador directamente:

```bash
curl http://puerta:8080/api/contador/visitas
```

```json
{"error":"ruta no encaminada por la puerta","rutas":["/api/productos","/api/visitas","/api/pedidos","/health"]}
```

**404, y es intencional.** El contador no está en el contrato público. Solo el catálogo
habla con él, porque el catálogo es quien tiene la regla de negocio. Si el contador se
pudiera tocar desde fuera, cualquiera podría alterar el número saltándose esa regla.

> Compruebe que el contador **sí** existe, pero solo por dentro. Desde el pod `probador`:
> ```bash
> curl http://contador:8000/api/contador/visitas
> ```
> Responde. La diferencia es que `probador` está **dentro** del clúster, y usted no.
> Esa es exactamente la frontera que la puerta defiende.

---

## Paso 4 — El arreglo: el contador deja de fragmentarse

Este es el paso que paga seis semanas de preparación.

### 4.1 Recordemos el problema

En el Laboratorio 02, tres peticiones `POST /api/visitas` daban esto:

```json
{ "instancia": "catalogo-6fd4f58645-rwzjb", "visitas": 1  }
{ "instancia": "catalogo-6fd4f58645-wg6w6", "visitas": 13 }
{ "instancia": "catalogo-6fd4f58645-wg6w6", "visitas": 14 }
```

Tres números distintos. Ninguno era el total.

### 4.2 Ahora

Desde el pod `probador`, lo mismo que entonces:

```bash
for i in 1 2 3; do curl -s -X POST http://puerta:8080/api/visitas; echo; done
```

Salida real:

```json
{"instancia":"catalogo-7c9d8f5b4-2kxmp","visitas":1,"contador":"contador-5f8b6c9d7-k2mxp"}
{"instancia":"catalogo-7c9d8f5b4-xz9vl","visitas":2,"contador":"contador-5f8b6c9d7-k2mxp"}
{"instancia":"catalogo-7c9d8f5b4-7nqrt","visitas":3,"contador":"contador-5f8b6c9d7-k2mxp"}
```

**Lea los tres campos de cada línea:**

| Campo | Qué dice |
|---|---|
| `instancia` | **Cambia.** Respondió una réplica distinta cada vez: el reparto sigue funcionando. |
| `visitas` | **1, 2, 3.** Cuenta bien, aunque cada petición la atendió otra réplica. |
| `contador` | **No cambia.** Las tres réplicas preguntaron al mismo sitio. Ahí está el arreglo. |

### 4.3 La prueba que no admite discusión

Consulte seis veces seguidas:

```bash
for i in 1 2 3 4 5 6; do curl -s http://puerta:8080/api/visitas; echo; done
```

**Las seis respuestas dicen `3`**, aunque las dé una réplica distinta cada vez. Compare con
el Laboratorio 02, donde seis consultas daban números que saltaban entre 1 y 14.

> **Qué cambió, exactamente.** No cambió Kubernetes, ni el reparto, ni el número de
> réplicas. Cambió **dónde vive el estado**. Era un problema de diseño de la aplicación, y
> solo se podía arreglar en la aplicación. Esa es la conclusión de la Semana 3 que hoy queda
> demostrada con datos propios.

### 4.4 El precio del arreglo

Nada es gratis. Compruebe cuánto cuesta:

```bash
kubectl scale deployment contador --replicas=0
```

Espere cinco segundos y consulte:

```bash
curl -i http://puerta:8080/api/visitas
```

```
HTTP/1.1 503 Service Unavailable
...
{
  "error": "dependencia no disponible",
  "dependencia": "servicio-contador",
  "motivo": "no se pudo conectar: [Errno -2] Name or service not known",
  "intentos": 1,
  "instancia": "catalogo-7c9d8f5b4-2kxmp"
}
```

El catálogo ya no puede contar visitas. **Ganó corrección y perdió autonomía.** Antes nunca
fallaba y siempre mentía; ahora dice la verdad o dice que no puede. Decidir cuál de las dos
cosas prefiere, y para qué datos, es trabajo de arquitectura.

Vuelva a levantarlo:

```bash
kubectl scale deployment contador --replicas=1
```

```bash
kubectl rollout status deployment/contador
```

---

## Paso 5 — Un pedido: dos servicios hablando

### 5.1 Crear un pedido

Desde el pod `probador`:

```bash
curl -X POST -H 'Content-Type: application/json' -d '{"producto_id":2,"cantidad":3}' http://puerta:8080/api/pedidos
```

En PowerShell, fuera del pod, el mismo comando se escribe así —las comillas de Windows son
distintas y es una causa frecuente de error. Usa la variable `$PUERTA` que definió en el
paso 3.2; si no la tiene definida en esta terminal, vuelva a definirla antes:

```bash
curl.exe -X POST -H "Content-Type: application/json" -d '{\"producto_id\":2,\"cantidad\":3}' "$PUERTA/api/pedidos"
```

> **Si responde `Failed to connect to localhost:30080`,** es que `$PUERTA` está vacía y
> PowerShell mandó el `curl` a una dirección incompleta, o que escribió `localhost:30080` a
> mano en un clúster minikube. Vuelva al paso 3.2 y compruebe con `echo $PUERTA`.

Salida real:

```json
{
  "instancia": "pedidos-6d4f7a8b9-m3prs",
  "pedido": {
    "id": "3164b4f9",
    "producto_id": 2,
    "producto_nombre": "Monitor 27 pulgadas",
    "cantidad": 3,
    "precio_unitario": 1150000,
    "total": 3450000,
    "creado": "2026-12-11T05:14:07+00:00",
    "atendido_por": "pedidos-6d4f7a8b9-m3prs",
    "catalogo_consultado": "catalogo-7c9d8f5b4-xz9vl",
    "correlacion": "6e54dafc2877ee7082cbb064ec944c01"
  }
}
```

**Dos campos cuentan la historia completa:**

- `atendido_por`: la réplica de **pedidos** que creó el pedido.
- `catalogo_consultado`: la réplica del **catálogo** a la que preguntó.

El nombre del producto y su precio **no estaban en la petición**. Usted envió solo
`producto_id: 2`. Pedidos no sabía cómo se llamaba el producto ni cuánto costaba: fue a
preguntárselo al catálogo, y el catálogo se lo dijo. Eso es una aplicación distribuida
funcionando.

### 5.2 Qué pasa si el producto no existe

```bash
curl -i -X POST -H 'Content-Type: application/json' -d '{"producto_id":99}' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 404 Not Found
...
{
  "error": "el producto no existe en el catálogo",
  "producto_id": 99,
  "instancia": "pedidos-6d4f7a8b9-m3prs"
}
```

**404, no 503.** Esta distinción es materia de examen y conviene fijarla:

| Código | Qué significa | ¿Debe el cliente reintentar? |
|---|---|---|
| **404** | El catálogo respondió, y respondió que ese producto no existe. Es un **dato**. | No. Reintentar dará lo mismo. |
| **503** | El catálogo **no respondió**. No sabemos si existe. Es una **avería**. | Sí, más tarde. |
| **500** | Nos equivocamos nosotros. | No. Reintentar repetirá el error. |

Confundir 404 con 503 es uno de los errores más comunes al integrar servicios: el cliente
reintenta eternamente algo que nunca va a funcionar, o se rinde ante algo que sí.

### 5.3 Y si el catálogo no responde

```bash
kubectl scale deployment catalogo --replicas=0
```

Espere cinco segundos y vuelva a intentar un pedido **válido**:

```bash
curl -i -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 503 Service Unavailable
{
  "error": "no se pudo validar el producto",
  "dependencia": "servicio-catalogo",
  "motivo": "no se pudo conectar: ...",
  "intentos": 1,
  "instancia": "pedidos-6d4f7a8b9-m3prs"
}
```

**Pedidos rechaza el pedido, y hace bien.** Podría haberlo aceptado «y validarlo después»,
pero entonces habría registrado un pedido de un producto que quizá no existe, a un precio
inventado. Rechazar es la respuesta correcta cuando no se puede verificar.

> Esa decisión tiene alternativa, y es una discusión de arquitectura legítima: se podría
> aceptar el pedido en estado «pendiente de validación» y resolverlo luego de forma
> asíncrona. Gana disponibilidad y pierde inmediatez. La pregunta 6 del análisis le pide
> argumentar cuál elegiría.

Restaure:

```bash
kubectl scale deployment catalogo --replicas=3
```

```bash
kubectl rollout status deployment/catalogo
```

---

## Paso 6 — Descubrimiento por nombre: ni una IP escrita a mano

Busque una dirección IP en toda la configuración del sistema:

```bash
grep -r "CONTADOR_URL\|CATALOGO_URL" k8s/
```

```
k8s/00-ajustes.yaml:  CONTADOR_URL: "http://contador:8000"
k8s/00-ajustes.yaml:  CATALOGO_URL: "http://catalogo:8000"
```

En Windows:

```bash
Select-String -Path k8s\*.yaml -Pattern "CONTADOR_URL|CATALOGO_URL"
```

**`contador` y `catalogo` no son nombres de máquina: son nombres de Service.** El DNS
interno del clúster los resuelve.

### 6.1 Verlo con sus ojos

Desde el pod `probador`:

```bash
nslookup contador
```

```
Name:      contador.default.svc.cluster.local
Address 1: 10.96.201.88 contador.default.svc.cluster.local
```

Ese `10.96.201.88` es la IP del **Service**, no de ningún pod. Compárelo:

```bash
kubectl get service contador
```

```bash
kubectl get endpoints catalogo
```

El segundo comando lista las IP de los **tres pods** del catálogo. El Service tiene una IP
estable; los pods, tres IP que cambian cada vez que uno se reinicia.

### 6.2 La prueba

Borre un pod del catálogo y mire las IP antes y después:

```bash
kubectl get endpoints catalogo
```

```bash
kubectl delete pod -l app=catalogo --field-selector status.phase=Running --wait=false
```

Espere veinte segundos:

```bash
kubectl get endpoints catalogo
```

```bash
kubectl get pods -l app=catalogo
```

**Las IP cambiaron. Los nombres de los pods cambiaron. La configuración del sistema no se
tocó, y todo sigue funcionando:**

```bash
curl http://puerta:8080/api/productos
```

> Si en la configuración hubiera IP escritas a mano, este experimento habría roto el
> sistema. Es la razón por la que el descubrimiento por nombre no es una comodidad: es un
> requisito. En un entorno donde los pods nacen y mueren, una IP es un dato caduco.

---

## Paso 7 — Degradación parcial: que falle poco, no todo

Un sistema distribuido bien diseñado no se cae entero cuando se cae una pieza. Vamos a
medirlo.

### 7.1 Tumbar el contador y probar las tres rutas

```bash
kubectl scale deployment contador --replicas=0
```

Espere cinco segundos. Desde el pod `probador`, las tres rutas públicas:

```bash
curl -s -o /dev/null -w "productos: %{http_code}\n" http://puerta:8080/api/productos
```

```bash
curl -s -o /dev/null -w "visitas:   %{http_code}\n" http://puerta:8080/api/visitas
```

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' -o /dev/null -w "pedidos:   %{http_code}\n" http://puerta:8080/api/pedidos
```

Resultado real:

```
productos: 200
visitas:   503
pedidos:   201
```

**Una de tres funcionalidades caída, dos intactas.** Se puede seguir consultando el
catálogo y creando pedidos. Solo el contador de visitas no está disponible.

Anote esta tabla: es una evidencia del informe de la Actividad 6.

| Ruta | Con el contador caído | Por qué |
|---|---|---|
| `GET /api/productos` | 200 | No depende del contador |
| `GET /api/visitas` | 503 | Depende, y lo informa honestamente |
| `POST /api/pedidos` | 201 | Depende del catálogo, no del contador |

### 7.2 Lo que NO hay que hacer

Mire la sonda de salud del catálogo mientras el contador está caído:

```bash
kubectl get pods -l app=catalogo
```

Los tres pods siguen en `1/1 Running`. **El catálogo no se declara enfermo porque una
dependencia esté caída, y eso es correcto.** Si su `/health` consultara al contador, los
tres catálogos fallarían la sonda, Kubernetes los reiniciaría, y tendríamos tres servicios
sanos reiniciándose en bucle por culpa de un cuarto.

> **Regla:** una sonda de vida responde «¿estoy yo en pie?», no «¿está el sistema entero
> bien?». El fallo de una dependencia se informa en la respuesta, con un 503, no en la
> sonda.

Restaure:

```bash
kubectl scale deployment contador --replicas=1
```

```bash
kubectl rollout status deployment/contador
```

---

## Paso 8 — Tiempos de espera, con cronómetro

«La red es fiable» es la primera de las ocho falacias de la computación distribuida. Vamos
a comprobar qué pasa cuando no lo es.

### 8.1 Hacer lento el contador a propósito

El servicio tiene una variable `RETARDO_MS` para esto. Póngala en 9 segundos:

```bash
kubectl set env deployment/contador RETARDO_MS=9000
```

```bash
kubectl rollout status deployment/contador
```

### 8.2 Medir

El catálogo espera 2000 ms, según el ConfigMap. Compruébelo:

```bash
kubectl get configmap ajustes -o jsonpath='{.data.TIEMPO_ESPERA_MS}'
```

Ahora consulte, midiendo el tiempo. Desde el pod `probador`:

```bash
curl -s -o /dev/null -w "codigo=%{http_code} tiempo=%{time_total}s\n" http://puerta:8080/api/visitas
```

Resultado real:

```
codigo=503 tiempo=2.308000s
```

**Dos segundos, no nueve.** El catálogo no esperó a que el contador terminara: se rindió a
los 2000 ms que tenía configurados y respondió un 503.

> **Esto es lo importante y es contraintuitivo:** un tiempo de espera no sirve para que el
> otro servicio responda más rápido. Sirve para que **el problema del otro no se convierta
> en su problema**. Sin el tiempo de espera, los hilos del catálogo se habrían quedado
> bloqueados nueve segundos cada uno; con suficiente tráfico, el catálogo se cae por culpa
> de la lentitud del contador. Se llama fallo en cascada.

### 8.3 Cambiar la espera sin reconstruir nada

Súbala a 10 segundos y vea el efecto:

```bash
kubectl edit configmap ajustes
```

Se abre un editor. Cambie `TIEMPO_ESPERA_MS: "2000"` por `"10000"`, guarde y cierre.

> Si el editor es `vi` y no sabe salir: pulse `i` para escribir, haga el cambio, pulse
> `Esc`, escriba `:wq` y pulse Enter. Para salir sin guardar: `Esc`, `:q!`, Enter.

Alternativa sin editor, de una sola línea:

```bash
kubectl patch configmap ajustes --type merge -p '{"data":{"TIEMPO_ESPERA_MS":"10000"}}'
```

Un ConfigMap no se aplica solo: hay que reiniciar quien lo lee.

```bash
kubectl rollout restart deployment/catalogo
```

```bash
kubectl rollout status deployment/catalogo
```

Mida otra vez:

```bash
curl -s -o /dev/null -w "codigo=%{http_code} tiempo=%{time_total}s\n" http://puerta:8080/api/visitas
```

```
codigo=504 tiempo=5.012000s
```

**Ahora el 504 lo genera la puerta, a los 5 segundos.** El catálogo estaba dispuesto a
esperar 10 s, pero la puerta solo espera 5. El tiempo de espera más corto de la cadena es el
que manda.

> **Lección de arquitectura:** los tiempos de espera de una cadena de servicios tienen que
> estar **ordenados de mayor a menor desde el borde hacia dentro**. Si un servicio interno
> espera más que la puerta, su paciencia es inútil: nadie estará escuchando cuando conteste.

Deje las cosas como estaban:

```bash
kubectl patch configmap ajustes --type merge -p '{"data":{"TIEMPO_ESPERA_MS":"2000"}}'
```

```bash
kubectl set env deployment/contador RETARDO_MS=0
```

```bash
kubectl rollout restart deployment/catalogo
```

```bash
kubectl rollout status deployment/catalogo
```

---

## Paso 9 — El reintento que duplica el pedido

El paso más importante del laboratorio. Reintentar parece siempre buena idea. No lo es.

### 9.1 Empezar limpio

```bash
curl -X DELETE http://puerta:8080/api/pedidos
```

Esa ruta existe solo para poder repetir el experimento. Compruebe que no queda nada:

```bash
curl http://puerta:8080/api/pedidos
```

### 9.2 Sin clave de idempotencia

Envíe **la misma petición dos veces**, como haría un cliente que reintenta porque no recibió
la respuesta:

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
```

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
```

Los `id` son distintos: `b8aacc34` y `a8b9c138`. Cuente:

```bash
curl -s http://puerta:8080/api/pedidos
```

**Hay dos pedidos.** El usuario pidió un teclado y le van a llegar dos. En un sistema real
esto es un cargo duplicado en una tarjeta.

### 9.3 Con clave de idempotencia

Limpie y repita, pero añadiendo la cabecera `Idempotency-Key`:

```bash
curl -X DELETE http://puerta:8080/api/pedidos
```

```bash
curl -i -X POST -H 'Content-Type: application/json' -H 'Idempotency-Key: pedido-001' -d '{"producto_id":2}' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 201 Created
... "id": "d595c90b" ...
```

Exactamente la misma petición, con la misma clave:

```bash
curl -i -X POST -H 'Content-Type: application/json' -H 'Idempotency-Key: pedido-001' -d '{"producto_id":2}' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 200 OK
{
  "instancia": "pedidos-6d4f7a8b9-m3prs",
  "pedido": { "id": "d595c90b", ... },
  "repetido": true,
  "nota": "clave de idempotencia ya usada; no se creó un pedido nuevo"
}
```

**Tres cosas que mirar:**

1. El `id` del pedido es **el mismo**: `d595c90b`. No se creó otro.
2. El código es **200**, no 201. No se ha creado nada en esta llamada, así que decir
   «Created» sería mentira.
3. Hay un campo `repetido: true` que lo dice explícitamente.

Confirme:

```bash
curl -s http://puerta:8080/api/pedidos
```

**Un solo pedido.** El reintento ya no duplica.

### 9.4 Ahora con reintentos automáticos activados

Suba los reintentos a 2 y repita el experimento del 9.2:

```bash
kubectl patch configmap ajustes --type merge -p '{"data":{"REINTENTOS":"2"}}'
```

```bash
kubectl rollout restart deployment/pedidos
```

```bash
kubectl rollout status deployment/pedidos
```

Haga lento el catálogo para que los reintentos se disparen:

```bash
kubectl set env deployment/catalogo RETARDO_MS=0
```

> El catálogo no tiene `RETARDO_MS`; el que lo tiene es el contador. Para forzar reintentos
> en pedidos, el camino es dejar el catálogo sin réplicas un instante:
> ```bash
> kubectl scale deployment catalogo --replicas=0
> ```

```bash
curl -i -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
```

Fíjese en el campo `intentos` de la respuesta: dice **3** (el primero más dos reintentos).
Y en los registros se ven los tres:

```bash
kubectl logs -l app=pedidos --tail=20
```

```
[pedidos-...] corr=a1b2c3 intento 1 fallido contra http://catalogo:8000/api/productos/1: no se pudo conectar
[pedidos-...] corr=a1b2c3 intento 2 fallido contra http://catalogo:8000/api/productos/1: no se pudo conectar
[pedidos-...] corr=a1b2c3 intento 3 fallido contra http://catalogo:8000/api/productos/1: no se pudo conectar
```

Restaure todo:

```bash
kubectl scale deployment catalogo --replicas=3
```

```bash
kubectl patch configmap ajustes --type merge -p '{"data":{"REINTENTOS":"0"}}'
```

```bash
kubectl rollout restart deployment/pedidos
```

> **La conclusión del paso, en una frase:** el reintento automático es seguro **solo** sobre
> operaciones idempotentes. Activarlo sobre un `POST` que crea algo, sin clave de
> idempotencia, no mejora la fiabilidad: multiplica los efectos.

---

## Paso 10 — Rastrear una petición por tres servicios

Hemos visto que cada respuesta trae un campo `correlacion`. Ahora vamos a usarlo.

### 10.1 Enviar una petición con un identificador propio

Desde el pod `probador`:

```bash
curl -s -H 'X-Correlacion: MI-PRUEBA-001' -X POST -H 'Content-Type: application/json' -d '{"producto_id":3}' http://puerta:8080/api/pedidos
```

### 10.2 Buscar ese identificador en los tres servicios

Desde la **otra** terminal, la de `kubectl`:

```bash
kubectl logs -l app=puerta --tail=50 | grep MI-PRUEBA-001
```

```bash
kubectl logs -l app=pedidos --tail=50 | grep MI-PRUEBA-001
```

```bash
kubectl logs -l app=catalogo --tail=50 | grep MI-PRUEBA-001
```

En Windows, cambie `grep` por `Select-String`:

```bash
kubectl logs -l app=pedidos --tail=50 | Select-String MI-PRUEBA-001
```

Salida real de los tres, puesta en orden:

```
172.18.0.6 corr=MI-PRUEBA-001 "POST /api/pedidos HTTP/1.1" estado=201 destino=10.244.0.7:8000 tiempo_total=0.008 tiempo_servicio=0.008
[pedidos-6d4f7a8b9-m3prs] corr=MI-PRUEBA-001 "POST /api/pedidos HTTP/1.1" 201 -
[catalogo-7c9d8f5b4-xz9vl] corr=MI-PRUEBA-001 "GET /api/productos/3 HTTP/1.1" 200 -
```

**Ese es el recorrido completo de una petición**, reconstruido con un identificador y tres
`grep`. Se ve qué entró por la puerta, qué réplica de pedidos lo atendió, a qué réplica del
catálogo preguntó y cuánto tardó cada tramo.

> **Esto es rastreo distribuido en su forma más simple.** Herramientas como Jaeger o Zipkin
> hacen lo mismo con más lujo: dibujan el árbol de llamadas y miden cada tramo. Pero el
> mecanismo de fondo es exactamente este: un identificador que se propaga y se registra. El
> Laboratorio 04 lo lleva un paso más allá.

### 10.3 Sin el identificador no hay nada que hacer

Imagine que un pedido salió mal y solo tiene la hora. Mire el volumen de registros:

```bash
kubectl logs -l app=catalogo --tail=100 | wc -l
```

Con tres réplicas del catálogo, dos de pedidos y tráfico real, encontrar las líneas que
pertenecen a **una** petición entre todas las demás es impracticable sin el identificador.
Por eso la correlación no es un adorno.

---

## Paso 11 — El contrato de la API

### 11.1 Leerlo

Abra `contrato.yaml`. En Windows:

```bash
notepad contrato.yaml
```

En Linux o macOS:

```bash
less contrato.yaml
```

### 11.2 Verlo como documentación navegable

1. Abra **https://editor.swagger.io** en el navegador.
2. Menú *File* → *Import file* → elija su `contrato.yaml`.
3. La columna derecha muestra la documentación generada, con cada ruta desplegable.

> Nada de lo que ve a la derecha se escribió a mano. Esa es la razón de ser de un contrato
> formal: **un archivo, muchos usos**. De aquí salen también clientes generados
> automáticamente y pruebas de contrato.

### 11.3 Comprobar que el contrato no miente

Un contrato que no coincide con la realidad es peor que no tener contrato. Verifique tres
afirmaciones suyas, desde el pod `probador`:

**Dice que `GET /api/productos/{id}` devuelve 404 si no existe:**

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://puerta:8080/api/productos/99
```

**Dice que `POST /api/pedidos` con producto inexistente devuelve 404, no 503:**

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"producto_id":99}' -o /dev/null -w "%{http_code}\n" http://puerta:8080/api/pedidos
```

**Dice que una clave de idempotencia repetida devuelve 200:**

```bash
curl -s -X POST -H 'Content-Type: application/json' -H 'Idempotency-Key: verificacion' -d '{"producto_id":1}' -o /dev/null -w "%{http_code}\n" http://puerta:8080/api/pedidos
```

```bash
curl -s -X POST -H 'Content-Type: application/json' -H 'Idempotency-Key: verificacion' -d '{"producto_id":1}' -o /dev/null -w "%{http_code}\n" http://puerta:8080/api/pedidos
```

Debe salir `404`, `404`, `201` y `200`. Si alguna no coincide, **el contrato está mal y hay
que corregirlo**: es un documento vivo, no un trámite.

---

## Paso 12 — Encontrar el defecto que queda

Este paso no tiene solución escrita. Es su punto de partida para la Actividad 6.

### 12.1 El experimento

Pedidos tiene **dos** réplicas. Cree varios pedidos y luego consulte la lista varias veces:

```bash
curl -X DELETE http://puerta:8080/api/pedidos
```

```bash
for i in 1 2 3 4; do curl -s -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos > /dev/null; done
```

```bash
for i in 1 2 3 4 5 6; do curl -s http://puerta:8080/api/pedidos | head -4; echo "---"; done
```

### 12.2 Qué va a ver

El campo `total` **cambia** según qué réplica responda: unas veces 1, otras 3, otras 2.
Como el contador del Laboratorio 02.

```json
{ "instancia": "pedidos-6d4f7a8b9-m3prs", "total": 3, ... }
{ "instancia": "pedidos-6d4f7a8b9-w8tvn", "total": 1, ... }
```

### 12.3 Por qué está así

Porque los pedidos se guardan **en la memoria de la réplica que los creó**. Es exactamente
el defecto que el contador acaba de dejar de tener, y en el proyecto base está sin arreglar.

**Está así a propósito.** Es el problema que la Actividad 6 le pide resolver, justificando
la decisión. El arreglo del contador que vio en el paso 4 es la pista: un servicio dueño del
estado. Pero para una lista de pedidos esa solución tiene límites, y descubrir cuáles es
parte del trabajo.

> Tres caminos posibles, y cada uno con consecuencias distintas: un servicio dueño del dato
> con una sola réplica (como el contador), una base de datos compartida, o una base de datos
> por servicio con replicación. El informe de la Actividad 6 debe elegir uno **y explicar
> qué descartó y por qué**.

### 12.4 Un segundo defecto, más sutil

Mire la clave de idempotencia con dos réplicas:

```bash
curl -s -X POST -H 'Content-Type: application/json' -H 'Idempotency-Key: k1' -d '{"producto_id":1}' http://puerta:8080/api/pedidos | grep '"id"'
```

Repita el mismo comando varias veces. **De vez en cuando crea un pedido nuevo en lugar de
devolver el existente.** ¿Por qué?

Porque la tabla de claves usadas también está en memoria, en cada réplica. Si el reintento
cae en la **otra** réplica, esta no conoce la clave y crea un pedido nuevo. La defensa contra
duplicados tiene el mismo defecto que pretendía arreglar.

> Anote este hallazgo. Es el tipo de observación que distingue un informe de maestría de un
> informe de pregrado: no basta con aplicar un patrón, hay que comprobar que la
> implementación del patrón sobrevive a la replicación.

---

## Paso 13 — Limpieza

Primero salga del pod `probador`:

```bash
exit
```

El pod se borra solo. Después, desde su carpeta de trabajo:

```bash
kubectl delete -f k8s/
```

En Windows:

```bash
kubectl delete -f k8s\
```

Compruebe que no queda nada:

```bash
kubectl get pods,services,configmap
```

Si va a seguir en la Semana 7, **no borre las imágenes**: se reutilizan. Si no va a seguir
hoy y usa minikube:

```bash
minikube stop
```

---

## Paso 14 — Análisis

Responda por escrito. Estas respuestas son el cuerpo argumentativo del informe de la
**Actividad 6** y la base del **Cuestionario 3**.

### Sobre el estado y el arreglo

1. En el paso 4, las tres réplicas del catálogo informaron el mismo número de visitas.
   Explique el mecanismo. ¿Por qué no bastaba con Kubernetes para lograrlo?

2. El contador tiene **una** réplica. Argumente por qué no se puede escalar a dos, y qué
   consecuencia tiene eso para la disponibilidad del sistema.

3. El paso 4.4 mostró que el catálogo «ganó corrección y perdió autonomía». Explique el
   intercambio con los datos que obtuvo. ¿En qué circunstancias preferiría la versión
   anterior, la que nunca fallaba pero mentía?

### Sobre la comunicación

4. Un pedido necesita el nombre y el precio del producto, y la petición solo envía
   `producto_id`. Describa la secuencia completa de llamadas desde su `curl` hasta la
   respuesta, nombrando los cuatro servicios.

5. Distinga 404, 500 y 503 con un ejemplo de cada uno tomado de este laboratorio. Explique
   qué debería hacer un cliente ante cada código.

6. Cuando el catálogo no responde, pedidos **rechaza** el pedido con 503. La alternativa
   sería aceptarlo como «pendiente de validación» y resolverlo después. Compare las dos
   opciones en términos de disponibilidad, consistencia y experiencia del usuario, y defienda
   una para su caso empresarial.

### Sobre la resiliencia

7. En el paso 8, el catálogo esperaba 2000 ms al contador y el contador tardaba 9000 ms. La
   respuesta llegó en 2,3 s con un 503. Explique qué habría pasado **sin** tiempo de espera,
   y relaciónelo con el concepto de fallo en cascada.

8. Al subir la espera del catálogo a 10 s, el error pasó a ser un 504 de la puerta a los 5 s.
   Enuncie la regla sobre el orden de los tiempos de espera en una cadena de servicios y
   justifíquela.

9. En el paso 9.2 dos peticiones idénticas crearon dos pedidos; en el 9.3, con
   `Idempotency-Key`, crearon uno. Defina idempotencia y explique por qué `GET` es idempotente
   por naturaleza y `POST` no.

### Sobre la arquitectura

10. El contador es `ClusterIP` y no se puede alcanzar desde fuera. Enumere dos riesgos
    concretos que eso evita.

11. La puerta no implementa ninguna regla de negocio: solo encamina, pone el identificador
    de correlación y corta esperas. Argumente por qué es deseable que sea así.

12. En el paso 12 encontró dos defectos en el servicio de pedidos. Descríbalos y **proponga
    una solución para cada uno**, indicando qué introduce en la arquitectura y qué cuesta.

**Conclusión (dos párrafos).** El primero: qué problema del Laboratorio 02 quedó resuelto hoy
y a cambio de qué. El segundo: qué queda por resolver en el sistema y cuál es su plan para la
Actividad 6.

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `error: the path "k8s/00-ajustes.yaml" does not exist` | No está en la carpeta de trabajo. | `cd` a la carpeta que contiene `contrato.yaml` y compruebe con `dir` o `ls`. |
| No encuentra la carpeta por ninguna parte | No clonó el repositorio o lo dejó en otro sitio. | Windows: `Get-ChildItem -Path $HOME -Recurse -Filter contrato.yaml \| Select-Object FullName`. Linux o macOS: `find ~ -name contrato.yaml`. |
| `failed to read dockerfile: open Dockerfile: no such file or directory` | Windows guardó el archivo como `Dockerfile.txt`. | Ejecute `.\construir.ps1`, que lo corrige solo. A mano: `Rename-Item contador\Dockerfile.txt Dockerfile`. |
| `curl : No es posible conectar...` con `InvokeWebRequestCommand` en el error | Está usando el alias `curl` de PowerShell, que es `Invoke-WebRequest`. | Escriba `curl.exe`. Con `-X POST` o `-H` el alias falla siempre. |
| `ErrImagePull` / `ImagePullBackOff` en los pods | El clúster no tiene las imágenes: las busca en Docker Hub, donde no existen. | Paso 2.2: cargue las cuatro con `minikube image load` o `kind load docker-image`. |
| `Service "puerta" is invalid: spec.ports[0].nodePort: Invalid value: 30080: provided port is already allocated` | El Service del Laboratorio 02 sigue ocupando ese puerto. | `kubectl delete service catalogo` y vuelva a aplicar `04-puerta.yaml`. |
| El pod `puerta` queda en `CrashLoopBackOff` | nginx resuelve los nombres de los servicios al arrancar. Si `catalogo` o `pedidos` no existen todavía, no arranca. | Aplique los manifiestos en orden (00, 01, 02, 03, 04). Si ya pasó: `kubectl rollout restart deployment/puerta`. |
| La puerta devuelve 502 aunque los pods estén `Running` | Borró y recreó un Service: su IP cambió y nginx tiene la vieja en caché. | `kubectl rollout restart deployment/puerta`. |
| `connection refused` al llamar a `puerta:8080` desde el pod `probador` | El pod `puerta` no está `Ready`. | `kubectl get pods -l app=puerta` y `kubectl describe pod <nombre>`. |
| `curl: (7) Failed to connect to localhost:30080: Could not connect to server` | `localhost:30080` solo funciona con Docker Desktop. Con minikube o kind el NodePort está en la IP interna del nodo. | Paso 3.2: `$PUERTA = (minikube service puerta --url)` y use `"$PUERTA/..."` en todos los `curl`. Compruebe antes que los pods estén `Running` con `kubectl get pods`. |
| `curl: (6) Could not resolve host: puerta` | Está ejecutando el `curl` **fuera** del clúster. Los nombres de Service solo resuelven dentro. | Use el pod `probador` del paso 3.1, o entre por el NodePort. |
| `/api/visitas` devuelve 503 y no entiende por qué | El contador no está disponible, o está lento. | `kubectl get pods -l app=contador`, `kubectl logs -l app=contador`. Compruebe que `RETARDO_MS` sea 0: `kubectl set env deployment/contador RETARDO_MS=0`. |
| Cambió el ConfigMap y no pasó nada | Un ConfigMap leído como variable de entorno se aplica al arrancar el contenedor, no en caliente. | `kubectl rollout restart deployment/catalogo` (o el que corresponda). |
| Los pods quedan en `Pending` | El nodo no tiene recursos para las `requests` declaradas. Siete pods piden más que tres. | `kubectl describe pod <nombre>` y leer *Events*. Baje `replicas` del catálogo a 2, o dé más memoria al clúster. |
| `kubectl logs -l app=catalogo` mezcla las tres réplicas | Es lo que hace `-l`: junta los registros de todos los pods con esa etiqueta. | Para una sola: `kubectl logs <nombre-del-pod>`. Para distinguirlas, use el identificador de correlación. |
| El pod `probador` ya existe y no arranca otro | Quedó de un intento anterior que no se cerró con `exit`. | `kubectl delete pod probador --force` y vuelva a lanzarlo. |

---

## Comandos de referencia

| Acción | Comando |
|---|---|
| Ver los siete pods | `kubectl get pods -o wide` |
| Ver los cuatro servicios | `kubectl get services` |
| Ver a qué pods apunta un Service | `kubectl get endpoints catalogo` |
| Entrar al clúster con una terminal | `kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh` |
| Registros de un servicio completo | `kubectl logs -l app=pedidos --tail=50` |
| Seguir registros en vivo | `kubectl logs -l app=catalogo -f` |
| Rastrear una petición | `kubectl logs -l app=catalogo \| grep <identificador>` |
| Cambiar un ajuste | `kubectl patch configmap ajustes --type merge -p '{"data":{"REINTENTOS":"2"}}'` |
| Aplicar el cambio de ajuste | `kubectl rollout restart deployment/catalogo` |
| Cambiar una variable de entorno | `kubectl set env deployment/contador RETARDO_MS=9000` |
| Tumbar un servicio a propósito | `kubectl scale deployment contador --replicas=0` |
| Volver a levantarlo | `kubectl scale deployment contador --replicas=1` |
| Esperar a que un cambio termine | `kubectl rollout status deployment/catalogo` |
| Por qué un pod no arranca | `kubectl describe pod <nombre>` |
| Borrar todo el laboratorio | `kubectl delete -f k8s/` |

---

| ← | Semana 6 | → |
|---|---|---|
| [Bloque conceptual](01-apis-rest-y-comunicacion.md) | **Laboratorio 03** | [Actividad 4](../../actividades/actividad-4-tarea-2.md) · [Actividad 5](../../actividades/actividad-5-cuestionario-3.md) |
