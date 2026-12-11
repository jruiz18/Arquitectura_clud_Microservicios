# Laboratorio 04 — Despliegue, observabilidad y uso responsable de recursos

**Semana 7 · Unidad 3 · RAE 3 y 4 · 4 h en clase + 12 h de trabajo independiente**

## Propósito

El sistema de la Semana 6 funciona. Lo que no se puede hacer todavía es **responder
preguntas sobre él**:

- ¿Cuánto tarda de verdad en responder?
- Cuando algo va lento, ¿quién va lento?
- ¿Cuánta CPU y memoria consume realmente, frente a la que tiene reservada?
- ¿Cuánto costaría al mes en una nube de verdad?
- ¿Qué se podría recortar sin romper nada?

Hoy el sistema deja de ser una caja negra que funciona y pasa a ser un sistema que se puede
medir. Y con los datos de esa medición se toman decisiones: ajustar recursos, activar el
escalado automático y proponer recortes defendibles.

> **Última semana de contenido.** Al final de esta semana se entrega la **Actividad 6**. El
> laboratorio produce las evidencias, y el paso 13 produce el cuerpo del informe.

---

## Cómo este laboratorio cierra la Actividad 6

| Paso de hoy | Qué produce | Apartado del informe |
|---|---|---|
| 1 y 2 | Cuatro imágenes v2 y el sistema desplegado con observabilidad | Evidencia de despliegue |
| 3 | Registro en JSON, consultable | Apartado de observabilidad |
| 4 | Métricas de los tres servicios | Apartado de observabilidad |
| 5 | Rastreo de una petición, con el tiempo de cada tramo | Diagnóstico y análisis de latencia |
| 6 | **Tabla de consumo real frente a lo reservado** | Núcleo del apartado de uso responsable |
| 7 | Autoescalado funcionando con datos medidos | Apartado de elasticidad |
| 8 y 9 | Secretos fuera de la imagen, contenedores restringidos | Apartado de seguridad operativa |
| 10 | `costos.md` relleno, con tres reducciones concretas | Apartado de gestión de costos |
| 11 | Despliegue fuera del portátil | Evidencia de despliegue en la nube |
| 12 | Limpieza verificada | Evidencia de uso responsable |
| 13 | Respuestas del análisis | Cuerpo argumentativo del informe |

> **Guarde cada salida en pantalla.** Un informe que afirma «se redujo el consumo un 40 %»
> sin la medición antes y después no puntúa. Las capturas de hoy **son** la entrega.

---

## Qué cambia respecto al Laboratorio 03

La lógica del sistema **no cambia**: los mismos cuatro servicios, las mismas rutas, el mismo
comportamiento. Lo que se añade es la capacidad de verlo por dentro.

| | Laboratorio 03 | Laboratorio 04 |
|---|---|---|
| Registro | Texto corrido, legible a ojo | **JSON, una línea por petición**, consultable |
| Duración de cada petición | No se medía | Medida en milisegundos, en cada línea |
| Métricas | Ninguna | `/metrics` en los tres servicios, formato Prometheus |
| Código de la observabilidad | — | `comun/observabilidad.py`, **una biblioteca compartida** |
| Réplicas de la puerta | 1 (punto único de fallo) | **2** |
| Usuario del contenedor | `appuser`, por el Dockerfile | Además **exigido** por el manifiesto |
| Sistema de archivos | De lectura y escritura | **De solo lectura** |
| Operación de borrado | Abierta a cualquiera | Protegida con un token de un **Secret** |
| Escalado | Manual, con `kubectl scale` | **Automático**, por consumo de CPU |
| Contexto de construcción | La carpeta del servicio | **La carpeta del laboratorio** (ver paso 1) |

> **El cambio del contexto de construcción es el que más errores causa.** Léase el paso 1
> antes de teclear `docker build`.

---

## Resultados esperados

Al terminar usted habrá:

- [ ] Construido las cuatro imágenes v2, con el contexto de construcción correcto.
- [ ] Leído el registro de una petición en JSON, con su duración.
- [ ] Consultado `/metrics` y entendido la diferencia entre `counter` y `gauge`.
- [ ] **Rastreado una petición** y localizado en qué tramo se fue el tiempo.
- [ ] **Medido el consumo real** y calculado cuánta capacidad reservada se desperdicia.
- [ ] Ajustado `requests` con ese dato, no por intuición.
- [ ] Visto el escalado automático añadir réplicas bajo carga.
- [ ] Comprobado que un Secret de Kubernetes **no está cifrado**.
- [ ] Verificado que el contenedor corre sin privilegios y sin poder escribir.
- [ ] Estimado el costo mensual y propuesto tres reducciones con números.
- [ ] Desplegado el sistema fuera de su portátil.
- [ ] Dejado el entorno limpio, y comprobado que lo está.

---

## Archivos

Están en [`laboratorio-04/`](laboratorio-04/):

```
laboratorio-04/
├── comun/
│   └── observabilidad.py      biblioteca compartida: métricas y registro
├── contador/   app.py  Dockerfile
├── catalogo/   app.py  Dockerfile
├── pedidos/    app.py  Dockerfile
├── puerta/     nginx.conf  Dockerfile
├── k8s/
│   ├── 00-ajustes.yaml        ConfigMap
│   ├── 00-secreto.yaml        Secret con el token administrativo
│   ├── 01-contador.yaml
│   ├── 02-catalogo.yaml
│   ├── 03-pedidos.yaml
│   ├── 04-puerta.yaml         ahora con 2 réplicas
│   └── 05-autoescalado.yaml   HorizontalPodAutoscaler
├── .dockerignore              qué NO entra en las imágenes
├── contrato.yaml
├── costos.md                  plantilla de estimación, para rellenar
├── construir.sh    construir.ps1
├── desplegar.sh    desplegar.ps1
└── medir.sh        medir.ps1   ← la herramienta nueva de esta semana
```

---

## Antes de empezar: dónde está cada cosa

### La carpeta de trabajo es la que contiene `medir.sh` y la carpeta `comun`

Identifíquela **por su contenido**, no por una ruta memorizada.

**Si clonó el repositorio completo:**

```
...\Arquitectura_clud_Microservicios\docs\unidad-3\semana-07\laboratorio-04
```

**Si solo copió la carpeta `docs` a su equipo:**

```
C:\Users\<su-usuario>\docs\unidad-3\semana-07\laboratorio-04
```

Donde dice `<su-usuario>` va su nombre de usuario de Windows. Para verlo:

```bash
echo $env:USERNAME
```

### Si no sabe dónde quedó

En Windows (PowerShell):

```bash
Get-ChildItem -Path $HOME -Recurse -Filter costos.md | Select-Object FullName
```

En Linux o macOS:

```bash
find ~ -name costos.md
```

### Sitúese ahí y compruebe

```bash
cd C:\Users\<su-usuario>\docs\unidad-3\semana-07\laboratorio-04
```

No siga sin ver la lista completa. En Windows:

```bash
dir
```

En Linux o macOS:

```bash
ls
```

Debe aparecer: `comun`, `contador`, `catalogo`, `pedidos`, `puerta`, `k8s`, `contrato.yaml`,
`costos.md`, y los seis scripts.

> **Atajo.** Los seis scripts se sitúan solos, así que se pueden invocar desde cualquier
> sitio. **El resto de los comandos, no.**

### Diferencias de Windows, otra vez

| En los apuntes verá | En Windows (PowerShell) escriba |
|---|---|
| `curl` | `curl.exe` |
| `ls` | `dir` |
| `bash medir.sh` | `.\medir.ps1` |
| `python3` | `python` |
| `k8s/00-ajustes.yaml` | `k8s\00-ajustes.yaml` |
| `grep algo` | `Select-String algo` |

---

## Paso 0 — Preparar el terreno

### 0.1 Las tres comprobaciones de siempre

```bash
docker ps
```

```bash
kubectl get nodes
```

```bash
kubectl config current-context
```

Anote lo que diga el tercero: hará falta para saber cómo entrar al sistema.

### 0.2 Borrar el sistema del Laboratorio 03

Los dos laboratorios usan los mismos nombres de Deployment y el mismo puerto 30080. Conviene
empezar limpio:

```bash
kubectl delete deployment contador catalogo pedidos puerta --ignore-not-found
```

```bash
kubectl delete service contador catalogo pedidos puerta --ignore-not-found
```

```bash
kubectl delete configmap ajustes --ignore-not-found
```

Compruebe que no queda nada:

```bash
kubectl get pods
```

### 0.3 Instalar `metrics-server`

**Este paso es el que decide si el laboratorio funciona entero o a medias.** Sin
`metrics-server`, los pasos 6 y 7 no se pueden hacer: no hay forma de medir el consumo real
ni de autoescalar.

Compruebe si ya está:

```bash
kubectl top nodes
```

| Si responde | Situación |
|---|---|
| Una tabla con CPU y memoria | Ya está. Siga al paso 1. |
| `error: Metrics API not available` | Falta instalarlo. Siga leyendo. |

**Con minikube**, es un comando:

```bash
minikube addons enable metrics-server
```

**Con Docker Desktop o kind:**

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

Espere un minuto y vuelva a comprobar:

```bash
kubectl top nodes
```

**Si se queda en `error: Metrics API not available` después de instalarlo**, mire si su pod
arrancó:

```bash
kubectl get pods -n kube-system -l k8s-app=metrics-server
```

```bash
kubectl logs -n kube-system -l k8s-app=metrics-server --tail=20
```

Si en los registros aparece algo sobre certificados (`x509`, `unable to verify`), es el
problema conocido de los clústeres locales: `metrics-server` no confía en el certificado del
nodo. Se resuelve así:

```bash
kubectl patch deployment metrics-server -n kube-system --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
```

```bash
kubectl rollout status deployment/metrics-server -n kube-system
```

> `--kubelet-insecure-tls` desactiva la verificación del certificado. **En un clúster local
> de práctica es aceptable; en producción, no.** Es un buen ejemplo de una decisión que
> depende del entorno, y de por qué los apuntes deben decirlo en lugar de dar el comando a
> secas.

Si después de esto sigue sin funcionar, **continúe de todas formas**: los pasos 3, 4, 5, 8,
9, 10 y 12 no lo necesitan. El paso 6 tiene una alternativa manual que se explica allí.

---

## Paso 1 — Construir las imágenes v2

### 1.1 El cambio que hay que entender antes de teclear

En el Laboratorio 03 se construía así:

```bash
docker build -t servicio-catalogo:2.0 catalogo
```

Ese último argumento, `catalogo`, es el **contexto de construcción**: la carpeta cuyo
contenido Docker puede copiar. Hoy eso ya no sirve, y el comando correcto es:

```bash
docker build -t servicio-catalogo:2.0 -f catalogo/Dockerfile .
```

| Parte | Qué significa |
|---|---|
| `-f catalogo/Dockerfile` | Dónde está el Dockerfile |
| `.` (el punto final) | El contexto: **esta** carpeta, no la del servicio |

**Por qué.** Los tres servicios de Python copian `comun/observabilidad.py`, que está **fuera**
de la carpeta de cada servicio. Docker solo puede copiar archivos que estén dentro del
contexto. Con el contexto en `catalogo`, ese `COPY` falla con *file not found* por más que el
archivo exista en el disco.

> Si olvida el `-f` y el punto, el error que verá es:
> ```
> ERROR: failed to solve: failed to compute cache key:
> failed to calculate checksum of ref ...: "/comun/observabilidad.py": not found
> ```
> No significa que falte el archivo. Significa que está fuera del contexto.

### 1.2 La forma corta

En Windows:

```bash
.\construir.ps1
```

En Linux o macOS:

```bash
bash construir.sh
```

### 1.3 La forma larga

Los cuatro comandos, desde la carpeta `laboratorio-04`:

```bash
docker build -t servicio-contador:2.0 -f contador/Dockerfile .
```

```bash
docker build -t servicio-catalogo:2.0 -f catalogo/Dockerfile .
```

```bash
docker build -t servicio-pedidos:2.0 -f pedidos/Dockerfile .
```

```bash
docker build -t puerta:2.0 -f puerta/Dockerfile .
```

### 1.4 Comprobar

```bash
docker images
```

```
REPOSITORY          TAG   SIZE
puerta              2.0   48.2MB
servicio-pedidos    2.0   119MB
servicio-catalogo   2.0   119MB
servicio-contador   2.0   119MB
```

### 1.5 Mire el `.dockerignore` y entienda para qué está

```bash
notepad .dockerignore
```

```bash
cat .dockerignore
```

Con el contexto puesto en la carpeta completa, **Docker enviaría al motor todo lo que hay
ahí**: manifiestos, scripts, documentación. Nada de eso debe estar dentro de una imagen.

Dos razones, y la segunda es la importante:

1. **Tamaño.** Cada archivo del contexto se envía en cada construcción.
2. **Seguridad.** Lo que entra en la imagen se distribuye con ella. Un archivo con
   credenciales que se cuele en el contexto queda **dentro de la imagen para siempre**,
   incluso si una capa posterior lo borra: las capas anteriores siguen ahí y se pueden
   extraer.

---

## Paso 2 — Desplegar

### 2.1 La forma corta

```bash
.\desplegar.ps1
```

```bash
bash desplegar.sh
```

El script comprueba las imágenes, detecta el clúster, avisa si falta `metrics-server`,
aplica los siete manifiestos en orden y espera a que todo esté listo.

### 2.2 La forma larga

Cargar las imágenes en el clúster, con **minikube**:

```bash
minikube image load servicio-contador:2.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:2.0
```

Con **kind**:

```bash
kind load docker-image servicio-contador:2.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:2.0 --name kind
```

Con **Docker Desktop**: nada.

Aplicar, en este orden:

```bash
kubectl apply -f k8s/00-ajustes.yaml
```

```bash
kubectl apply -f k8s/00-secreto.yaml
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

```bash
kubectl apply -f k8s/05-autoescalado.yaml
```

### 2.3 Comprobar

```bash
kubectl get pods
```

Ahora son **ocho** pods, no siete: la puerta tiene dos réplicas.

```bash
kubectl get hpa
```

```
NAME       REFERENCE             TARGETS        MINPODS  MAXPODS  REPLICAS
catalogo   Deployment/catalogo   cpu: 1%/70%    2        6        3
```

Si en `TARGETS` aparece `<unknown>`, falta `metrics-server`: vuelva al paso 0.3.

### 2.4 Abra la terminal de pruebas y déjela abierta

```bash
kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh
```

```bash
curl http://puerta:8080/health
```

> Trabaje con **dos ventanas de terminal**: esta para los `curl`, otra para los `kubectl`.

---

## Paso 3 — El registro, ahora consultable

### 3.1 Generar una petición y mirar el registro

Desde el pod `probador`:

```bash
curl -s http://puerta:8080/api/productos/2
```

Desde la otra terminal:

```bash
kubectl logs -l app=catalogo --tail=3
```

Salida real:

```json
{"ts":"2026-12-11T05:29:25.113+00:00","servicio":"catalogo","instancia":"catalogo-7c9d8f5b4-2kxmp","corr":"28bff7252c7e","metodo":"GET","ruta":"/api/productos/2","codigo":200,"ms":0.36}
```

Compare con la misma línea en el Laboratorio 03:

```
[catalogo-7c9d8f5b4-2kxmp] corr=28bff7252c7e "GET /api/productos/2 HTTP/1.1" 200 -
```

| | Lab 03 | Lab 04 |
|---|---|---|
| ¿Se lee a ojo? | Mejor | Peor |
| ¿Trae la duración? | **No** | Sí: `0.36` ms |
| ¿Se puede consultar? | Con expresiones regulares frágiles | Sí, es un objeto con campos |

### 3.2 La prueba de que ahora se puede consultar

Una pregunta que en el Laboratorio 03 era impracticable: **¿cuántas peticiones tardaron más
de 1 ms?**

Genere algo de tráfico desde el pod `probador`:

```bash
for i in $(seq 1 30); do curl -s -o /dev/null http://puerta:8080/api/visitas; done
```

Y desde la otra terminal:

```bash
kubectl logs -l app=catalogo --tail=200 | grep '^{' | python3 -c "
import sys, json
n = lentas = 0
for l in sys.stdin:
    d = json.loads(l); n += 1
    if d['ms'] > 1.0: lentas += 1
print(f'{n} peticiones, {lentas} por encima de 1 ms')
"
```

En Windows:

```bash
kubectl logs -l app=catalogo --tail=200 | Select-String '^{' | ForEach-Object { $_.Line | ConvertFrom-Json } | Where-Object { $_.ms -gt 1.0 } | Measure-Object
```

### 3.3 Con `jq`, si lo tiene instalado

```bash
kubectl logs -l app=catalogo --tail=100 | jq -r 'select(.ms > 1) | "\(.ms) ms  \(.ruta)"'
```

```bash
kubectl logs -l app=pedidos --tail=100 | jq -r 'select(.codigo >= 400) | "\(.codigo) \(.ruta) corr=\(.corr)"'
```

> **Este es el punto del paso.** Un registro en texto corrido se lee; un registro
> estructurado se **consulta**. Esa diferencia es lo que separa «tener logs» de «tener
> observabilidad», y es la razón por la que todo recolector serio —Loki, Elasticsearch,
> CloudWatch— espera JSON.

### 3.4 El registro de la puerta tiene dos campos que nadie más tiene

```bash
kubectl logs -l app=puerta --tail=2
```

Salida real:

```json
{"ts":"2026-12-11T05:30:59+00:00","servicio":"puerta","instancia":"263ac6205520","corr":"c740cf417c297434ee43b3d76248effe","metodo":"POST","ruta":"/api/pedidos","codigo":201,"ms_total":0.003,"ms_servicio":"0.003","destino":"172.18.0.4:8000","bytes":385,"cliente":"172.18.0.6"}
```

| Campo | Qué mide |
|---|---|
| `ms_total` | Lo que tardó la petición completa, **visto por el cliente** |
| `ms_servicio` | Lo que tardó el servicio interno en responder |
| `destino` | **Qué pod concreto** atendió |

**La diferencia entre los dos tiempos es el diagnóstico.** Si `ms_total` es 500 y
`ms_servicio` es 490, el problema está en el servicio interno. Si `ms_total` es 500 y
`ms_servicio` es 10, el problema está en la puerta o en la red, y mirar el servicio interno
es perder el tiempo.

Esa distinción **no se puede hacer desde dentro de un servicio**: un servicio solo sabe
cuánto tardó él.

> **Detalle de formato:** `ms_servicio` va entre comillas y `ms_total` no. No es un
> descuido. `$upstream_response_time` de nginx puede venir vacío (cuando la puerta responde
> sola, como en `/health`) o traer varios valores separados por comas (cuando hubo
> reintentos). Un número no admite eso; una cadena, sí. Es el tipo de detalle que rompe un
> analizador en producción.

---

## Paso 4 — Las métricas

### 4.1 Mirarlas

Desde el pod `probador`:

```bash
curl http://catalogo:8000/metrics
```

Salida real, recortada:

```
# HELP peticiones_total Peticiones HTTP atendidas por este servicio.
# TYPE peticiones_total counter
peticiones_total{servicio="catalogo",ruta="/api/productos",codigo="200"} 15
peticiones_total{servicio="catalogo",ruta="/api/productos/{id}",codigo="200"} 13
peticiones_total{servicio="catalogo",ruta="/api/productos/{id}",codigo="404"} 2
peticiones_total{servicio="catalogo",ruta="/api/visitas",codigo="201"} 6
peticiones_total{servicio="catalogo",ruta="/health",codigo="200"} 31
# TYPE duracion_segundos_suma counter
duracion_segundos_suma{servicio="catalogo",ruta="/api/productos"} 0.005714
# TYPE duracion_segundos_cuenta counter
duracion_segundos_cuenta{servicio="catalogo",ruta="/api/productos"} 12
# TYPE dependencia_fallos_total counter
dependencia_fallos_total{servicio="catalogo",dependencia="ninguna"} 0
# TYPE tiempo_en_pie_segundos gauge
tiempo_en_pie_segundos{servicio="catalogo"} 1.8
# TYPE productos_en_catalogo gauge
productos_en_catalogo{servicio="catalogo"} 3
```

### 4.2 `counter` frente a `gauge`

La línea `# TYPE` no es decorativa:

| Tipo | Qué es | Ejemplo | Qué se calcula con él |
|---|---|---|---|
| `counter` | Solo sube. Se reinicia a cero si el pod reinicia | `peticiones_total` | **Tasas**: peticiones por segundo |
| `gauge` | Sube y baja | `tiempo_en_pie_segundos` | **Valor actual** |

Calcular una tasa sobre un `gauge` no tiene sentido, y confundirlos es un error frecuente en
los tableros.

### 4.3 La latencia media sale de dos métricas

No hay una métrica «latencia media». Hay dos, y se dividen:

```
latencia media = duracion_segundos_suma / duracion_segundos_cuenta
```

Hágalo con los números de arriba: `0.005714 / 12 = 0,476 ms`.

> **Y aquí viene la advertencia importante.** La media esconde los casos lentos. Si 99
> peticiones tardan 10 ms y una tarda 10 s, la media son 110 ms y **nadie ve el problema**.
>
> Lo que de verdad importa son los percentiles: el p95 («el 95 % de las peticiones tardó
> menos que esto») y el p99. Para calcularlos hace falta un **histograma**, que guarda cuántas
> peticiones cayeron en cada rango de duración. Este laboratorio no lo implementa a propósito:
> la biblioteca `prometheus_client` lo hace bien y reescribirlo a mano no aportaría nada.
>
> **En su informe, no presente una media sin decir que es una media.**

### 4.4 La normalización de rutas, y el problema que evita

Consulte tres productos distintos:

```bash
curl -s -o /dev/null http://puerta:8080/api/productos/1
```

```bash
curl -s -o /dev/null http://puerta:8080/api/productos/2
```

```bash
curl -s -o /dev/null http://puerta:8080/api/productos/3
```

Y mire la métrica:

```bash
curl -s http://catalogo:8000/metrics | grep 'productos/{id}'
```

**Las tres se agruparon en una sola serie**, `/api/productos/{id}`, no en tres.

Si no se agruparan, cada identificador consultado crearía una serie nueva. Eso tiene nombre
—**explosión de cardinalidad**— y es la forma más común de tumbar un sistema de métricas. Un
cliente mal escrito, o alguien malintencionado, pide identificadores inventados y genera
millones de series.

Puede verlo en el código:

```bash
grep -A 12 "def normalizar_ruta" comun/observabilidad.py
```

### 4.5 Métricas propias de cada servicio

```bash
curl -s http://pedidos:8000/metrics | grep pedidos_
```

```
pedidos_registrados{servicio="pedidos"} 8
pedidos_valor_total{servicio="pedidos"} 18400000
```

> La segunda es una **métrica de negocio**, no técnica. Un tablero que solo muestra CPU y
> latencia no dice si el sistema está haciendo su trabajo. Un desplome de
> `pedidos_valor_total` con la CPU perfectamente normal es una incidencia grave que ninguna
> métrica técnica detecta.

### 4.6 Las anotaciones que preparan la recolección

```bash
kubectl get pod -l app=catalogo -o jsonpath='{.items[0].metadata.annotations}'
```

```
{"prometheus.io/path":"/metrics","prometheus.io/port":"8000","prometheus.io/scrape":"true"}
```

> Son una **convención**, no una característica de Kubernetes. Si no hay un Prometheus
> configurado para leerlas, no hacen nada. Se ponen igualmente: el día que se instale, el
> sistema ya está listo. Instalar Prometheus y Grafana queda fuera del laboratorio por
> tiempo, no por falta de importancia.

---

## Paso 5 — Rastrear una petición de punta a punta

### 5.1 Enviar una petición marcada

Desde el pod `probador`:

```bash
curl -s -H 'X-Correlacion: RASTREO-FINAL' -X POST -H 'Content-Type: application/json' -d '{"producto_id":3}' http://puerta:8080/api/pedidos
```

### 5.2 Buscarla en los cuatro servicios

Desde la otra terminal, uno por uno:

```bash
kubectl logs -l app=puerta --tail=100 | grep RASTREO-FINAL
```

```bash
kubectl logs -l app=pedidos --tail=100 | grep RASTREO-FINAL
```

```bash
kubectl logs -l app=catalogo --tail=100 | grep RASTREO-FINAL
```

```bash
kubectl logs -l app=contador --tail=100 | grep RASTREO-FINAL
```

En Windows, `Select-String RASTREO-FINAL` en lugar de `grep`.

### 5.3 Qué va a ver, y cómo leerlo

```json
{"servicio":"puerta","corr":"RASTREO-FINAL","ruta":"/api/pedidos","codigo":201,"ms_total":0.008,"ms_servicio":"0.008","destino":"10.244.0.7:8000"}
{"servicio":"pedidos","corr":"RASTREO-FINAL","metodo":"POST","ruta":"/api/pedidos","codigo":201,"ms":6.42}
{"servicio":"catalogo","corr":"RASTREO-FINAL","metodo":"GET","ruta":"/api/productos/3","codigo":200,"ms":0.41}
```

El contador **no aparece**, y eso también es información: crear un pedido no toca el
contador. El rastreo confirma el diagrama de la arquitectura.

Reconstruya el reparto del tiempo:

| Tramo | Tiempo | Cómo se obtiene |
|---|---|---|
| Total visto por el cliente | 8,00 ms | `ms_total` de la puerta |
| Del cual, trabajo de `pedidos` | 6,42 ms | `ms` de pedidos |
| Del cual, trabajo de `catalogo` | 0,41 ms | `ms` de catálogo |
| **Pedidos, sin contar la espera al catálogo** | **6,01 ms** | 6,42 − 0,41 |
| Puerta y red | 1,58 ms | 8,00 − 6,42 |

> **Eso es un rastreo distribuido.** Un identificador, cuatro registros y una resta. Jaeger y
> Zipkin dibujan esto en una cascada y lo hacen bonito, pero el mecanismo de fondo es
> exactamente el que acaba de usar.

### 5.4 Ahora encuentre un problema de verdad

Haga lento el contador:

```bash
kubectl set env deployment/contador RETARDO_MS=1500
```

```bash
kubectl rollout status deployment/contador
```

Desde el pod `probador`:

```bash
curl -s -H 'X-Correlacion: LENTO-001' -o /dev/null -w "cliente vio: %{time_total}s\n" http://puerta:8080/api/visitas
```

Y diagnostique **sin saber de antemano** dónde está el problema:

```bash
kubectl logs -l app=puerta --tail=50 | grep LENTO-001
```

```bash
kubectl logs -l app=catalogo --tail=50 | grep LENTO-001
```

```bash
kubectl logs -l app=contador --tail=50 | grep LENTO-001
```

La puerta dirá que tardó ~1,5 s. El catálogo dirá que tardó ~1,5 s. El contador dirá que
tardó ~1,5 s. **El último de la cadena que acumula el tiempo es el culpable**, y los tiempos
de los anteriores son solo su espera.

Restaure:

```bash
kubectl set env deployment/contador RETARDO_MS=0
```

```bash
kubectl rollout status deployment/contador
```

---

## Paso 6 — Medir el consumo real y ajustar los recursos

**El paso central del laboratorio.** Todo lo anterior era para poder hacer esto.

### 6.1 Generar carga y medir

Desde la terminal de `kubectl`, en la carpeta `laboratorio-04`:

```bash
bash medir.sh 60
```

```bash
.\medir.ps1 60
```

El `60` son rondas de peticiones: genera tráfico y después mide. Tarda un par de minutos.

### 6.2 Qué imprime

Salida real del analizador de métricas:

```
  servicio   ruta                     peticiones      media
  ----------------------------------------------------------
  catalogo   /api/productos                   15     0.50 ms
  catalogo   /api/productos/{id}              15     0.46 ms
  catalogo   /api/visitas                      6     3.91 ms
  catalogo   /health                          31     0.52 ms
  contador   /api/contador/{clave}             6     0.48 ms
  contador   /health                          31     0.54 ms
  pedidos    /api/pedidos                     12     3.01 ms
  pedidos    /health                          13     0.47 ms

  Peticiones por código de estado:
    catalogo   /api/productos/{id}      404       2
    pedidos    /api/pedidos             401       2
    ...

  Métricas propias de cada servicio:
    catalogo   productos_en_catalogo        3
    contador   contador_valor_total         6
    pedidos    pedidos_registrados          8
    pedidos    pedidos_valor_total          18,400,000
```

**Lea esa tabla con atención, porque hay tres cosas que saltan a la vista:**

1. **`/health` es la ruta más visitada de todas**, con 31 peticiones frente a las 15 de
   `/api/productos`. No es tráfico de usuarios: son las sondas de Kubernetes. Con
   `periodSeconds: 5`, cada pod recibe 12 por minuto; 17 280 al día. Las sondas **son**
   tráfico, consumen CPU y, si se registran, generan volumen que se paga.

2. **`/api/visitas` es ocho veces más lenta que `/api/productos`** (3,91 ms frente a
   0,50 ms). La razón es que `/api/visitas` sale a la red a preguntarle al contador y
   `/api/productos` no. **El costo de una dependencia de red, medido.**

3. **`/api/pedidos` tarda 3,01 ms** porque también sale a la red, a preguntar al catálogo.
   Un salto de red cuesta unos 2,5 ms en una red local. En la nube, con los servicios en
   zonas distintas, serían decenas.

### 6.3 El consumo real

La segunda parte de la salida:

```
  POD                                   CPU      MEMORIA
  ------------------------------------------------------
  catalogo-7c9d8f5b4-2kxmp              2m          18Mi
  catalogo-7c9d8f5b4-7nqrt              1m          17Mi
  ...

  Lo declarado en los manifiestos, para comparar:

  SERVICIO          req CPU      lim CPU      req MEM      lim MEM
  ----------------------------------------------------------------
  contador              25m         100m         48Mi        128Mi
  catalogo              50m         200m         64Mi        128Mi
  pedidos               50m         200m         64Mi        128Mi
  puerta                25m         100m         32Mi         64Mi
```

Si `kubectl top` no funciona, obtenga el dato a mano desde dentro de un pod:

```bash
kubectl exec deployment/catalogo -- cat /sys/fs/cgroup/memory.current
```

Eso devuelve bytes; divida por 1 048 576 para tener mebibytes.

### 6.4 Calcule el desperdicio

Rellene la tabla de §2.2 de [`costos.md`](laboratorio-04/costos.md):

| | CPU | Memoria |
|---|---|---|
| Reservado (suma de `requests` × réplicas) | 325 m | 352 Mi |
| Usado de verdad | ____ m | ____ Mi |
| **Desperdicio** | ____ m | ____ Mi |
| **Porcentaje aprovechado** | ____ % | ____ % |

> **Es muy probable que el porcentaje aprovechado le salga por debajo del 10 %.** Eso no es
> un error de medición: es lo normal cuando las `requests` se ponen a ojo. Y es exactamente
> el problema del uso responsable de recursos.
>
> Lo importante de entender: **el nodo cuenta las `requests` como ocupadas y no las puede dar
> a otro pod**, se usen o no. Reservar de más no es prudencia; es capacidad pagada que nadie
> aprovecha. Y hay un segundo efecto: unas `requests` infladas hacen que el nodo parezca
> lleno antes de tiempo, lo que dispara el escalado del clúster y añade nodos innecesarios.

### 6.5 Ajustar con el dato

Baje las `requests` a algo cercano al consumo observado, con margen. Si el catálogo consumió
2m de CPU y 18Mi de memoria:

```bash
kubectl set resources deployment/catalogo --requests=cpu=10m,memory=32Mi --limits=cpu=200m,memory=128Mi
```

```bash
kubectl rollout status deployment/catalogo
```

### 6.6 Comprobar que no rompió nada

```bash
bash medir.sh 30
```

Tres cosas que verificar:

```bash
kubectl get pods
```

- Ninguno en `OOMKilled` ni `CrashLoopBackOff`.
- Ninguno en `Pending`.
- La latencia media de la tabla, similar a la de antes.

> **Si aparece `OOMKilled`, bajó demasiado la memoria.** No es un fallo del ejercicio: es
> exactamente la información que buscaba. Súbala y anote el límite encontrado, que es un dato
> real de su sistema.

### 6.7 La asimetría entre `requests` y `limits`

Fíjese en que se ajustaron las `requests` pero **no** los `limits`. No es descuido:

| | Qué es | Qué pasa si se queda corto |
|---|---|---|
| `requests` | Lo que el nodo **reserva**. Decide dónde cabe el pod | El pod no arranca por falta de hueco |
| `limits` | El techo. Decide cuándo se corta | CPU: se ralentiza. **Memoria: el pod muere (`OOMKilled`)** |

La regla: **`requests` cerca del consumo habitual, `limits` con margen para los picos.**

Y una advertencia sobre el límite de memoria: a diferencia de la CPU, la memoria **no se
puede estrangular**. Un proceso que pide más memoria que su límite no va más despacio: se
muere. Por eso el límite de memoria se pone con holgura y el de CPU puede ser más ajustado.

---

## Paso 7 — Escalado automático

### 7.1 Ver el estado

```bash
kubectl get hpa
```

```
NAME       REFERENCE             TARGETS       MINPODS  MAXPODS  REPLICAS
catalogo   Deployment/catalogo   cpu: 2%/70%   2        6        3
```

Ese `2%/70%` significa: consumo medio actual el 2 % del objetivo, que es el 70 % **de las
`requests`**. No del límite, ni de la máquina.

> **Y de ahí sale la razón de que el paso 6 vaya antes de este.** Con `requests: cpu: 50m` y
> objetivo del 70 %, el autoescalador actúa a partir de 35m. Si las `requests` están infladas,
> el porcentaje nunca sube y **nunca escala**. Si están demasiado bajas, escala sin motivo.
>
> Autoescalar sobre `requests` inventadas es automatizar una decisión equivocada.

### 7.2 Provocar el escalado

En una terminal, deje el HPA a la vista:

```bash
kubectl get hpa -w
```

En otra, genere carga sostenida:

```bash
kubectl run carga --rm -i --image=curlimages/curl --restart=Never -- sh -c "while true; do curl -s -o /dev/null http://puerta:8080/api/visitas; done"
```

Observe la primera terminal durante dos o tres minutos. `TARGETS` debe subir y, al pasar del
70 %, `REPLICAS` empieza a crecer.

```bash
kubectl get pods -l app=catalogo
```

Corte la carga con `Ctrl+C` en la terminal del generador.

### 7.3 Y ahora observe cuánto tarda en bajar

Deje `kubectl get hpa -w` abierto. **No bajará en cinco minutos.**

Está en el manifiesto:

```bash
grep -A 10 "scaleDown" k8s/05-autoescalado.yaml
```

```yaml
    scaleDown:
      stabilizationWindowSeconds: 300
```

**Cinco minutos de observación antes de retirar una réplica, y es deliberado.** La asimetría
con la subida (30 s) tiene una razón:

- **Subir rápido** cuesta poco: una réplica de más durante un minuto es despreciable frente a
  rechazar peticiones.
- **Bajar despacio** evita la **oscilación**: con tráfico irregular, un autoescalador nervioso
  sube y baja sin parar, y cada cambio implica arrancar pods, pasar sondas y reequilibrar
  tráfico. Consume más que el exceso de capacidad que pretendía evitar.

### 7.4 Por qué `maxReplicas` es un control de gasto

```bash
grep -B 2 -A 2 "maxReplicas" k8s/05-autoescalado.yaml
```

> **Un autoescalador sin techo es una factura sin techo.** Si algo genera tráfico anómalo
> —un bucle en un cliente, un rastreador, un ataque—, el autoescalador responde escalando, y
> escalar cuesta dinero. `maxReplicas: 6` es una decisión económica disfrazada de parámetro
> técnico.

---

## Paso 8 — Secretos fuera de la imagen

### 8.1 La operación protegida

En el Laboratorio 03, `DELETE /api/pedidos` estaba abierta: cualquiera con acceso a la red
interna podía borrar todos los pedidos sin acreditarse. Hoy exige un token.

Desde el pod `probador`:

```bash
curl -i -X DELETE http://puerta:8080/api/pedidos
```

```
HTTP/1.1 401 Unauthorized
{
  "error": "se requiere autorizacion",
  "como": "cabecera Authorization: Bearer <token>"
}
```

Con el token correcto:

```bash
curl -i -X DELETE -H 'Authorization: Bearer token-de-practica-cambielo-en-su-proyecto' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 200 OK
{ "instancia": "pedidos-...", "borrados": 3 }
```

> **401 y no 403.** La diferencia: *401 Unauthorized* significa «no se ha acreditado»;
> *403 Forbidden*, «se acreditó, pero no tiene permiso». Aquí es lo primero. El nombre del
> 401 en la norma es desafortunado —dice *Unauthorized* cuando significa *unauthenticated*—
> y es una confusión habitual.

### 8.2 El token no está en la imagen

Compruébelo. Busque el token dentro de la imagen:

```bash
docker run --rm servicio-pedidos:2.0 grep -r "token-de-practica" /app
```

No lo encuentra. Ahora mire de dónde viene:

```bash
kubectl get deployment pedidos -o jsonpath='{.spec.template.spec.containers[0].env}'
```

Verá `secretKeyRef`. El código lee una variable de entorno y **no sabe de dónde salió**. Esa
indiferencia es lo que permite que mañana el secreto venga de Vault sin tocar una línea de
Python.

### 8.3 Fallar cerrado

Quite el Secret y mire qué pasa:

```bash
kubectl delete secret credenciales
```

```bash
kubectl rollout restart deployment/pedidos
```

```bash
kubectl rollout status deployment/pedidos
```

Desde el pod `probador`:

```bash
curl -i -X DELETE -H 'Authorization: Bearer token-de-practica-cambielo-en-su-proyecto' http://puerta:8080/api/pedidos
```

```
HTTP/1.1 503 Service Unavailable
{
  "error": "operacion administrativa no configurada",
  "detalle": "falta el Secret con TOKEN_ADMIN"
}
```

> **Sin secreto configurado, la operación se cierra en lugar de abrirse.** Se llama *fallar
> cerrado*, y es la diferencia entre un sistema seguro y una filtración. La alternativa
> —«si no hay token, no comprobar nada»— es como se abren los agujeros más graves.

Restaure:

```bash
kubectl apply -f k8s/00-secreto.yaml
```

```bash
kubectl rollout restart deployment/pedidos
```

### 8.4 Un Secret NO está cifrado

Esto sorprende a casi todo el mundo:

```bash
kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}'
```

Sale algo como `dG9rZW4tZGUtcHJhY3RpY2E...`. Deshágalo:

```bash
kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}' | base64 -d
```

En Windows:

```bash
[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String((kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}')))
```

**Ahí está el token en texto plano.** Base64 es una codificación, no un cifrado.

Qué protege entonces un Secret, de verdad:

| Sí protege | No protege |
|---|---|
| No aparece en `kubectl describe pod` | Que alguien con permiso de lectura lo lea |
| Se puede restringir con permisos (RBAC) distintos | — |
| Se monta en memoria, no en el disco del nodo | — |
| Puede cifrarse en reposo, **si el administrador lo configura** | — |

Y lea el aviso que el propio manifiesto lleva:

```bash
grep -A 20 "EL VALOR DE ESTE ARCHIVO" k8s/00-secreto.yaml
```

> **El token de este laboratorio está en texto plano, en un archivo, en un repositorio
> público.** Es exactamente lo que no se debe hacer. Está así para que el laboratorio
> funcione con un comando. Las tres alternativas correctas están en el manifiesto, y la
> pregunta 11 del análisis le pide elegir una.

---

## Paso 9 — El contenedor restringido

### 9.1 ¿Como qué usuario corre?

```bash
kubectl exec deployment/catalogo -- id
```

```
uid=1000(appuser) gid=1000(appuser) groups=1000(appuser)
```

**No es root.** Y ahora hay dos candados, no uno:

```bash
kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.securityContext}'
```

```json
{"runAsGroup":1000,"runAsNonRoot":true,"runAsUser":1000,"seccompProfile":{"type":"RuntimeDefault"}}
```

El Dockerfile tenía `USER appuser`. El manifiesto añade `runAsNonRoot: true`, que es una
**red de seguridad**: si alguien quita el `USER` del Dockerfile, el pod no arranca, en lugar
de arrancar con privilegios en silencio.

### 9.2 No puede escribir

```bash
kubectl exec deployment/catalogo -- touch /tmp/prueba
```

```bash
kubectl exec deployment/catalogo -- touch /app/malicioso.py
```

Los dos fallan con *Read-only file system*. Un atacante que logre ejecutar código no puede
dejar nada escrito.

```bash
kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.containers[0].securityContext}'
```

```json
{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true}
```

### 9.3 Y por qué la puerta es distinta

```bash
kubectl get deployment puerta -o jsonpath='{.spec.template.spec.securityContext}'
```

Está vacío. **La puerta no corre como usuario sin privilegios, y conviene saber por qué en
lugar de dejarlo pasar.**

La imagen oficial `nginx:alpine` está diseñada para arrancar como root: su script de entrada
ajusta la configuración y crea directorios de trabajo antes de ceder los procesos obreros al
usuario `nginx`. Compruébelo:

```bash
docker run --rm --entrypoint id puerta:2.0
```

```
uid=0(root) gid=0(root) ...
```

Si se le fuerza un usuario sin privilegios, **falla al arrancar**:

```
mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

Qué **sí** se pudo hacer, y está hecho: sistema de archivos de solo lectura, con volúmenes
temporales en los dos directorios que nginx necesita escribir.

```bash
kubectl get deployment puerta -o jsonpath='{.spec.template.spec.volumes}'
```

```bash
kubectl exec deployment/puerta -- touch /etc/nginx/malicioso.conf
```

El último falla: la configuración de nginx no se puede modificar.

> **Lo correcto en producción** sería `nginxinc/nginx-unprivileged`, una variante oficial
> preparada para correr sin root. No se usa aquí para no introducir una imagen más. Es la
> respuesta a la pregunta 10 del análisis.

### 9.4 El resumen de seguridad operativa

| Medida | Dónde está | Qué cierra |
|---|---|---|
| Usuario sin privilegios | Dockerfile + manifiesto | Un proceso comprometido no es root |
| `runAsNonRoot` | Manifiesto | Red de seguridad si el Dockerfile cambia |
| `readOnlyRootFilesystem` | Manifiesto | No se puede dejar nada escrito |
| `drop: ["ALL"]` | Manifiesto | Ninguna capacidad del kernel |
| `allowPrivilegeEscalation: false` | Manifiesto | No se puede ganar privilegios |
| Secretos en `Secret` | Manifiesto | El token no viaja en la imagen |
| `ClusterIP` en tres servicios | Manifiesto | Solo la puerta está expuesta |
| `.dockerignore` | Carpeta raíz | Nada sobra dentro de la imagen |
| Versión fija de la imagen base | Dockerfile | La imagen no cambia bajo sus pies |

---

## Paso 10 — Estimar el costo

Abra [`costos.md`](laboratorio-04/costos.md) y rellénelo con los datos del paso 6.

```bash
notepad laboratorio-04\costos.md
```

El trabajo tiene tres partes:

1. **§2** — los datos medidos. Ya los tiene del paso 6.
2. **§3** — la hoja de precios. Hay que consultar la calculadora del proveedor que elija y
   **anotar la fecha de consulta**. Los precios cambian; un precio sin fecha no vale.
3. **§4** — tres reducciones concretas, cada una con cuánto ahorra, qué arriesga y cómo se
   verifica.

> **La reducción 1 ya la hizo** en el paso 6.5: ajustar las `requests`. Tiene el antes y el
> después medidos. Las otras dos las propone usted, con sus números.

### 10.1 Compruebe el margen que se queda el sistema

Un dato que casi nadie mira y que cambia la estimación del tamaño del nodo:

```bash
kubectl describe node | grep -A 8 "Allocatable"
```

```bash
kubectl describe node | grep -A 8 "Capacity"
```

La diferencia entre `Capacity` y `Allocatable` es lo que se queda Kubernetes (kubelet,
kube-proxy, DNS) antes de que quede algo para sus pods. Un nodo de 2 vCPU y 4 GiB **no**
ofrece 2000m y 4096Mi a las aplicaciones.

---

## Paso 11 — Sacar el sistema de su portátil

El RAE 4 pide desplegar en una plataforma cloud. Hay dos caminos.

> **Decisión del módulo: el Camino A es el camino calificable.** No se exige una cuenta de
> pago ni un nivel gratuito de ningún proveedor para obtener la nota completa de la Actividad
> 6. El Camino B es opcional, para quien disponga de cuenta y quiera hacerlo; no otorga
> puntos adicionales, y quien lo siga asume la responsabilidad de apagar lo que cree (paso
> 12.3). Así está recogido en la
> [ficha de la Actividad 6](../../actividades/actividad-6-tarea-3.md).

### Camino A — Un clúster que no es el suyo (suficiente para la Actividad 6)

Lo que demuestra el requisito es que el sistema se despliega **a partir de los manifiestos,
en una máquina que no es la de desarrollo**. Opciones sin costo:

| Opción | Qué es | Cómo |
|---|---|---|
| **Entre compañeros** | El equipo despliega en el clúster de otro integrante | Pásele la carpeta `laboratorio-04` y que ejecute `desplegar.sh`. Si funciona sin tocar nada, los manifiestos son portables |
| **Un clúster limpio** | Borrar el clúster local y recrearlo | `minikube delete && minikube start` y después `desplegar.sh` |
| **Un segundo clúster** | Dos clústeres a la vez, para ver la portabilidad | `minikube start -p nube` y `kubectl config use-context nube` |

**La evidencia que vale** es la salida de `kubectl get pods` en un contexto distinto al suyo
habitual, más la captura de `curl` funcionando contra él.

> **Por qué esto es suficiente.** Lo que se evalúa es que el despliegue sea **declarativo y
> reproducible**: que los mismos siete manifiestos levanten el sistema en cualquier clúster
> conforme. Que el clúster esté en su portátil o en un centro de datos no cambia esa
> propiedad. Lo que la demostraría mal es desplegar a mano con `docker run` en un servidor.

### Camino B — Una nube de verdad (opcional, si tiene cuenta)

Si dispone de una cuenta con saldo o nivel gratuito, el despliegue es el mismo; solo cambia
cómo se obtiene el clúster y cómo llegan las imágenes.

**Lo que cambia, y son solo tres cosas:**

| | Clúster local | Nube |
|---|---|---|
| Las imágenes | `minikube image load` | Hay que **publicarlas en un registro** |
| `imagePullPolicy` | `IfNotPresent` | `IfNotPresent` sigue valiendo si la imagen está publicada |
| El acceso externo | `NodePort` 30080 | `LoadBalancer` o `Ingress` |

**Publicar las imágenes.** Con Docker Hub, que tiene nivel gratuito:

```bash
docker login
```

```bash
docker tag servicio-contador:2.0 SU-USUARIO/servicio-contador:2.0
```

```bash
docker push SU-USUARIO/servicio-contador:2.0
```

Repita con los cuatro, y cambie el campo `image:` de los manifiestos a `SU-USUARIO/...`.

> **Antes de publicar, pare y piense.** Una imagen en Docker Hub con nivel gratuito es
> **pública**: cualquiera la descarga. Compruebe que no contiene nada que no deba salir.
> Para eso está el `.dockerignore` del paso 1.5. Y el token del Secret **no** está en la
> imagen, lo comprobó en el paso 8.2: por eso se puede publicar sin exponerlo.

**Cambiar el acceso externo.** En la nube, `NodePort` no sirve: no hay un «localhost» del
nodo al que llegar. Cambie el tipo del Service de la puerta:

```bash
kubectl patch service puerta -p '{"spec":{"type":"LoadBalancer"}}'
```

```bash
kubectl get service puerta -w
```

Espere a que la columna `EXTERNAL-IP` deje de decir `<pending>`. Eso puede tardar varios
minutos: el proveedor está creando un balanceador de verdad.

> **Y ahí empieza a costar dinero.** Un balanceador se factura por hora **y existe aunque no
> reciba una sola petición**. Si hace este camino, **no olvide el paso 12**.

**Un aviso sobre los niveles gratuitos.** Varían, cambian y a veces exigen tarjeta. No se dan
aquí instrucciones por proveedor porque estarían desactualizadas antes de que usted las lea.
Consulte la documentación oficial del proveedor que elija, y mire bien **qué se factura
aparte del cómputo**: el plano de control gestionado y el balanceador suelen quedar fuera del
nivel gratuito.

---

## Paso 12 — Limpieza, y por qué cuenta como contenido

Apagar lo que no se usa es la acción de uso responsable más barata y la que menos se hace.

### 12.1 Pare lo que esté corriendo

En el pod `probador`:

```bash
exit
```

Si dejó el generador de carga, córtelo con `Ctrl+C`. Y compruebe que no queda vivo:

```bash
kubectl get pods
```

```bash
kubectl delete pod carga generador probador --ignore-not-found
```

### 12.2 Borre el sistema

Desde la carpeta `laboratorio-04`:

```bash
kubectl delete -f k8s/
```

En Windows: `kubectl delete -f k8s\`

```bash
kubectl get all
```

### 12.3 Si hizo el camino B, esto no es opcional

Un balanceador olvidado se factura todos los días. Dos comprobaciones:

```bash
kubectl get service --all-namespaces
```

```bash
kubectl get pvc --all-namespaces
```

No debe quedar ningún `LoadBalancer` ni ningún volumen. Y después, **borre el clúster desde
la consola del proveedor**: un clúster gestionado vacío sigue cobrando el plano de control.

### 12.4 Busque los restos de siete semanas

Esta parte va en el informe, en §5 de `costos.md`:

```bash
kubectl get all --all-namespaces
```

```bash
docker ps -a
```

```bash
docker images
```

Es muy probable que encuentre contenedores parados de los Laboratorios 01 y 02, e imágenes
`servicio-catalogo:1.0` que ya no usa nadie. **Anote lo que encuentre: es el primer dato del
apartado de uso responsable.**

Para limpiar:

```bash
docker container prune
```

```bash
docker image prune -a
```

> El segundo borra **todas** las imágenes que ningún contenedor use. Si va a repetir el
> laboratorio, no lo ejecute todavía.

Y si usa minikube y ha terminado:

```bash
minikube stop
```

---

## Paso 13 — Análisis

Responda por escrito. Esto **es** el cuerpo del informe de la Actividad 6.

### Sobre observabilidad

1. El registro pasó de texto corrido a JSON. Enuncie qué se ganó y qué se perdió, y
   justifique por qué el cambio vale la pena con un ejemplo de pregunta que antes no se podía
   responder.

2. La puerta registra `ms_total` y `ms_servicio`; los servicios de Python solo registran
   `ms`. Explique por qué la puerta puede medir algo que un servicio no puede medir sobre sí
   mismo, y dé un caso concreto en que esa diferencia cambie el diagnóstico.

3. En el paso 5.4 se diagnosticó un problema de latencia sin saber de antemano dónde estaba.
   Describa el método que siguió. ¿Qué habría tenido que hacer sin identificador de
   correlación?

4. La métrica `duracion_segundos_suma` dividida por `duracion_segundos_cuenta` da la
   latencia media. Explique con un ejemplo numérico por qué la media puede ocultar un problema
   grave, y qué métrica resolvería eso.

5. `normalizar_ruta` agrupa `/api/productos/1` y `/api/productos/2` en una sola serie. Explique
   qué problema evita y proponga un escenario en que alguien pudiera provocarlo a propósito.

### Sobre recursos y costos

6. Presente su tabla de consumo real frente a `requests`, con el porcentaje aprovechado.
   Interprete el número: ¿qué significa, concretamente, reservar capacidad que no se usa?

7. Se ajustaron las `requests` pero no los `limits`. Explique la diferencia entre los dos y
   por qué el límite de memoria se trata distinto al de CPU.

8. El autoescalador compara el consumo con un porcentaje de las `requests`. Argumente por
   qué el paso 6 tenía que ir antes del paso 7, y qué pasaría en los dos casos extremos:
   `requests` muy infladas y `requests` muy bajas.

9. La ventana de bajada del autoescalado es de 300 s y la de subida de 30 s. Justifique la
   asimetría y nombre el problema que evita la ventana larga.

10. `/health` resultó ser la ruta más visitada del sistema, por encima del tráfico real.
    Cuantifíquelo con sus datos y proponga dos medidas, indicando qué se pierde con cada una.

### Sobre seguridad

11. La puerta no corre como usuario sin privilegios y los tres servicios de Python sí.
    Explique la causa técnica, qué medida compensatoria se aplicó y cuál sería la solución
    correcta en producción.

12. Comprobó que un Secret de Kubernetes no está cifrado. Enumere qué protege de verdad y
    qué no. De las tres alternativas que menciona `00-secreto.yaml`, **elija una para su caso
    empresarial y justifíquela**.

13. Sin el Secret, la operación administrativa devuelve 503 en lugar de permitir el borrado.
    Explique el principio de *fallar cerrado* y describa qué habría pasado con la
    implementación contraria.

### Sobre el conjunto del módulo

14. Tome el problema que encontró en el paso 12 del Laboratorio 03 —los pedidos en memoria—
    y describa **su solución**: qué cambió, qué introdujo en la arquitectura y qué costó.

15. Repase los cuatro laboratorios. Para cada uno, nombre **el problema que resolvió y el
    problema nuevo que trajo**. Argumente si el sistema final es mejor que el monolito del
    que se partió, y bajo qué criterios.

**Conclusión (tres párrafos).**
El primero: qué hace hoy el sistema que no hacía en la Semana 2, y a cambio de qué.
El segundo: qué decisiones de uso responsable de recursos tomó, con los números que las
respaldan.
El tercero: qué le falta a este sistema para considerarse listo para producción. Sea
concreto: tres cosas, no una lista genérica.

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `"/comun/observabilidad.py": not found` al construir | Construyó con el contexto antiguo, el del Laboratorio 03. | Use `docker build -t ... -f catalogo/Dockerfile .` con el punto final. Paso 1.1. |
| `failed to read dockerfile` | Windows guardó el archivo como `Dockerfile.txt`. | Ejecute `.\construir.ps1`, que lo corrige. A mano: `Rename-Item catalogo\Dockerfile.txt Dockerfile`. |
| `ModuleNotFoundError: No module named 'observabilidad'` | La imagen se construyó sin la biblioteca compartida. | Reconstruya con el contexto correcto. Compruebe: `docker run --rm servicio-catalogo:2.0 ls /app` debe mostrar los dos archivos. |
| `error: Metrics API not available` | Falta `metrics-server`. | Paso 0.3. Con minikube: `minikube addons enable metrics-server`. |
| `metrics-server` instalado pero sigue sin funcionar | Problema de certificados, típico en clústeres locales. | El `kubectl patch` con `--kubelet-insecure-tls` del paso 0.3. |
| `kubectl get hpa` muestra `<unknown>` en TARGETS | Lo mismo: sin `metrics-server` el HPA no tiene datos. | Paso 0.3. |
| El HPA no escala aunque haya carga | Las `requests` están tan altas que el porcentaje nunca llega al 70 %. | Es la lección del paso 7.1. Baje las `requests` con el dato del paso 6. |
| Un pod aparece como `OOMKilled` | El límite de memoria quedó por debajo de lo que el proceso necesita. | `kubectl set resources deployment/X --limits=memory=256Mi`. Anote el límite encontrado: es un dato real. |
| Los pods quedan en `Pending` | El nodo no tiene hueco para las `requests`. Ocho pods piden más que siete. | `kubectl describe pod <nombre>` y leer *Events*. Baje las `requests` o reduzca réplicas. |
| El pod `puerta` en `CrashLoopBackOff` | nginx resuelve los nombres al arrancar; si `catalogo` o `pedidos` no existen, no arranca. | Aplique en orden (00, 01, 02, 03, 04). Si ya pasó: `kubectl rollout restart deployment/puerta`. |
| La puerta devuelve 502 con los pods `Running` | Borró y recreó un Service: su IP cambió y nginx tiene la vieja. | `kubectl rollout restart deployment/puerta`. |
| `Service "puerta" is invalid: ... nodePort: 30080: provided port is already allocated` | Un Service de un laboratorio anterior ocupa el puerto. | `kubectl delete service catalogo --ignore-not-found` y reaplique. |
| `touch: cannot touch '/tmp/prueba': Read-only file system` | Es lo esperado: el paso 9.2 lo busca a propósito. | No es un error. |
| `kubectl exec ... -- id` dice `uid=0(root)` en la puerta | También esperado. Paso 9.3 explica por qué. | No es un error. |
| `curl: (6) Could not resolve host: puerta` | Ejecuta el `curl` fuera del clúster. | Use el pod `probador`, o entre por el NodePort. |
| `curl : No es posible conectar...` con `InvokeWebRequestCommand` | El alias `curl` de PowerShell. | Escriba `curl.exe`. |
| `EXTERNAL-IP` se queda en `<pending>` para siempre | Un clúster local no tiene quien cree balanceadores. | `LoadBalancer` solo funciona en la nube. En local, use `NodePort`. Con minikube, `minikube tunnel` lo simula. |
| `medir.sh` no imprime la sección de consumo | Falta `metrics-server`. | Paso 0.3. Las métricas de la aplicación sí salen. |
| `medir.sh`: `No hay ningún pod del catálogo listo` | Usa un pod del catálogo como puente para consultar métricas. | `kubectl get pods -l app=catalogo`. Si ninguno está `1/1`, diagnostique con `kubectl describe`. |

---

## Comandos de referencia

| Acción | Comando |
|---|---|
| Ver los ocho pods | `kubectl get pods -o wide` |
| Medir todo | `bash medir.sh` · `.\medir.ps1` |
| Medir generando carga | `bash medir.sh 60` |
| Consumo real | `kubectl top pods` |
| Consumo de los nodos | `kubectl top nodes` |
| Margen del sistema en el nodo | `kubectl describe node \| grep -A 8 Allocatable` |
| Registro en JSON | `kubectl logs -l app=catalogo --tail=20` |
| Rastrear una petición | `kubectl logs -l app=catalogo --tail=200 \| grep <id>` |
| Filtrar con `jq` | `kubectl logs -l app=pedidos \| jq 'select(.codigo >= 400)'` |
| Métricas de un servicio | desde `probador`: `curl http://catalogo:8000/metrics` |
| Estado del autoescalado | `kubectl get hpa` |
| Seguir el autoescalado | `kubectl get hpa -w` |
| Ajustar recursos | `kubectl set resources deployment/catalogo --requests=cpu=10m,memory=32Mi` |
| Ver los recursos declarados | `kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.containers[0].resources}'` |
| Leer un Secret en claro | `kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}' \| base64 -d` |
| Ver la seguridad de un pod | `kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.securityContext}'` |
| Entrar al clúster | `kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh` |
| Borrar todo | `kubectl delete -f k8s/` |
| Buscar restos olvidados | `kubectl get all --all-namespaces` · `docker ps -a` · `docker images` |

---

| ← | Semana 7 | → |
|---|---|---|
| [Bloque conceptual](01-observabilidad-y-recursos.md) | **Laboratorio 04** | [Actividad 6](../../actividades/actividad-6-tarea-3.md) |
