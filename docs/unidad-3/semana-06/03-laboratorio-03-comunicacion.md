# Laboratorio 03 — De cuatro servicios a una entrega en la nube

**Semanas 6 y 7 · Unidad 3 · RAE 3 y 4 · 8 h en clase + 24 h de trabajo independiente**

## Propósito

Hasta ahora ha habido **un** servicio replicado tres veces. Al terminar este laboratorio
habrá **cuatro servicios distintos** que se hablan entre sí, con una sola puerta de entrada,
desplegados de forma reproducible fuera de su portátil, con los recursos dimensionados a
partir de mediciones, endurecidos y con el costo estimado.

Y, por fin, el contador de visitas dará el mismo número en todas las réplicas. El defecto
que arrastramos desde la Semana 2 se arregla hoy.

> **Este laboratorio ES la Actividad 6.** No hay un «proyecto aparte» que empiece después.
> Los pasos 0 a 12 construyen e integran el sistema; los pasos 13 a 18 lo despliegan, lo
> dimensionan, lo aseguran y lo costean; los pasos 19 y 20 lo cierran. Cada paso produce una
> evidencia o un argumento del informe final.

### Cómo se reparte en las dos semanas

| Sesión | Pasos | Qué queda hecho |
|---|---|---|
| **Semana 6** | 0 – 12 | El sistema distribuido funcionando, integrado y documentado con su contrato |
| **Semana 7** | 13 – 20 | Recursos medidos, autoescalado, seguridad, costos, despliegue reproducible y análisis |

---

## Enunciado — el problema a resolver

### El escenario

*Carga Andina S.A.S. es una empresa ficticia. La situación que sigue no lo es: es el patrón
de fallo más repetido en las primeras migraciones a la nube.*

Carga Andina mueve unas 40.000 guías al mes entre nueve ciudades. Su sistema de despachos
es un único programa que lleva ocho años funcionando en un servidor propio: consulta el
estado de una guía, registra despachos nuevos y asigna el **número consecutivo de guía**,
todo dentro del mismo proceso. Funciona. Pero el día del cierre de mes tarda veinte segundos
en responder, y cualquier cambio, por pequeño que sea, obliga a detener el sistema entero.

La empresa decide llevarlo a la nube y replicarlo. El piloto resolvió la lentitud en una
tarde: tres copias del mismo programa detrás de un balanceador, y los veinte segundos
bajaron a dos. Dos semanas después, operaciones reportó el incidente que paró la migración:
**dos despachos distintos salieron con el mismo número de guía.**

No fue un error de programación. El código que asigna el consecutivo era el mismo de los
ocho años anteriores y es correcto. Lo que cambió es que ese número vivía en la memoria del
proceso, y ahora hay tres procesos. Cada copia llevaba su propia cuenta y ninguna sabía de
las otras. La empresa revirtió la migración y volvió al servidor único.

### Lo que el incidente revela

Carga Andina tropezó con la pregunta que define cualquier arquitectura distribuida:
**replicar un servicio multiplica su capacidad de atender, pero fragmenta todo lo que ese
servicio recuerde.** Y en cuanto el sistema deja de ser un programa replicado y pasa a ser
varios servicios que se llaman entre sí, el problema se multiplica con él:

- El módulo de despachos necesita preguntarle al de consulta si la guía existe. ¿Qué pasa
  el día que el de consulta no responde? ¿El despacho se queda colgado, falla, o espera
  para siempre?
- La aplicación del conductor reintenta la petición cuando pierde señal en carretera.
  ¿Eso crea un despacho o dos?
- Operaciones pide anular los despachos de una ruta. Si son ciento veinte repartidos en
  tres réplicas, ¿la respuesta «anulados: 40» significa que funcionó?
- Finanzas pregunta cuánto cuesta al mes la nueva infraestructura, y por qué esa cifra.

Ninguna de esas preguntas se responde leyendo el código. Se responden **provocando el fallo
y observando lo que el sistema hace**, que es exactamente lo que va a hacer en este
laboratorio.

### El encargo

Construya, despliegue y defienda un sistema compuesto por **cuatro servicios**: uno de
consulta intensiva y replicable, uno transaccional que depende del anterior, uno que es el
**único dueño** de un dato compartido, y un punto único de entrada. Debe quedar funcionando
en un clúster que no es su portátil, con los recursos dimensionados a partir de mediciones
propias, endurecido frente a un atacante que ya esté dentro, y con el costo mensual estimado
y defendible.

La entrega no se juzga por que el sistema responda. Se juzga por que usted pueda contestar,
**con la evidencia en pantalla y no con afirmaciones**, estas seis preguntas:

| # | La pregunta | Dónde se responde |
|---|---|---|
| 1 | **¿Dónde vive el estado y quién es su dueño?** Por qué el contador deja de fallar cuando pasa a ser un servicio propio con una sola réplica, y qué precio se paga por esa decisión. | Pasos 4 y 6 |
| 2 | **¿Qué pasa cuando una dependencia no está?** Si el sistema se cuelga esperando, se cae entero, o falla rápido y lo dice. Y quién decide cuánto es «demasiado tiempo». | Pasos 7 y 8 |
| 3 | **¿Qué pasa si una petición llega dos veces?** Si se crean dos pedidos o uno solo, y por qué el mecanismo que lo evita deja de funcionar en cuanto el servicio tiene dos réplicas. | Pasos 9 y 12 |
| 4 | **¿Cuánto consume de verdad?** Medido bajo carga, no en reposo, y comparado con lo que el manifiesto reserva. | Paso 13 |
| 5 | **¿Qué puede hacer un atacante que ya entró en un contenedor?** Si corre como `root`, si puede escribir en el disco, qué credenciales encuentra y en qué forma. | Pasos 15 y 16 |
| 6 | **¿Cuánto cuesta al mes y por qué esa cifra?** Con el desglose que permita a otro discutirla. | Paso 17 |

Las seis vuelven a aparecer en el **paso 20**, que es donde se argumentan. Si llega allí y
no puede responder alguna, el paso que falta está en la columna de la derecha.

> **El criterio de calificación, dicho sin rodeos.** Un sistema que responde `200` a todo y
> usted no sabe explicar por qué, vale menos en esta actividad que uno que devuelve `503`
> en el momento correcto y usted puede justificar. Lo que se evalúa no es que funcione,
> sino que usted sepa **por qué funciona así y no de otra manera**.

### Por qué va a construir un catálogo y no una transportadora

Porque el dominio no es lo que se evalúa. El sistema del laboratorio —productos, pedidos y
un contador de visitas— es la reducción mínima del escenario de Carga Andina a lo que
importa: un servicio de lectura, uno de escritura que depende del primero, un dato
compartido que no admite fragmentarse y una puerta. El consecutivo de guía y el contador de
visitas **fallan por la misma razón y se arreglan de la misma manera**.

Su propio caso empresarial, el de las Actividades 2 y 4, es otro. La sección
[«El puente con su caso empresarial»](#el-puente-con-su-caso-empresarial), más abajo, dice
cómo se concilian las dos cosas sin fingir que el laboratorio es su empresa.

---

## Cómo este laboratorio se convierte en la Actividad 6

El enunciado de la actividad pide siete apartados en el «Desarrollo». Esta tabla dice qué
paso produce cada uno. **No hay ningún apartado que no salga de aquí.**

| Apartado del informe | Pasos que lo producen | Evidencia concreta |
|---|---|---|
| 1. Descripción de la aplicación | 0 y 1 | Los cuatro servicios, sus funciones y sus imágenes |
| 2. Arquitectura de la solución | «Lo que va a construir» y el diagrama del paso 18 | Diagrama de servicios y mecanismos de comunicación |
| 3. Implementación e integración | 1 a 6, 11 | Construcción con Docker, pruebas de API, `contrato.yaml` |
| 4. Despliegue cloud | 18 | `kubectl get pods` en un clúster que no es el suyo |
| 5. Pruebas de funcionamiento | 3 a 10, 12 | Capturas de petición y respuesta de cada operación |
| 6. Uso responsable de recursos | 13 a 17 | Consumo medido frente a reservado, autoescalado, seguridad, `costos.md` |
| 7. Código fuente e instrucciones | Toda la carpeta `laboratorio-03` | Manifiestos, Dockerfiles y este documento |
| Conclusiones y análisis | 20 | Respuestas argumentadas, una por integrante |

> **Guarde todo lo que salga en pantalla, desde el paso 0.** Las capturas **son** la entrega.
> Un informe que afirma «el sistema es resiliente» o «se redujo el consumo un 40 %» sin la
> salida que lo demuestre no puntúa.

---

## El puente con su caso empresarial

Esta es la parte que más equipos resuelven mal, y cuesta puntos de rúbrica.

La aplicación de este laboratorio es un catálogo de productos con pedidos y un contador de
visitas. **Su caso empresarial, el de las Actividades 2 y 4, es otro**: una transportadora,
una clínica, una cooperativa. La Actividad 6 dice que el proyecto base lo proporciona el
docente —es este— pero también que se retoma el problema identificado en la Actividad 2.

Las dos cosas se concilian **nombrando la correspondencia**, no fingiendo que el laboratorio
es su empresa. En el informe, una tabla de cuatro filas basta:

| Servicio del laboratorio | Qué representa en su caso | Por qué el mapeo es válido |
|---|---|---|
| `catalogo` | [El servicio de consulta de su dominio: rastreo de guías, historia clínica, saldo] | Lectura intensiva, replicable, sin estado propio |
| `pedidos` | [La operación transaccional: crear un envío, agendar una cita, registrar un aporte] | Escribe, debe ser idempotente, depende de otro servicio |
| `contador` | [El estado compartido que no puede fragmentarse: consecutivos, cupos, inventario] | Un solo dueño del dato, consultado por los demás |
| `puerta` | [El punto único de entrada de su solución] | Encamina, no implementa lógica de negocio |

**Lo que se evalúa no es el dominio, sino las decisiones arquitectónicas**: dónde vive el
estado, cómo se comunican los servicios, qué pasa cuando uno falla, cuánto consumen. Esas
decisiones son las mismas en un catálogo que en una transportadora, y la tabla lo deja
explícito ante el evaluador.

> Si en la Actividad 4 eligió una arquitectura concreta —por ejemplo, contenedores
> gestionados en nube pública—, diga en el informe en qué se parece y en qué se diferencia
> de lo que despliega aquí. Reconocer una diferencia y justificarla puntúa más que ignorarla.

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
- [ ] Identificado el defecto que queda sin arreglar, y propuesto cómo arreglarlo.

Y en la segunda semana, lo que convierte el laboratorio en la Actividad 6:

- [ ] **Medido** el consumo real de cada servicio y ajustado las reservas con ese dato.
- [ ] Configurado **autoescalado** y visto subir y bajar las réplicas solas.
- [ ] Comprobado que un secreto fuera de la imagen **falla cerrado** cuando falta.
- [ ] Verificado que los contenedores corren **sin privilegios** y sin poder escribir.
- [ ] **Estimado el costo** del sistema y propuesto tres reducciones con su contrapartida.
- [ ] Desplegado el sistema **fuera de su portátil** con los mismos manifiestos.
- [ ] Dibujado el **diagrama de arquitectura** que va en el informe.

---

## Archivos

Están en [`laboratorio-03/`](laboratorio-03/). Antes de empezar una sesión conviene tener a
mano la [hoja de arranque](laboratorio-03/ARRANQUE.md): dice en qué orden encender todo y
qué hacer con las cuatro trampas conocidas.

```
laboratorio-03/
├── ARRANQUE.md           hoja de arranque: encendido y trampas conocidas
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
│   ├── 00-ajustes.yaml      ConfigMap: tiempos de espera y reintentos
│   ├── 00-secreto.yaml      Secret: el token de la operación administrativa
│   ├── 01-contador.yaml     Deployment (1 réplica) + Service interno
│   ├── 02-catalogo.yaml     Deployment (3 réplicas) + Service interno
│   ├── 03-pedidos.yaml      Deployment (2 réplicas) + Service interno
│   ├── 04-puerta.yaml       Deployment + Service NodePort 30080
│   └── 05-autoescalado.yaml HPA del catálogo (se aplica en el paso 14)
├── contrato.yaml         la API pública en OpenAPI 3.0
├── costos.md             plantilla del análisis de costos (entregable)
├── construir.sh   construir.ps1
├── desplegar.sh   desplegar.ps1
└── medir.sh       medir.ps1    consumo real frente a lo reservado
```

Tres archivos son **para la segunda semana** y no se usan antes: `05-autoescalado.yaml`
(paso 14), `medir.ps1` (paso 13) y `costos.md` (paso 17). El `00-secreto.yaml` sí se aplica
desde el primer despliegue, porque de él sale el token que usará en el paso 9.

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

```text
PS C:\Users\estudiante> echo $env:USERNAME
estudiante
```

### Si no sabe dónde quedó, pregúnteselo al sistema

```bash
Get-ChildItem -Path $HOME -Recurse -Filter contrato.yaml | Select-Object FullName
```

```text
PS C:\Users\estudiante> Get-ChildItem -Path $HOME -Recurse -Filter contrato.yaml | Select-Object FullName

FullName
--------
C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03\contrato.yaml
```

El resultado es la ruta completa del archivo. **Quite `\contrato.yaml` del final** y lo que
queda es su carpeta de trabajo.

> En macOS o Linux: `find ~ -name contrato.yaml`.

### Sitúese ahí y compruebe

Pegue **su** ruta, la que acaba de obtener:

```bash
cd C:\Users\<su-usuario>\docs\unidad-3\semana-06\laboratorio-03
```

No siga sin ver esta lista:

```bash
dir
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> dir

    Directorio: C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03

Mode    LastWriteTime      Length Name
----    -------------      ------ ----
d----   12/12/2026  18:40         catalogo
d----   12/12/2026  18:40         contador
d----   12/12/2026  18:40         k8s
d----   12/12/2026  18:40         pedidos
d----   12/12/2026  18:40         puerta
-a---   12/12/2026  18:40    4821 construir.ps1
-a---   12/12/2026  18:40    2104 construir.sh
-a---   12/12/2026  18:40    9330 contrato.yaml
-a---   12/12/2026  18:40    5612 desplegar.ps1
-a---   12/12/2026  18:40    3077 desplegar.sh
-a---   12/12/2026  18:40   28044 README.md
```

**Si no ve esas cinco carpetas y esos archivos, está en el sitio equivocado.** No siga: nada
de lo que viene después funcionará.

> **Atajo útil:** el prompt de PowerShell le dice siempre dónde está. Si no termina en
> `laboratorio-03`, no está en la carpeta de trabajo.

> **Atajo.** Los cuatro scripts se sitúan solos donde deben, así que puede invocarlos desde
> cualquier sitio. **El resto de los comandos del laboratorio, no.**

### Dónde NO hay archivos que buscar

| Cosa | Dónde está en realidad |
|---|---|
| Las **imágenes** (`servicio-contador:1.0`, etc.) | En el almacén interno de Docker. Se consultan con `docker images`, no con `dir`. |
| Los **pods** | En el clúster, no en su disco. `kubectl get pods`. |
| El **ConfigMap** `ajustes` | En el clúster, una vez aplicado. `kubectl get configmap ajustes -o yaml`. |
| Los **registros** de los servicios | En el clúster, en memoria. `kubectl logs`. No son archivos. |

### El entorno de este laboratorio

> **Este laboratorio está escrito para Windows con Docker Desktop.** Todos los comandos del
> cuerpo del documento se escriben tal cual en **PowerShell**. No hay que elegir entre
> variantes ni adivinar cuál aplica: si usted está en Windows con Docker Desktop, copie y
> pegue.
>
> Si usa minikube o kind, el laboratorio funciona igual, pero la forma de entrar al sistema
> cambia: está en el [Apéndice A](#apéndice-a--otros-clústeres-minikube-y-kind).

**Si trabaja en macOS o Linux**, el laboratorio es el mismo y Docker Desktop para Mac
también publica el NodePort en `localhost`. Solo cambian cuatro cosas de escritura, y esta
tabla le sirve para todo el documento. No se repite en cada paso.

| En este documento (Windows) | En macOS o Linux escriba | Por qué |
|---|---|---|
| `curl.exe` | `curl` | En PowerShell `curl` es un alias de `Invoke-WebRequest`; en macOS `curl` ya es el programa correcto. |
| `-o NUL` | `-o /dev/null` | Es el "agujero negro" de cada sistema: descarta la salida. |
| `-d '{\"producto_id\":2}'` | `-d '{"producto_id":2}'` | PowerShell se come las comillas dobles y hay que escaparlas; el shell de macOS no. |
| `1..3 \| ForEach-Object { ... }` | `for i in 1 2 3; do ...; done` | Bucles equivalentes, una sintaxis por shell. |
| `.\construir.ps1` · `.\desplegar.ps1` | `bash construir.sh` · `bash desplegar.sh` | Cada script tiene su gemelo, uno por sistema. Hacen exactamente lo mismo. |
| `dir` | `ls` | Listar archivos. |
| `k8s\00-ajustes.yaml` | `k8s/00-ajustes.yaml` | Separador de rutas. |

> Si un script de PowerShell no arranca y dice que *la ejecución de scripts está
> deshabilitada*, ejecútelo así:
> ```bash
> powershell -ExecutionPolicy Bypass -File .\construir.ps1
> ```

---

## Paso 0 — Comprobar lo que ya tiene

Cuatro comprobaciones, un minuto. **Si alguna no da la respuesta que aquí se indica, pare y
arréglela antes de seguir**: todo lo demás depende de ellas, y seguir adelante con una de
estas rota produce errores confusos tres pasos más abajo.

### 0.1 ¿Docker está corriendo?

```bash
docker ps
```

Tiene que salir una tabla con encabezados, aunque no tenga ninguna fila debajo. Eso es
correcto: significa que Docker responde y que no hay contenedores sueltos.

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> docker ps
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03>
```

**Si dice `cannot connect to the Docker daemon`**, Docker Desktop no está arrancado. Ábralo
y espere a que el icono de la ballena deje de moverse en la barra de tareas. Puede tardar un
minuto largo la primera vez del día.

### 0.2 ¿Kubernetes está activo?

```bash
kubectl get nodes
```

Tiene que aparecer **un nodo llamado `docker-desktop` en estado `Ready`**:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get nodes
NAME             STATUS   ROLES           AGE   VERSION
docker-desktop   Ready    control-plane   14d   v1.30.2
```

**Si dice `Unable to connect to the server`** o la lista sale vacía, Kubernetes no está
encendido dentro de Docker Desktop. Enciéndalo así:

> Docker Desktop → **Settings** → **Kubernetes** → marque **Enable Kubernetes** →
> **Apply & Restart**. Espere a que el indicador de Kubernetes, abajo a la izquierda de la
> ventana de Docker Desktop, se ponga en **verde**. La primera vez tarda varios minutos
> porque descarga las imágenes del plano de control.

### 0.3 ¿Es el clúster que usted cree?

```bash
kubectl config current-context
```

Tiene que responder exactamente esto:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl config current-context
docker-desktop
```

**Si responde otra cosa** —`minikube`, `kind-algo`, el nombre de un clúster de la nube—,
`kubectl` está apuntando a un clúster distinto del de Docker Desktop y los comandos de este
laboratorio irán a parar al sitio equivocado. Corríjalo:

```bash
kubectl config use-context docker-desktop
```

```text
Switched to context "docker-desktop".
```

### 0.4 Limpie lo del laboratorio anterior

El Service del Laboratorio 02 ocupaba el puerto 30080, que hoy necesita la puerta. Si no lo
quita, el despliegue de hoy falla con
`provided port is already allocated`:

```bash
kubectl delete service catalogo --ignore-not-found
```

Responde una de estas dos cosas, y **las dos son correctas**:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl delete service catalogo --ignore-not-found
service "catalogo" deleted from default namespace
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl delete service catalogo --ignore-not-found
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03>
```

La segunda, sin ninguna línea de salida, significa que ese Service no existía. También está
bien: `--ignore-not-found` existe justo para que no sea un error.

> No borre el **Deployment** del Laboratorio 02; el `desplegar.ps1` de hoy lo reemplaza con
> la versión 2.0 del catálogo. Solo hay que quitar el Service, por el puerto.

---

## Paso 1 — Construir las cuatro imágenes

Cada servicio es una imagen independiente. Eso **es** el modelo de microservicios: cuatro
artefactos que se versionan, despliegan y escalan por separado.

### 1.0 Permitir que los guiones se ejecuten (una vez por ventana)

Windows viene configurado para **no** ejecutar guiones de PowerShell. Si lo intenta sin
más, verá esto:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> .\construir.ps1
.\construir.ps1 : No se puede cargar el archivo
C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03\construir.ps1 porque la ejecución
de scripts está deshabilitada en este sistema. Para obtener más información, consulta el
tema about_Execution_Policies en https://go.microsoft.com/fwlink/?LinkID=135170.
    + CategoryInfo          : SecurityError: (:) [], PSSecurityException
    + FullyQualifiedErrorId : UnauthorizedAccess
```

**No es un fallo del laboratorio ni un permiso que le falte a usted.** Es la *directiva de
ejecución*, una protección pensada para que un archivo `.ps1` llegado por correo no se
ejecute con un doble clic. Escriba esto **una vez en cada ventana** donde vaya a correr un
guion:

```bash
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

No devuelve nada, y a partir de ahí `.\construir.ps1` y los demás funcionan con normalidad.

> **Por qué `-Scope Process` y no otra cosa.** Vale solo para **esa ventana**: al cerrarla,
> Windows vuelve a su configuración de siempre. No pide permisos de administrador y no deja
> nada cambiado en el equipo. La alternativa que circula por internet,
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, es **permanente**: baja la
> protección de su usuario para siempre a cambio de ahorrarse una línea cada vez.
>
> **Es exactamente el tipo de decisión que el apartado de uso responsable de la Actividad 6
> tiene que saber justificar**: no «desactivé la seguridad porque estorbaba», sino «abrí la
> excepción más estrecha que resolvía el problema, y se cierra sola». Lo mismo que hicimos
> con `--kubelet-insecure-tls` en el paso 13.1 y con las tres capacidades del paso 16.5.

Si prefiere no cambiar nada ni siquiera en la ventana, cada guion se puede lanzar de uno en
uno así:

```bash
powershell -ExecutionPolicy Bypass -File .\construir.ps1
```

### 1.1 La forma corta

Desde su carpeta de trabajo:

```bash
.\construir.ps1
```

El script hace tres cosas: corrige las extensiones `.txt` que Windows añade al guardar,
comprueba que no falte ningún archivo y construye las cuatro imágenes con sus etiquetas
correctas. Tarda entre dos y cinco minutos la primera vez.

Así termina cuando todo va bien:

```text
PS C:\Users\estudiante> cd C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> .\construir.ps1
Carpeta de trabajo: C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03

  corregido: contador\Dockerfile.txt -> Dockerfile
==> construyendo servicio-contador:1.0
[+] Building 12.4s (9/9) FINISHED
 => => naming to docker.io/library/servicio-contador:1.0

==> construyendo servicio-catalogo:2.0
[+] Building 9.8s (9/9) FINISHED
 => => naming to docker.io/library/servicio-catalogo:2.0

==> construyendo servicio-pedidos:2.0
[+] Building 9.1s (9/9) FINISHED
 => => naming to docker.io/library/servicio-pedidos:2.0

==> construyendo puerta:1.0
[+] Building 4.3s (8/8) FINISHED
 => => naming to docker.io/library/puerta:1.0

================================================================
Imágenes construidas:
  servicio-pedidos:2.0  177MB
  servicio-catalogo:2.0  177MB
  servicio-contador:1.0  177MB
  puerta:1.0  73.6MB

Siguiente paso:  .\desplegar.ps1
```

**Las dos cosas que tiene que comprobar en esa salida**, y no son el "Building":

1. Que aparecen **las cuatro imágenes** en la lista final, con las etiquetas exactas. El
   catálogo y pedidos son **`2.0`**, no `1.0`. Si ahí sale `1.0` en alguno de los dos, está
   construyendo la versión vieja.
2. Que la línea `corregido:` aparece o no, indistintamente. Si aparece, Windows le había
   puesto `.txt` a un `Dockerfile` y el script acaba de arreglarlo. Si no aparece, no hacía
   falta.

> **Si se detiene diciendo que la ejecución de scripts está deshabilitada**, lánzelo así:
> ```bash
> powershell -ExecutionPolicy Bypass -File .\construir.ps1
> ```

### 1.2 La forma larga, para entender qué hace el script

Si quiere ver los cuatro comandos uno por uno, son estos. Fíjese en que **el último
argumento es una carpeta**, no un archivo: Docker busca dentro un archivo llamado
`Dockerfile`.

```bash
docker build -t servicio-contador:1.0 contador
```

```text
[+] Building 11.2s (9/9) FINISHED
 => => naming to docker.io/library/servicio-contador:1.0
```

```bash
docker build -t servicio-catalogo:2.0 catalogo
```

```text
[+] Building 11.2s (9/9) FINISHED
 => => naming to docker.io/library/servicio-catalogo:2.0
```

```bash
docker build -t servicio-pedidos:2.0 pedidos
```

```text
[+] Building 11.2s (9/9) FINISHED
 => => naming to docker.io/library/servicio-pedidos:2.0
```

```bash
docker build -t puerta:1.0 puerta
```

```text
[+] Building 11.2s (9/9) FINISHED
 => => naming to docker.io/library/puerta:1.0
```

> **¿Por qué el catálogo y pedidos son `2.0` y no `1.0`?** Porque su código cambió. El
> catálogo ya no guarda el contador; pedidos exige un token para borrar, como verá en el
> paso 15. Una imagen es inmutable: una versión distinta del código es una etiqueta distinta.
>
> **Y no es una convención estética.** Los manifiestos dicen `imagePullPolicy: IfNotPresent`,
> que significa «si ya tengo esa etiqueta, no la vuelvas a traer». Esa política mira **la
> etiqueta, no el contenido**. Reutilizar `1.0` para código distinto hace que un clúster que
> ya tenga la vieja siga corriéndola **en silencio**, mientras el manifiesto y el código
> fuente dicen otra cosa. En el caso de pedidos, eso significa un servicio que acepta
> borrados sin credencial aunque usted acaba de programar lo contrario: el fallo no se
> anuncia, se comporta igual que antes.

### 1.3 Comprobar

```bash
docker images
```

Deben aparecer las cuatro:

```
REPOSITORY            TAG    SIZE
puerta                1.0    73.6MB
servicio-pedidos      2.0    177MB
servicio-catalogo     2.0    177MB
servicio-contador     1.0    177MB
```

> **Las columnas no le van a coincidir, y da igual.** Las versiones recientes de Docker
> Desktop cambiaron la tabla de `docker images`: ahora encabezan `IMAGE`, `ID`, `DISK USAGE`,
> `CONTENT SIZE` y `EXTRA`, y parten cada imagen en dos líneas. Aquí se recortó a lo único
> que importa. Lo que debe comprobar son los **cuatro nombres con sus cuatro etiquetas**,
> no el formato de la tabla.

> La puerta pesa la mitad porque no lleva Python: es nginx sobre Alpine, una distribución
> de Linux mínima. El tamaño de una imagen es una decisión de arquitectura, no un detalle.

---

## Paso 2 — Desplegar el sistema

### 2.1 La forma corta

```bash
.\desplegar.ps1
```

El script detecta qué clúster tiene, le mete las imágenes si hace falta, borra el Service
viejo si estaba, aplica los cinco manifiestos **en orden** y espera a que los cuatro
servicios estén listos. Al final imprime la dirección por la que se entra.

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> .\desplegar.ps1
Carpeta de trabajo: C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03

Las cuatro imágenes están construidas.
Contexto de Kubernetes: docker-desktop

==> Docker Desktop comparte el almacén de imágenes: no hay que cargar nada.

==> borrando el Service NodePort del Laboratorio 02 (ocupaba el 30080)
service "catalogo" deleted from default namespace

==> aplicando manifiestos
configmap/ajustes created
deployment.apps/contador created
service/contador created
deployment.apps/catalogo created
service/catalogo created
deployment.apps/pedidos created
service/pedidos created
configmap/nginx-conf created
deployment.apps/puerta created
service/puerta created

==> esperando a que los cuatro servicios estén listos
    contador ... listo
    catalogo ... listo
    pedidos ... listo
    puerta ... listo

================================================================
NAME                        READY   STATUS    RESTARTS   AGE   IP
catalogo-78777555c6-62945    1/1     Running   0          45s   10.244.0.6
catalogo-78777555c6-dmn5w    1/1     Running   0          45s   10.244.0.7
catalogo-78777555c6-qmnlh    1/1     Running   0          45s   10.244.0.8
contador-66674b5668-n4zgg    1/1     Running   0          48s   10.244.0.5
pedidos-8578c56949-8qsrc     1/1     Running   0          42s   10.244.0.9
pedidos-8578c56949-l8sqs     1/1     Running   0          42s   10.244.0.10
puerta-59bcd96844-7dj4x      1/1     Running   0          38s   10.244.0.11

NAME       TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
catalogo   ClusterIP   10.96.142.31    <none>        8000/TCP         45s
contador   ClusterIP   10.96.201.88    <none>        8000/TCP         48s
pedidos    ClusterIP   10.96.77.104    <none>        8000/TCP         42s
puerta     NodePort    10.96.33.219    <none>        8080:30080/TCP   38s

================================================================
CÓMO ENTRAR AL SISTEMA

  curl.exe http://localhost:30080/health
  curl.exe http://localhost:30080/api/productos

  (escriba curl.exe, no curl: en PowerShell 'curl' es otro comando)

  Método universal, funciona en cualquier clúster:
      kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh
      # y dentro:
      curl http://puerta:8080/api/productos

Para borrar todo:  kubectl delete -f k8s\
```

> Las últimas líneas que imprime el script hablan de un "método universal" con un pod
> llamado `probador`. **Ignórelas por ahora**: con Docker Desktop no hace falta. Están ahí
> porque el mismo script sirve para otros clústeres, y se explican en el
> [Apéndice B](#apéndice-b--entrar-al-clúster-con-una-terminal-propia).

**Lo que tiene que ver ahí**, en este orden:

1. `Contexto de Kubernetes: docker-desktop`. Si dice otra cosa, pare: está desplegando en el
   clúster equivocado.
2. Los **cuatro servicios en `listo`**. Si alguno dice `NO llegó a estar listo`, el script se
   lo dice y le da el comando para diagnosticarlo.
3. **Siete pods en `1/1 Running`**: tres de catálogo, dos de pedidos, uno de contador y uno
   de puerta.
4. En la tabla de servicios, **`puerta` como `NodePort` con `8080:30080/TCP`**. Es la única
   línea que dice `NodePort`: es la única puerta de entrada.

> **El orden de los manifiestos no es decorativo.** La puerta es nginx, y nginx resuelve los
> nombres de los servicios **al arrancar**: si `catalogo` o `pedidos` todavía no existen
> cuando la puerta arranca, se cae en bucle con `CrashLoopBackOff`. Por eso el script los
> aplica numerados del 00 al 04 y espera entre uno y otro.

### 2.2 La forma larga

**Primero, meter las imágenes en el clúster.** Con Docker Desktop **no hay que hacer
nada**: el clúster y su Docker local comparten el mismo almacén de imágenes, así que las
cuatro que acaba de construir ya están disponibles.

> Esto no es así en todos los clústeres y conviene saberlo, porque es la causa del error
> `ErrImagePull`: en minikube o kind, el clúster **no ve** las imágenes de su Docker local y
> hay que cargárselas a mano. El procedimiento está en el
> [Apéndice A](#apéndice-a--otros-clústeres-minikube-y-kind).

**Después, aplicar los manifiestos.** En este orden, y el orden importa: la configuración
primero, porque los demás la leen; la puerta al final, porque nginx resuelve los nombres de
los servicios al arrancar y necesita que ya existan.

```bash
kubectl apply -f k8s/00-ajustes.yaml
```

```text
configmap/ajustes created
```

```bash
kubectl apply -f k8s/01-contador.yaml
```

```text
deployment.apps/contador created
service/contador created
```

```bash
kubectl apply -f k8s/02-catalogo.yaml
```

```text
deployment.apps/catalogo created
service/catalogo created
```

```bash
kubectl apply -f k8s/03-pedidos.yaml
```

```text
deployment.apps/pedidos created
service/pedidos created
```

```bash
kubectl apply -f k8s/04-puerta.yaml
```

```text
deployment.apps/puerta configured
service/puerta unchanged
```

En Windows cambie `/` por `\` en las rutas: `k8s\00-ajustes.yaml`.

### 2.3 Comprobar

```bash
kubectl get pods
```

Espere hasta ver **siete pods en `1/1 Running`**. Tarda entre veinte segundos y dos minutos.

```
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-78777555c6-62945    1/1     Running   0          45s
catalogo-78777555c6-dmn5w    1/1     Running   0          45s
catalogo-78777555c6-qmnlh    1/1     Running   0          45s
contador-66674b5668-n4zgg    1/1     Running   0          48s
pedidos-8578c56949-8qsrc     1/1     Running   0          42s
pedidos-8578c56949-l8sqs     1/1     Running   0          42s
puerta-59bcd96844-7dj4x      1/1     Running   0          38s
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

Con Docker Desktop, el NodePort de la puerta se ve directamente en `localhost`. No hace
falta ningún túnel, ningún pod auxiliar y ningún comando extra: la dirección del sistema es
**`http://localhost:30080`** y lo será durante todo el resto del laboratorio.

### 3.1 La primera llamada

```bash
curl.exe http://localhost:30080/health
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/health
{"estado":"ok","servicio":"puerta"}
```

Esa línea es el sistema entero diciendo que está en pie. A partir de aquí, **todos los
`curl` de este laboratorio se escriben desde PowerShell contra `http://localhost:30080`**.

> **Deje esta terminal abierta y abra una segunda.** Use una solo para los `curl` y la otra
> para los `kubectl`. Va a necesitar las dos a la vez a partir del paso 4, y cambiar de
> comando en la misma ventana se vuelve incómodo enseguida.

### 3.2 Si no responde

Tres causas, en orden de probabilidad. Compruébelas en este orden:

**Primera: los pods no están listos.**

```bash
kubectl get pods
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get pods
NAME                        READY   STATUS              RESTARTS   AGE
catalogo-78777555c6-62945    1/1     Running             0          40s
catalogo-78777555c6-dmn5w    1/1     Running             0          40s
catalogo-78777555c6-qmnlh    1/1     Running             0          40s
contador-66674b5668-n4zgg    1/1     Running             0          43s
pedidos-8578c56949-8qsrc     1/1     Running             0          37s
pedidos-8578c56949-l8sqs     1/1     Running             0          37s
puerta-59bcd96844-7dj4x      0/1     ContainerCreating   0          12s
```

En ese ejemplo, **la puerta todavía no está lista** (`0/1`) y por eso el `curl` falla.

Si alguno no está en `1/1 Running`, el sistema todavía no está arriba. Espere y vuelva a
mirar. Si pasados dos minutos sigue igual, vaya a [Problemas
frecuentes](#problemas-frecuentes).

**Segunda: el Service de la puerta no existe o no es NodePort.**

```bash
kubectl get service puerta
```

Tiene que mostrar exactamente esto:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get service puerta
NAME     TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
puerta   NodePort   10.96.33.219    <none>        8080:30080/TCP   38s
```

Lo que importa es la columna `PORT(S)`: `8080:30080/TCP`. El `30080` de la derecha es el
puerto que usted llama desde Windows. Si dice `Error from server (NotFound)`, el paso 2 no
llegó a aplicarse: vuelva a ejecutar `.\desplegar.ps1`.

**Tercera: escribió `curl` en vez de `curl.exe`.**

El error se reconoce porque menciona `Invoke-WebRequest` o `InvokeWebRequestCommand`. En
PowerShell, `curl` es otra cosa. Escriba siempre `curl.exe`.

### 3.3 Si las tres pasan y aun así no responde

Pasa en algunas instalaciones de Docker Desktop: **el clúster funciona, pero Windows no
publica el puerto 30080**. Antes de dar nada por roto, haga las dos comprobaciones que lo
demuestran.

**Primera: ¿hay algo escuchando en Windows?**

```bash
netstat -ano | findstr :30080
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> netstat -ano | findstr :30080
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03>
```

**Si no devuelve nada, nadie escucha en ese puerto.** No es que su petición llegue y la
rechacen: es que no hay a dónde llegar. Por eso `curl.exe` devuelve `000` en lugar de un
código HTTP —`000` significa «no hubo respuesta», no «respuesta con error»—.

**Segunda: ¿funciona el sistema por dentro?**

```bash
kubectl run probador --rm -i --image=curlimages/curl --restart=Never -- curl -s http://puerta:8080/health
```

```text
{"estado":"ok","servicio":"puerta"}
pod "probador" deleted from default namespace
```

Si **esto responde**, su sistema está completo y correcto: los cuatro servicios se hablan,
la puerta encamina y el `Service` reparte. Lo único que falta es el puente entre Windows y
el clúster, que no es parte de lo que usted construyó.

**La solución: un túnel explícito.** Abra una **segunda ventana de PowerShell** y deje
corriendo:

```bash
kubectl port-forward service/puerta 30080:8080
```

```text
Forwarding from 127.0.0.1:30080 -> 8080
Forwarding from [::1]:30080 -> 8080
```

**Esa ventana se queda ocupada: no la cierre.** Mientras siga abierta, todos los comandos
del laboratorio funcionan tal como están escritos, sin cambiar ni una dirección. Vuelva a la
primera ventana y continúe.

> **Si a mitad del laboratorio todo empieza a devolver `000`, mire esa segunda ventana.**
> El túnel no va al Service en abstracto: se engancha a **un pod concreto** de la puerta. Si
> ese pod se reemplaza, el túnel se corta, normalmente con un `lost connection to pod` o un
> `an error occurred forwarding`. Pasa siempre que ejecute `.\reiniciar.ps1`, y puede pasar
> si aplica `kubectl set resources` o `kubectl rollout restart` sobre `puerta`.
>
> No es un fallo del sistema ni de su trabajo: **el sistema sigue funcionando**, lo que se
> rompió fue el puente entre Windows y el clúster. Cierre esa ventana con `Ctrl+C`, vuelva a
> lanzar `kubectl port-forward service/puerta 30080:8080` y siga donde estaba. Para
> comprobar que el problema es el túnel y no el sistema, use la llamada desde dentro del
> clúster de unas líneas más arriba: si `kubectl run probador` responde, lo único caído es
> el túnel.

> **Por qué aquí sí vale `port-forward` y en el Laboratorio 02 no.** Allí se descartó porque
> hablaba siempre con la misma réplica y escondía el reparto de carga, que era justo lo que
> había que observar. Aquí el túnel va al `Service` de la **puerta**, que tiene **una sola
> réplica**: no hay reparto que esconder. Y el reparto que sí importa —el de las tres
> réplicas del catálogo— ocurre **dentro** del clúster, donde el `Service` sigue balanceando
> igual. Compruébelo usted mismo en el paso 4: los números seguirán subiendo 1, 2, 3 y la
> instancia seguirá cambiando.
>
> La misma herramienta es inaceptable en un caso y correcta en otro, y la diferencia no está
> en la herramienta sino en qué se quiere observar. Es exactamente el tipo de distinción que
> el informe de la Actividad 6 debe saber hacer.

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/health
curl: (7) Failed to connect to localhost port 30080 after 2 ms: Could not connect to server
```

Ese mensaje concreto —`Failed to connect`— significa que **no hay nada escuchando en el
puerto**, no que la petición fuera mal escrita. Es la primera o la segunda causa, nunca la
tercera.

### 3.4 Las cuatro rutas

Son las cuatro que la puerta deja pasar. Pruébelas una por una y compare con lo que aquí se
indica: si alguna no responde lo esperado, ese servicio tiene un problema y conviene
descubrirlo ahora y no en el paso 9.

**El catálogo completo.**

```bash
curl.exe http://localhost:30080/api/productos
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/api/productos
{
  "instancia": "catalogo-78777555c6-dmn5w",
  "productos": [
    {
      "id": 1,
      "nombre": "Teclado mecánico",
      "precio": 249000
    },
    {
      "id": 2,
      "nombre": "Monitor 27 pulgadas",
      "precio": 1150000
    },
    {
      "id": 3,
      "nombre": "Audífonos con cancelación de ruido",
      "precio": 680000
    }
  ]
}
```

**Un producto concreto.**

```bash
curl.exe http://localhost:30080/api/productos/2
```

```json
{
  "instancia": "catalogo-78777555c6-62945",
  "producto": {
    "id": 2,
    "nombre": "Monitor 27 pulgadas",
    "precio": 1150000
  }
}
```

> **Fíjese en el campo `instancia` de las dos respuestas anteriores: es distinto.** Son dos
> réplicas diferentes del catálogo. El reparto de carga está funcionando y usted lo acaba de
> ver sin hacer nada especial. Si le sale la misma en las dos, no es un fallo: repita el
> comando tres o cuatro veces y cambiará.

**El contador de visitas.**

```bash
curl.exe http://localhost:30080/api/visitas
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/api/visitas
{
  "instancia": "catalogo-78777555c6-qmnlh",
  "visitas": 0,
  "contador": "contador-66674b5668-n4zgg"
}
```

En un sistema recién desplegado el número es `0`. En el paso 4 lo veremos subir.

**Los pedidos.**

```bash
curl.exe http://localhost:30080/api/pedidos
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/api/pedidos
{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 0,
  "pedidos": []
}
```

La lista vacía es la respuesta correcta: todavía no ha creado ninguno. **Una lista vacía no
es un error** y por eso devuelve 200, no 404. Es una distinción del contrato REST que la
Semana 6 trató en teoría y que acaba de ver funcionando.

### 3.5 Lo que la puerta NO deja pasar

Pruebe a llegar al contador directamente:

```bash
curl.exe http://localhost:30080/api/contador/visitas
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/api/contador/visitas
{"error":"ruta no encaminada por la puerta","rutas":["/api/productos","/api/visitas","/api/pedidos","/health"]}
```

**404, y es intencional.** El contador no está en el contrato público. Solo el catálogo
habla con él, porque el catálogo es quien tiene la regla de negocio. Si el contador se
pudiera tocar desde fuera, cualquiera podría alterar el número saltándose esa regla.

Pruebe también a saltarse la puerta y llamar al contador por su puerto:

```bash
curl.exe http://localhost:8000/api/contador/visitas
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:8000/api/contador/visitas
curl: (7) Failed to connect to localhost port 8000 after 2 ms: Could not connect to server
```

**Tampoco.** Y esta vez no es que la puerta lo rechace: es que el contador **no existe
desde fuera del clúster**. Su Service es de tipo `ClusterIP` y eso significa, literalmente,
que no hay ninguna dirección por la que usted pueda alcanzarlo desde Windows.

> **Esa es la frontera que defiende la puerta, y conviene entenderla bien:** el contador sí
> responde, pero solo a quien esté dentro del clúster. Si quiere comprobarlo con sus propios
> ojos, el [Apéndice B](#apéndice-b--entrar-al-clúster-con-una-terminal-propia) explica cómo
> abrir una terminal dentro del clúster y llamarlo desde ahí. No hace falta para completar
> el laboratorio.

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

Desde PowerShell, lo mismo que entonces:

```bash
1..3 | ForEach-Object { curl.exe -s -X POST http://localhost:30080/api/visitas; "" }
```

Salida real:

```json
{
  "instancia": "catalogo-78777555c6-62945",
  "visitas": 1,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-qmnlh",
  "visitas": 2,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-dmn5w",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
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
1..6 | ForEach-Object { curl.exe -s http://localhost:30080/api/visitas; "" }
```

```text
{
  "instancia": "catalogo-78777555c6-62945",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-qmnlh",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-dmn5w",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-62945",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-qmnlh",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
{
  "instancia": "catalogo-78777555c6-dmn5w",
  "visitas": 3,
  "contador": "contador-66674b5668-n4zgg"
}
```

**Las seis respuestas dicen `3`**, aunque las dé una réplica distinta cada vez. Compare con
el Laboratorio 02, donde seis consultas daban números que saltaban entre 1 y 14.

> **Qué cambió, exactamente.** No cambió Kubernetes, ni el reparto, ni el número de
> réplicas. Cambió **dónde vive el estado**. Era un problema de diseño de la aplicación, y
> solo se podía arreglar en la aplicación. Esa es la conclusión de la Semana 3 que hoy queda
> demostrada con datos propios.

### 4.4 La otra cara: el número vuelve a cero

Antes de seguir, provoque usted mismo algo que parece una avería y no lo es. Reinicie el
contador y vuelva a mirar:

```bash
kubectl rollout restart deployment/contador
kubectl rollout status deployment/contador --timeout=120s
curl.exe -s http://localhost:30080/api/visitas
```

```text
{
  "instancia": "catalogo-78777555c6-qmnlh",
  "visitas": 0,
  "contador": "contador-66674b5668-k4jwz"
}
```

**La cuenta se perdió.** No se estropeó nada: el contador guarda su número en **memoria**, y
la memoria de un contenedor muere con el contenedor. Mire el comentario en
`contador/app.py`, línea 58: *«El estado mutable de todo el sistema vive aquí, y solo
aquí»*. Aquí, es decir, en una variable de Python dentro de un proceso dentro de un pod.

Esto va a pasarle **sin que usted lo pida**: Kubernetes reinicia pods cuando fallan las
sondas, cuando el nodo se queda sin memoria, cuando usted aplica un manifiesto nuevo o
cuando reinicia el equipo. Si en mitad del laboratorio ve que el número ha vuelto a empezar,
ya sabe por qué.

> **Lo que esto significa para su proyecto.** Haber sacado el estado de las réplicas del
> catálogo resolvió el problema de la fragmentación —tres copias que no se ponían de
> acuerdo—, pero **no lo resolvió del todo**: lo concentró en un sitio donde sigue siendo
> volátil. El arreglo completo tiene un nombre y está fuera del alcance de este laboratorio:
> **persistencia**. Una base de datos, o Redis con su archivo de volcado, o un
> `PersistentVolume` montado en el pod.
>
> **En el informe de la Actividad 6 esto no se esconde, se nombra.** Una frase basta: «el
> contador mantiene su estado en memoria; un reinicio lo pierde. Para producción se
> sustituiría por *<lo que usted elija>*, con el costo y la complejidad que eso añade».
> Reconocer un límite conocido vale más que fingir que no existe, y el evaluador que
> encuentre la fragilidad por su cuenta sacará la conclusión contraria.
>
> **Y el matiz:** para un contador de visitas, perder la cuenta en un reinicio puede ser
> perfectamente aceptable. Para un saldo bancario, no. **La decisión depende de lo que
> cuesta el dato perdido**, y esa frase es la que distingue un informe de arquitectura de
> una lista de tecnologías.

### 4.5 El precio del arreglo

Nada es gratis. Compruebe cuánto cuesta:

```bash
kubectl scale deployment contador --replicas=0
```

```text
deployment.apps/contador scaled
```

```bash
kubectl wait --for=delete pod -l app=contador --timeout=90s
```

```text
pod/contador-66674b5668-8s8z2 condition met
```

> **No escriba aquí «espere cinco segundos».** Un pod no muere cuando usted lo pide: recibe
> una señal, termina lo que tiene entre manos y se va, y Kubernetes le concede hasta treinta
> segundos para hacerlo. Si mide antes de tiempo, el pod moribundo todavía contesta y el
> experimento le dirá lo contrario de lo que quería demostrar. `kubectl wait --for=delete`
> no sigue hasta que ha desaparecido de verdad. **Esta orden vale para cualquier
> experimento suyo que necesite que algo esté realmente caído.**

Ahora sí, consulte:

```bash
curl.exe -i http://localhost:30080/api/visitas
```

```
HTTP/1.1 503 Service Unavailable
...
{
  "error": "dependencia no disponible",
  "dependencia": "servicio-contador",
  "motivo": "no se pudo conectar: [Errno 111] Connection refused",
  "intentos": 1,
  "instancia": "catalogo-78777555c6-62945"
}
```

El catálogo ya no puede contar visitas. **Ganó corrección y perdió autonomía.** Antes nunca
fallaba y siempre mentía; ahora dice la verdad o dice que no puede. Decidir cuál de las dos
cosas prefiere, y para qué datos, es trabajo de arquitectura.

Vuelva a levantarlo:

```bash
kubectl scale deployment contador --replicas=1
```

```text
deployment.apps/contador scaled
```

```bash
kubectl rollout status deployment/contador
```

```text
Waiting for deployment "contador" rollout to finish: 0 of 1 updated replicas are available...
deployment "contador" successfully rolled out
```

---

## Paso 5 — Un pedido: dos servicios hablando

### 5.1 Crear un pedido

Desde PowerShell:

```bash
curl.exe -X POST -H "Content-Type: application/json" -d '{\"producto_id\":2,\"cantidad\":3}' http://localhost:30080/api/pedidos
```

> **Fíjese en las comillas, porque es la causa de error más frecuente de todo el
> laboratorio.** La cabecera va entre comillas **dobles**; el cuerpo JSON va entre comillas
> **simples** y con cada comilla doble de dentro precedida de una barra invertida:
> `'{\"producto_id\":2}'`. Si lo escribe con comillas dobles por fuera, PowerShell se come
> las de dentro y el servicio responde `400 Bad Request` quejándose de que el JSON no es
> válido.

Salida real:

```json
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "pedido": {
    "id": "3164b4f9",
    "producto_id": 2,
    "producto_nombre": "Monitor 27 pulgadas",
    "cantidad": 3,
    "precio_unitario": 1150000,
    "total": 3450000,
    "creado": "2026-12-11T05:14:07+00:00",
    "atendido_por": "pedidos-8578c56949-8qsrc",
    "catalogo_consultado": "catalogo-78777555c6-qmnlh",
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
curl.exe -i -X POST -H "Content-Type: application/json" -d '{\"producto_id\":99}' http://localhost:30080/api/pedidos
```

```
HTTP/1.1 404 Not Found
...
{
  "error": "el producto no existe en el catálogo",
  "producto_id": 99,
  "instancia": "pedidos-8578c56949-8qsrc"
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

```text
deployment.apps/catalogo scaled
```

Espere a que el último pod se haya ido de verdad —no a ojo— y vuelva a intentar un pedido
**válido**:

```bash
kubectl wait --for=delete pod -l app=catalogo --timeout=90s
```

```text
pod/catalogo-78777555c6-qmnlh condition met
pod/catalogo-78777555c6-dmn5w condition met
pod/catalogo-78777555c6-62945 condition met
```


```bash
curl.exe -i -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos
```

```
HTTP/1.1 503 Service Unavailable
{
  "error": "no se pudo validar el producto",
  "dependencia": "servicio-catalogo",
  "motivo": "no se pudo conectar: ...",
  "intentos": 1,
  "instancia": "pedidos-8578c56949-8qsrc"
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

```text
deployment.apps/catalogo scaled
```

```bash
kubectl rollout status deployment/catalogo
```

```text
Waiting for deployment "catalogo" rollout to finish: 0 of 1 updated replicas are available...
deployment "catalogo" successfully rolled out
```

---

## Paso 6 — Descubrimiento por nombre: ni una IP escrita a mano

Busque una dirección IP en toda la configuración del sistema:

```bash
Select-String -Path k8s\*.yaml -Pattern "CONTADOR_URL|CATALOGO_URL"
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> Select-String -Path k8s\*.yaml -Pattern "CONTADOR_URL|CATALOGO_URL"

k8s\00-ajustes.yaml:40:  CONTADOR_URL: "http://contador:8000"
k8s\00-ajustes.yaml:41:  CATALOGO_URL: "http://catalogo:8000"
k8s\02-catalogo.yaml:57:            - name: CONTADOR_URL
k8s\02-catalogo.yaml:61:                  key: CONTADOR_URL
k8s\03-pedidos.yaml:62:            - name: CATALOGO_URL
k8s\03-pedidos.yaml:66:                  key: CATALOGO_URL
```

> En macOS o Linux: `grep -r "CONTADOR_URL\|CATALOGO_URL" k8s/`.

**Seis líneas, y ni una sola dirección IP.** Fíjese en el reparto, porque no es casual: las
**dos primeras** son el ConfigMap, el único sitio donde la dirección está *escrita*; las
**cuatro restantes** son los dos servicios que la *leen*, cada uno con el nombre de la
variable y la clave del ConfigMap de donde sale. Un valor, dos lectores, cero copias.

`contador` y `catalogo` no son nombres de máquina: son **nombres de Service**, y el DNS
interno del clúster los resuelve en el momento de la llamada.

### 6.1 Verlo con sus ojos

Un Service tiene **una IP estable**. Los pods que hay detrás tienen **varias IP que
cambian**. Véalo:

```bash
kubectl get service contador
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get service contador
NAME       TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
contador   ClusterIP   10.96.201.88    <none>        8000/TCP   6m
```

Ese `10.96.201.88` es la IP del **Service**. No es la de ningún pod: es una dirección
virtual que el clúster mantiene fija mientras el Service exista.

Ahora las IP reales de los pods que hay detrás del catálogo:

```bash
kubectl get endpointslices -l kubernetes.io/service-name=catalogo
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get endpointslices -l kubernetes.io/service-name=catalogo
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                           AGE
catalogo-x7k2m   IPv4          8000    10.244.0.6,10.244.0.7,10.244.0.8    6m
```

> **Si ha visto `kubectl get endpoints catalogo` en otro sitio, funciona igual pero avisa:**
>
> ```text
> Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
> ```
>
> Son la misma información con dos formas. `Endpoints` guardaba **todas** las direcciones de
> un Service en un único objeto, lo que en un servicio con miles de réplicas obligaba a
> reenviar la lista entera cada vez que un pod nacía o moría. `EndpointSlice` la parte en
> trozos, y un pod nuevo solo mueve su trozo. Es una lección en sí misma: **un diseño que
> funciona con tres réplicas puede no funcionar con tres mil**, la corrección llega años
> después, y durante mucho tiempo conviven las dos formas. Buena parte de la documentación
> y de los tutoriales que encontrará siguen enseñando la vieja.

**Tres IP, una por réplica.** El Service reparte entre esas tres. Apunte esas tres
direcciones en un papel: las vamos a comparar en el apartado siguiente.

### 6.2 La prueba

Borre los pods del catálogo y mire las IP antes y después.

**Antes:**

```bash
kubectl get endpointslices -l kubernetes.io/service-name=catalogo
```

```text
catalogo-x7k2m   IPv4   8000   10.244.0.6,10.244.0.7,10.244.0.8   6m
```

**Bórrelos:**

```bash
kubectl delete pod -l app=catalogo --field-selector status.phase=Running --wait=false
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl delete pod -l app=catalogo --field-selector status.phase=Running --wait=false
pod "catalogo-78777555c6-62945" deleted from default namespace
pod "catalogo-78777555c6-dmn5w" deleted from default namespace
pod "catalogo-78777555c6-qmnlh" deleted from default namespace
```

Espere a que las tres réplicas nuevas estén listas —otra vez, no a ojo—:

```bash
kubectl rollout status deployment/catalogo --timeout=120s
```

```text
Waiting for deployment "catalogo" rollout to finish: 1 of 3 updated replicas are available...
deployment "catalogo" successfully rolled out
```

> Aquí `rollout status` **sí** basta, y la diferencia con el paso 8.1 merece un segundo.
> Allí el problema era el pod *viejo*, que seguía atendiendo después del `rolled out`. Aquí
> no hay versión vieja: los tres pods murieron a la vez y los tres nuevos son idénticos. **La
> orden correcta depende de qué está esperando**: que algo nazca (`rollout status`), que algo
> muera (`wait --for=delete`), o que no quede rastro del anterior (contar los pods).

Ahora mire otra vez:

```bash
kubectl get endpointslices -l kubernetes.io/service-name=catalogo
```

```text
catalogo-x7k2m   IPv4   8000   10.244.0.14,10.244.0.15,10.244.0.16   7m
```

```bash
kubectl get pods -l app=catalogo
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get pods -l app=catalogo
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-78777555c6-4vbnm    1/1     Running   0          22s
catalogo-78777555c6-9xptr    1/1     Running   0          22s
catalogo-78777555c6-c6zkd    1/1     Running   0          22s
```

**Las tres IP son otras. Los tres nombres son otros.** Y la configuración del sistema no se
tocó. Compruebe que todo sigue funcionando:

```bash
curl.exe http://localhost:30080/api/productos
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> curl.exe http://localhost:30080/api/productos
{
  "instancia": "catalogo-78777555c6-9xptr",
  "productos": [
    {
      "id": 1,
      "nombre": "Teclado mecánico",
      "precio": 249000
    },
    {
      "id": 2,
      "nombre": "Monitor 27 pulgadas",
      "precio": 1150000
    },
    {
      "id": 3,
      "nombre": "Audífonos con cancelación de ruido",
      "precio": 680000
    }
  ]
}
```

> **Si el nombre del Deployment no cambió pero sí el sufijo del pod**, es lo esperado: el
> ReplicaSet sigue siendo el mismo (`7c9d8f5b4`) porque la plantilla no cambió; lo que se
> recrearon son los pods.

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

```text
deployment.apps/contador scaled
```

```bash
kubectl wait --for=delete pod -l app=contador --timeout=90s
```

```text
pod/contador-66674b5668-8s8z2 condition met
```

> **No escriba aquí «espere cinco segundos».** Un pod no muere cuando usted lo pide: recibe
> una señal, termina lo que tiene entre manos y se va, y Kubernetes le concede hasta treinta
> segundos para hacerlo. Si mide antes de tiempo, el pod moribundo todavía contesta y el
> experimento le dirá lo contrario de lo que quería demostrar. `kubectl wait --for=delete`
> no sigue hasta que ha desaparecido de verdad. **Esta orden vale para cualquier
> experimento suyo que necesite que algo esté realmente caído.**

Ahora sí, consulte:

Desde PowerShell, las tres rutas públicas:

```bash
curl.exe -s -o NUL -w "productos: %{http_code}\n" http://localhost:30080/api/productos
```

```bash
curl.exe -s -o NUL -w "visitas:   %{http_code}\n" http://localhost:30080/api/visitas
```

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' -o NUL -w "pedidos:   %{http_code}\n" http://localhost:30080/api/pedidos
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

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get pods -l app=catalogo
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-78777555c6-62945    1/1     Running   0          11m
catalogo-78777555c6-dmn5w    1/1     Running   0          11m
catalogo-78777555c6-qmnlh    1/1     Running   0          11m
```

Los tres pods siguen en `1/1 Running`, con **`RESTARTS` en 0**. **El catálogo no se declara enfermo porque una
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

```text
deployment.apps/contador scaled
```

```bash
kubectl rollout status deployment/contador
```

```text
Waiting for deployment "contador" rollout to finish: 0 of 1 updated replicas are available...
deployment "contador" successfully rolled out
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

```text
deployment.apps/contador env updated
```

```bash
kubectl rollout status deployment/contador
```

```text
Waiting for deployment "contador" rollout to finish: 1 old replicas are pending termination...
deployment "contador" successfully rolled out
```

**No mida todavía.** `successfully rolled out` quiere decir que el pod nuevo está listo, no
que el viejo se haya ido. Compruebe cuántos hay:

```bash
kubectl get pods -l app=contador
```

```text
NAME                        READY   STATUS        RESTARTS   AGE
contador-5c5475cff-gmvpl    1/1     Running       0          12s
contador-66674b5668-d2qdd   1/1     Terminating   0          6m
```

Si ve **dos**, espere unos segundos y repita hasta que quede **uno solo**.

> **Por qué importa, y por qué esto es el paso 8 antes de empezar el paso 8.** Durante una
> actualización progresiva **conviven dos versiones del servicio**, y el Service reparte
> entre ambas. Aquí una tiene el retardo de 9 segundos y la otra no, así que si mide en esa
> ventana obtendrá 9 segundos o 14 milisegundos según a cuál le toque responder, y creerá
> que el laboratorio está roto.
>
> **No es un defecto de Kubernetes: es su propósito.** La alternativa —apagar el viejo antes
> de encender el nuevo— significa un corte del servicio en cada despliegue. El precio de no
> cortar nunca es que, durante unos segundos, hay dos versiones de su código atendiendo
> peticiones de verdad.
>
> **Y la consecuencia para su proyecto, que es lo que va en el informe:** dos versiones
> conviviendo obliga a que los cambios sean **compatibles hacia atrás**. Si la versión nueva
> cambia el nombre de un campo de la respuesta, durante esa ventana unos clientes recibirán
> el nombre viejo y otros el nuevo. Por eso los campos se añaden antes de usarse y se
> retiran mucho después de dejar de usarse, en dos despliegues separados y nunca en uno.

### 8.2 Medir

El catálogo espera 2000 ms, según el ConfigMap. Compruébelo:

```bash
kubectl get configmap ajustes -o jsonpath='{.data.TIEMPO_ESPERA_MS}'
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get configmap ajustes -o jsonpath='{.data.TIEMPO_ESPERA_MS}'
2000
```

> El `2000` sale **pegado al prompt siguiente, sin salto de línea**. No es un fallo:
> `jsonpath` devuelve el valor crudo, sin adornos.

Ahora consulte, midiendo el tiempo. Desde PowerShell:

```bash
curl.exe -s -o NUL -w "codigo=%{http_code} tiempo=%{time_total}s\n" http://localhost:30080/api/visitas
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
kubectl set env deployment/catalogo TIEMPO_ESPERA_MS=10000
```

```text
deployment.apps/catalogo env updated
```

> **No use `kubectl patch` con el JSON pegado detrás de `-p=` en Windows.** PowerShell
> retira las comillas dobles al pasar argumentos a un programa que no es suyo, así que
> `kubectl` recibe un JSON deformado y el servidor contesta `The request is invalid`, sin
> mencionar las comillas por ninguna parte. `set env` fija el valor en el Deployment, que es
> lo que aquí interesa; para parchear de verdad un ConfigMap desde Windows, `--patch-file`.

Un cambio de configuración no se aplica solo: hay que reiniciar quien lo lee. `set env` lo
hace por usted, pero si hubiera editado el ConfigMap haría falta:

```bash
kubectl rollout restart deployment/catalogo
```

```text
deployment.apps/catalogo restarted
```

```bash
kubectl rollout status deployment/catalogo
```

```text
Waiting for deployment "catalogo" rollout to finish: 0 of 1 updated replicas are available...
deployment "catalogo" successfully rolled out
```

Mida otra vez:

```bash
curl.exe -s -o NUL -w "codigo=%{http_code} tiempo=%{time_total}s\n" http://localhost:30080/api/visitas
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
kubectl set env deployment/catalogo TIEMPO_ESPERA_MS=2000
kubectl rollout status deployment/catalogo --timeout=120s
```

```text
deployment.apps/catalogo env updated
deployment "catalogo" successfully rolled out
```

> Si prefiere dejarlo leyendo el ConfigMap otra vez, en lugar de con un valor fijo:
> `kubectl apply -f k8s\02-catalogo.yaml`.

```bash
kubectl set env deployment/contador RETARDO_MS=0
```

```text
deployment.apps/contador env updated
```

```bash
kubectl rollout restart deployment/catalogo
```

```text
deployment.apps/catalogo restarted
```

```bash
kubectl rollout status deployment/catalogo
```

```text
Waiting for deployment "catalogo" rollout to finish: 0 of 1 updated replicas are available...
deployment "catalogo" successfully rolled out
```

---

## Paso 9 — El reintento que duplica el pedido

El paso más importante del laboratorio. Reintentar parece siempre buena idea. No lo es.

### 9.1 Empezar limpio

```bash
curl.exe -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
```

> **De dónde sale esa cabecera.** Borrar todos los pedidos es una operación destructiva y
> está protegida con un token que **no está en el código ni en la imagen**: llega desde un
> Secret de Kubernetes que `desplegar.ps1` aplicó en el paso 2. Sin la cabecera, la respuesta
> es `401`. El paso 15 lo desarrolla; por ahora basta con copiarla.

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "borrados": 2
}
```

Esa ruta existe solo para poder repetir el experimento; **no estaría en un sistema real**.
Compruebe que no queda nada:

```bash
curl.exe http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 0,
  "pedidos": []
}
```

### 9.2 Sin clave de idempotencia

> **Sobre los bloques de salida de este paso.** Para que la comparación se lea de un vistazo,
> aquí se muestran **solo los campos que importan** del pedido. La respuesta real trae además
> `precio_unitario`, `creado`, `atendido_por` y `catalogo_consultado`, como se vio en el paso 5.

Envíe **la misma petición dos veces**, como haría un cliente que reintenta porque no recibió
la respuesta:

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "pedido": {
    "id": "b8aacc34",
    "producto_id": 1,
    "producto_nombre": "Teclado mecánico",
    "cantidad": 1,
    "total": 249000
  }
}
```

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-l8sqs",
  "pedido": {
    "id": "a8b9c138",
    "producto_id": 1,
    "producto_nombre": "Teclado mecánico",
    "cantidad": 1,
    "total": 249000
  }
}
```

Los `id` son distintos: `b8aacc34` y `a8b9c138`. Cuente:

```bash
curl.exe -s http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "total": 2,
  "pedidos": [
    {
      "id": "b8aacc34",
      "producto_id": 1,
      "total": 249000
    },
    {
      "id": "a8b9c138",
      "producto_id": 1,
      "total": 249000
    }
  ]
}
```

**Hay dos pedidos.** El usuario pidió un teclado y le van a llegar dos. En un sistema real
esto es un cargo duplicado en una tarjeta.

### 9.3 Con clave de idempotencia

**Antes de nada, deje una sola réplica de pedidos.** La razón la verá en el 9.4, y es la
mitad de lo que este paso enseña:

```bash
kubectl scale deployment pedidos --replicas=1
```

```text
deployment.apps/pedidos scaled
```

Repita `kubectl get pods -l app=pedidos` hasta que quede **una sola línea**. Mientras haya
dos, el experimento le dará resultados al azar:

```bash
kubectl get pods -l app=pedidos
```

```text
NAME                       READY   STATUS    RESTARTS   AGE
pedidos-8578c56949-8qsrc    1/1     Running   0          14m
```

Ahora sí. Limpie y repita, pero añadiendo la cabecera `Idempotency-Key`:

```bash
curl.exe -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "borrados": 2
}
```

```bash
curl.exe -i -X POST -H "Content-Type: application/json" -H "Idempotency-Key: pedido-001" -d '{\"producto_id\":2}' http://localhost:30080/api/pedidos
```

```
HTTP/1.1 201 Created
... "id": "d595c90b" ...
```

Exactamente la misma petición, con la misma clave:

```bash
curl.exe -i -X POST -H "Content-Type: application/json" -H "Idempotency-Key: pedido-001" -d '{\"producto_id\":2}' http://localhost:30080/api/pedidos
```

```
HTTP/1.1 200 OK
{
  "instancia": "pedidos-8578c56949-8qsrc",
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
curl.exe -s http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 1,
  "pedidos": [
    {
      "id": "d595c90b",
      "producto_id": 2,
      "total": 1150000
    }
  ]
}
```

**Un solo pedido.** El reintento ya no duplica.

### 9.4 El mismo experimento, con dos réplicas

Devuelva pedidos a dos réplicas y repítalo exactamente igual, cambiando solo la clave:

```bash
kubectl scale deployment pedidos --replicas=2
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
deployment.apps/pedidos scaled
deployment "pedidos" successfully rolled out
```

```bash
curl.exe -s -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
curl.exe -s -X POST -H "Content-Type: application/json" -H "Idempotency-Key: pedido-002" -d '{\"producto_id\":2}' http://localhost:30080/api/pedidos | Select-String '"id"'
curl.exe -s -X POST -H "Content-Type: application/json" -H "Idempotency-Key: pedido-002" -d '{\"producto_id\":2}' http://localhost:30080/api/pedidos | Select-String '"id"'
```

```text
    "id": "f8b6e93c",
    "id": "aaadea94",
```

**Dos identificadores distintos, con la misma clave.** La protección que acaba de funcionar
ha dejado de funcionar, y no se ha tocado ni una línea de código.

> **Qué ha pasado.** La tabla de claves ya usadas vive **en la memoria de cada réplica**. El
> primer `POST` lo atendió una y anotó `pedido-002` en su tabla; el segundo lo atendió la
> otra, que no había visto esa clave en su vida, y creó un pedido nuevo con toda
> naturalidad. Ninguna de las dos hizo nada incorrecto.
>
> **El mecanismo es correcto; su almacenamiento no.** Esta distinción vale más que todo el
> apartado: una idea de diseño acertada puede quedar inservible por *dónde* se guarda el
> dato que la sostiene. Y lo peor es cómo falla —**a veces**, según a qué réplica le toque
> responder—, que es la peor forma de fallar: funciona en sus pruebas, falla en producción,
> y no hay manera de reproducirlo a voluntad.
>
> Si al ejecutarlo le salen los dos `id` **iguales**, no se alegre: significa que las dos
> peticiones cayeron por azar en la misma réplica. Repítalo y acabará viendo el salto.
> **Un defecto que solo aparece a veces sigue estando ahí todo el tiempo.**

Es el mismo problema que encontrará en el paso 12 y que la Actividad 6 le pide resolver.
Apúntelo ahora, porque la solución que elija para los pedidos tiene que arreglar también
esto: **no basta con compartir la lista de pedidos, hay que compartir la tabla de claves.**

### 9.5 Ahora con reintentos automáticos activados

Suba los reintentos a 2 y repita el experimento del 9.2:

```bash
kubectl set env deployment/pedidos REINTENTOS=2
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
deployment.apps/pedidos env updated
deployment "pedidos" successfully rolled out
```

> **Por qué `set env` y no `kubectl patch` sobre el ConfigMap.** El valor vive en el
> ConfigMap `ajustes`, así que lo natural sería parchearlo ahí. En Windows no lo haga:
> `kubectl patch ... -p '{"data":{"REINTENTOS":"2"}}'` le devolverá
> `The request is invalid`, porque PowerShell retira las comillas dobles al pasar argumentos
> a un programa que no es suyo y `kubectl` recibe un JSON deformado. `set env` sobre el
> Deployment hace el mismo trabajo sin pelearse con el entrecomillado, y sustituye la
> referencia al ConfigMap por un valor fijo mientras dure el experimento. Si alguna vez
> necesita de verdad parchear un ConfigMap, use `--patch-file`, como en el
> [paso 13.1](#paso-13--medir-el-consumo-real-y-ajustar-los-recursos).

Ahora hay que conseguir que las llamadas al catálogo fallen, para que los reintentos se
disparen. La forma más limpia es dejarlo sin réplicas:

```bash
kubectl scale deployment catalogo --replicas=0
kubectl wait --for=delete pod -l app=catalogo --timeout=90s
```

```text
deployment.apps/catalogo scaled
pod/catalogo-78777555c6-qmnlh condition met
pod/catalogo-78777555c6-dmn5w condition met
pod/catalogo-78777555c6-62945 condition met
```

```bash
curl.exe -i -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos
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

```text
deployment.apps/catalogo scaled
```

```bash
kubectl set env deployment/pedidos REINTENTOS=0
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
deployment.apps/pedidos env updated
deployment "pedidos" successfully rolled out
```

> Esto deja `REINTENTOS` fijado a `"0"` en el Deployment, no leído del ConfigMap. Para
> devolverlo del todo a como estaba: `kubectl apply -f k8s\03-pedidos.yaml`.

> **La conclusión del paso, en una frase:** el reintento automático es seguro **solo** sobre
> operaciones idempotentes. Activarlo sobre un `POST` que crea algo, sin clave de
> idempotencia, no mejora la fiabilidad: multiplica los efectos.

---

## Paso 10 — Rastrear una petición por tres servicios

Hemos visto que cada respuesta trae un campo `correlacion`. Ahora vamos a usarlo.

### 10.1 Enviar una petición con un identificador propio

Desde PowerShell:

```bash
curl.exe -s -H "X-Correlacion: MI-PRUEBA-001" -X POST -H "Content-Type: application/json" -d '{\"producto_id\":3}' http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "pedido": {
    "id": "7f21ab09",
    "producto_id": 3,
    "producto_nombre": "Audífonos con cancelación de ruido",
    "cantidad": 1,
    "total": 680000,
    "correlacion": "MI-PRUEBA-001"
  }
}
```

**El identificador que usted mandó vuelve en la respuesta.** No lo generó el sistema: lo
impuso usted, y eso es lo que permite buscarlo después.

### 10.2 Buscar ese identificador en los tres servicios

Desde la **otra** terminal, la de `kubectl`:

```bash
kubectl logs -l app=puerta --tail=50 | Select-String MI-PRUEBA-001
```

```bash
kubectl logs -l app=pedidos --tail=50 | Select-String MI-PRUEBA-001
```

```bash
kubectl logs -l app=catalogo --tail=50 | Select-String MI-PRUEBA-001
```

> En macOS o Linux, `Select-String` se escribe `grep`:
> `kubectl logs -l app=pedidos --tail=50 | grep MI-PRUEBA-001`

Salida de los tres, puesta en orden:

```
172.18.0.6 corr=MI-PRUEBA-001 "POST /api/pedidos HTTP/1.1" estado=201 destino=10.244.0.7:8000 tiempo_total=0.008 tiempo_servicio=0.008
[pedidos-8578c56949-8qsrc] corr=MI-PRUEBA-001 "POST /api/pedidos HTTP/1.1" 201 -
[catalogo-78777555c6-qmnlh] corr=MI-PRUEBA-001 "GET /api/productos/3 HTTP/1.1" 200 -
```

**Ese es el recorrido completo de una petición**, reconstruido con un identificador y tres
`grep`. Se ve qué entró por la puerta, qué réplica de pedidos lo atendió, a qué réplica del
catálogo preguntó y cuánto tardó cada tramo.

> **Esto es rastreo distribuido en su forma más simple.** Herramientas como Jaeger o Zipkin
> hacen lo mismo con más lujo: dibujan el árbol de llamadas y miden cada tramo. Pero el
> mecanismo de fondo es exactamente este: un identificador que se propaga y se registra.

### 10.3 Sin el identificador no hay nada que hacer

Imagine que un pedido salió mal y solo tiene la hora. Mire el volumen de registros:

```bash
kubectl logs -l app=catalogo --tail=100 | Measure-Object -Line
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl logs -l app=catalogo --tail=100 | Measure-Object -Line

Lines Words Characters Property
----- ----- ---------- --------
  300
```

Trescientas líneas, y eso con un laboratorio en el que solo trabaja usted. **Pida cien
líneas por réplica y le llegan trescientas**, porque `-l app=catalogo` junta las tres.

> En macOS o Linux el equivalente es `| wc -l`.

Con tres réplicas del catálogo, dos de pedidos y tráfico real, encontrar las líneas que
pertenecen a **una** petición entre todas las demás es impracticable sin el identificador.
Por eso la correlación no es un adorno.

---

## Paso 11 — El contrato de la API

### 11.1 Leerlo

Ábralo con el Bloc de notas:

```bash
notepad contrato.yaml
```

> En macOS o Linux: `less contrato.yaml`, y se sale con la tecla `q`.

### 11.2 Verlo como documentación navegable

1. Abra **https://editor.swagger.io** en el navegador.
2. Menú *File* → *Import file* → elija su `contrato.yaml`.
3. La columna derecha muestra la documentación generada, con cada ruta desplegable.

> Nada de lo que ve a la derecha se escribió a mano. Esa es la razón de ser de un contrato
> formal: **un archivo, muchos usos**. De aquí salen también clientes generados
> automáticamente y pruebas de contrato.

### 11.3 Comprobar que el contrato no miente

Un contrato que no coincide con la realidad es peor que no tener contrato. Verifique tres
afirmaciones suyas, desde PowerShell:

**Dice que `GET /api/productos/{id}` devuelve 404 si no existe:**

```bash
curl.exe -s -o NUL -w "%{http_code}\n" http://localhost:30080/api/productos/99
```

```text
404
```

**Dice que `POST /api/pedidos` con producto inexistente devuelve 404, no 503:**

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -d '{\"producto_id\":99}' -o NUL -w "%{http_code}\n" http://localhost:30080/api/pedidos
```

```text
404
```

> **Ese 404 es el detalle fino del contrato.** El catálogo le dijo a pedidos «ese producto
> no existe», y pedidos **no** lo convirtió en un 503. Un 503 significaría «el catálogo no
> está disponible», que es falso: el catálogo respondió perfectamente. Confundir las dos
> cosas manda al equipo de guardia a revisar un servicio que está sano.

**Dice que una clave de idempotencia repetida devuelve 200:**

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -H "Idempotency-Key: verificacion" -d '{\"producto_id\":1}' -o NUL -w "%{http_code}\n" http://localhost:30080/api/pedidos
```

```text
201
```

```bash
curl.exe -s -X POST -H "Content-Type: application/json" -H "Idempotency-Key: verificacion" -d '{\"producto_id\":1}' -o NUL -w "%{http_code}\n" http://localhost:30080/api/pedidos
```

```text
200
```

Debe salir `404`, `404`, `201` y `200`. Si alguna no coincide, **el contrato está mal y hay
que corregirlo**: es un documento vivo, no un trámite.

---

## Paso 12 — Encontrar el defecto que queda

Este paso no tiene solución escrita. Es su punto de partida para la Actividad 6.

### 12.1 El experimento

Pedidos tiene **dos** réplicas. Cree varios pedidos y luego consulte la lista varias veces:

```bash
curl.exe -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
```

```text
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "borrados": 1
}
```

**Deténgase en ese `1`.** Si antes había cuatro pedidos, ¿por qué dice que borró uno?

Porque **el borrado también pasa por el repartidor**. La orden llegó a *una* réplica, que
vació *su* lista; la otra conservó los suyos intactos. Vuelva a lanzar el mismo `DELETE` dos
o tres veces y verá cambiar el número y la instancia, porque cada vez le toca a una.

> **Este es el mismo defecto que el paso va a demostrar, pero visto desde el lado que hace
> daño.** Que una lectura devuelva un número incompleto confunde. Que un **borrado** se
> aplique solo a la mitad de los datos es otra cosa: el sistema le ha dicho `200 OK` a una
> operación que no hizo. Quien la pidió creerá que los datos ya no están.
>
> Imagínelo fuera del laboratorio: un cliente ejerce su derecho a que borren sus datos, el
> sistema confirma, y la mitad siguen ahí. **La confirmación es la parte peligrosa**, porque
> cierra la posibilidad de volver a intentarlo. Anótelo para el informe, porque un borrado
> que miente es un defecto de otra categoría que una lectura inconsistente.

No se preocupe si los números que vea a continuación no son exactamente los de este
documento: arrastrará los pedidos que el borrado no alcanzó, incluidos los que haya creado
en pasos anteriores. **Lo que importa no son las cifras, sino que sean distintas entre sí.**

Cree **cinco** pedidos de golpe:

```bash
1..5 | ForEach-Object { curl.exe -s -X POST -H "Content-Type: application/json" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos > $null }
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> 1..5 | ForEach-Object { curl.exe -s ... > $null }
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03>
```

No imprime nada: el `> $null` descarta las respuestas a propósito.

> **Cinco, no cuatro, y la razón importa.** El reparto entre las dos réplicas es alterno, así
> que un número **par** de pedidos deja a las dos con la misma cuenta y el defecto **no se
> ve**: las seis consultas devolverían 2 y 2, y la conclusión sería «funciona bien». Con un
> número impar la asimetría queda a la vista. Que un defecto real se esconda según cómo se
> pruebe es, en sí mismo, parte de lo que este paso enseña.

Ahora consulte la lista seis veces seguidas. Solo interesan las tres primeras líneas de cada
respuesta, que son las que traen la instancia y el total:

```bash
1..6 | ForEach-Object { curl.exe -s http://localhost:30080/api/pedidos | Select-Object -First 3; "" }
```

### 12.2 Qué va a ver

El campo `total` **cambia** según qué réplica responda:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> 1..6 | ForEach-Object { curl.exe -s ... | Select-Object -First 3; "" }
{
  "instancia": "pedidos-8578c56949-8qsrc",
  "total": 3,

{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 2,

{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 2,

{
  "instancia": "pedidos-8578c56949-8qsrc",
  "total": 3,

{
  "instancia": "pedidos-8578c56949-l8sqs",
  "total": 2,

{
  "instancia": "pedidos-8578c56949-8qsrc",
  "total": 3,
```

**Tres y dos, según quién responda.** Creó cinco pedidos y ninguna réplica tiene los cinco:
cada una guardó los que le tocaron. Es exactamente el defecto del contador en el
Laboratorio 02, reaparecido en otro servicio.

> Si le salen los seis iguales, repita el comando: el reparto puede mandar varias seguidas a
> la misma réplica. Con seis intentos es muy raro que no se vea el salto.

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
curl.exe -s -X POST -H "Content-Type: application/json" -H "Idempotency-Key: k1" -d '{\"producto_id\":1}' http://localhost:30080/api/pedidos | Select-String '"id"'
```

```text
{"instancia":"pedidos-8578c56949-8qsrc","pedido":{"id":"c01a7e55",...},"repetido":true}
{"instancia":"pedidos-8578c56949-l8sqs","pedido":{"id":"3d9f0b21",...}}
{"instancia":"pedidos-8578c56949-8qsrc","pedido":{"id":"c01a7e55",...},"repetido":true}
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

## Paso 13 — Medir el consumo real y ajustar los recursos

Aquí empieza la segunda mitad del laboratorio, la de la semana 7. Hasta ahora el sistema
funcionaba; a partir de ahora hay que poder **defender cada número** que lo configura.

Abra `k8s\02-catalogo.yaml` y mire el bloque `resources`. Dice `requests: memory: 64Mi`.
La pregunta que la Actividad 6 va a hacerle es: **¿por qué 64 y no 512?** Si la respuesta es
«venía así», acaba de tomar una decisión de costo y de disponibilidad sin datos.

### 13.1 Instalar `metrics-server`

Sin este componente no hay forma de saber cuánto consume un pod, y los pasos 13 y 14 no se
pueden hacer. **No viene activo en Docker Desktop.** Compruébelo:

```bash
kubectl top pods
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl top pods
error: Metrics API not available
```

Instálelo:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

```text
serviceaccount/metrics-server created
clusterrole.rbac.authorization.k8s.io/system:aggregated-metrics-reader created
deployment.apps/metrics-server created
apiservice.apiregistration.k8s.io/v1beta1.metrics.k8s.io created
```

Espere un minuto y vuelva a probar. **Es muy probable que siga fallando**, y no es culpa
suya: en un clúster local, `metrics-server` no confía en el certificado del nodo y se queda
sin arrancar. Compruébelo:

```bash
kubectl get pods -n kube-system -l k8s-app=metrics-server
```

```text
NAME                              READY   STATUS    RESTARTS   AGE
metrics-server-7b8d4c9f5-pq2xn    0/1     Running   0          72s
```

`0/1` significa que el pod corre pero no pasa su sonda. Se arregla añadiéndole una bandera
de arranque, y esa modificación viene escrita en un archivo que ya tiene:

```bash
type parche-metrics-server.json
```

```text
[
  {
    "op": "add",
    "path": "/spec/template/spec/containers/0/args/-",
    "value": "--kubelet-insecure-tls"
  }
]
```

Léalo despacio, porque dice exactamente lo que va a pasar: **añadir** (`add`), al **final de
la lista de argumentos** del primer contenedor (`/args/-`, donde el guion significa «al
final»), el **valor** `--kubelet-insecure-tls`. Eso es un *JSON Patch*: no reemplaza el
despliegue entero, solo describe la diferencia. Aplíquelo:

```bash
kubectl patch deployment metrics-server -n kube-system --type=json --patch-file parche-metrics-server.json
```

```text
deployment.apps/metrics-server patched
```

> **Por qué un archivo y no el parche escrito en la misma línea.** Casi toda la
> documentación de Kubernetes muestra esta orden con el JSON pegado detrás de `-p=`. En
> PowerShell **no funciona**: al pasar argumentos a un programa que no es de PowerShell, el
> intérprete retira las comillas dobles, de modo que `kubectl` recibe `[{op:add,...}]` en
> lugar de `[{"op":"add",...}]` y el servidor responde:
>
> ```text
> The request is invalid: the server rejected our request due to an error in our request
> ```
>
> Ese mensaje no dice «sus comillas se perdieron», dice «su petición es inválida», y ahí se
> pierde una hora. `--patch-file` evita el problema de raíz: el archivo llega intacto porque
> el intérprete nunca lo toca. **Es el mismo motivo por el que, en general, conviene mover a
> un archivo cualquier argumento con estructura** —JSON, YAML, una consulta— en vez de
> pelear con el entrecomillado de cada sistema operativo.

```bash
kubectl rollout status deployment/metrics-server -n kube-system
```

```text
deployment "metrics-server" successfully rolled out
```

> **`--kubelet-insecure-tls` desactiva la verificación del certificado del nodo.** En un
> clúster local es aceptable y en producción sería inaceptable: allí la solución es emitir
> certificados correctos, no dejar de comprobarlos. **Anótelo**, porque es exactamente el
> tipo de decisión que el apartado de seguridad del informe debe reconocer en lugar de
> esconder.

Ahora sí:

```bash
kubectl top pods
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl top pods
NAME                        CPU(cores)   MEMORY(bytes)
catalogo-78777555c6-62945   1m           17Mi
catalogo-78777555c6-dmn5w   1m           16Mi
catalogo-78777555c6-qmnlh   1m           16Mi
contador-66674b5668-n4zgg   1m           14Mi
pedidos-8578c56949-8qsrc    1m           16Mi
pedidos-8578c56949-l8sqs    1m           16Mi
puerta-59bcd96844-7dj4x     1m           2Mi
```

### 13.2 Medir en reposo no sirve

Esos números son del sistema **sin hacer nada**. Un servicio en reposo consume lo que cuesta
estar vivo, que no tiene relación con lo que cuesta trabajar. Fíjese en la puerta: **2 Mi**,
veinte veces menos que lo que tiene reservado. Es nginx sin una sola petición que atender, y
sería un disparate dimensionarla con ese dato. Medir así y reservar con ese
número garantiza que el contenedor muera en el primer pico real.

Genere carga y mida después:

```bash
.\medir.ps1 200
```

El script lanza 200 rondas de tres peticiones cada una desde dentro del clúster, y después
imprime las dos tablas que necesita el informe:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> .\medir.ps1 200
==> generando 200 rondas de peticiones y midiendo mientras
    (metrics-server refresca cada ~15 s, asi que esto tarda)
    . . . . . .
    carga terminada; dos muestras mas, porque metrics-server va por detras
    . .

================================================================
 CONSUMO REAL   (pico observado durante la carga)
================================================================

NAME                          CPU(cores)   MEMORY(bytes)
catalogo-78777555c6-62945      9m          17Mi
catalogo-78777555c6-dmn5w     18m          16Mi
catalogo-78777555c6-qmnlh     19m          17Mi
contador-66674b5668-n4zgg     17m          14Mi
pedidos-8578c56949-8qsrc      14m          16Mi
pedidos-8578c56949-l8sqs      15m          16Mi
puerta-59bcd96844-7dj4x       21m           3Mi

================================================================
 LO RESERVADO   (requests y limits de cada Deployment)
================================================================

SERVICIO      req.CPU   req.MEM   lim.CPU   lim.MEM
------------  --------  --------  --------  --------
contador      25m       48Mi      100m      128Mi
catalogo      50m       64Mi      200m      128Mi
pedidos       50m       64Mi      200m      128Mi
puerta        25m       32Mi      100m      64Mi
```

> **El guion muestrea durante la carga y se queda con el valor MÁS ALTO, no con el
> promedio.** El núcleo del sistema mata un contenedor por un instante de exceso, no por una
> media alta. Un servicio que promedia 17 Mi pero toca 40 en un pico necesita un tope por
> encima de 40.
>
> **Y por eso el guion tarda tanto.** `metrics-server` no observa el consumo instantáneo:
> recoge muestras del nodo cada quince segundos y publica la última ventana ya cerrada. Una
> versión anterior de `medir.ps1` generaba la carga, esperaba a que terminara y medía **una
> sola vez**; para entonces la ventana vigente era la de *antes* de la carga, así que la
> tabla salía con `1m` en todos los servicios y el paso no demostraba nada. **Medir un
> sistema es, también, saber cuándo mirar.** Si alguna vez una herramienta le dice que su
> servicio no consume nada bajo carga, sospeche del instrumento antes que del servicio.

Compruébelo usted mismo si quiere: lance `kubectl top pods` a mano en otra ventana mientras
el guion trabaja, y verá las cifras subir y bajar. Ese vaivén es lo que el pico resume.

### 13.3 Leer las dos tablas juntas

Compare fila por fila. Con los números del ejemplo:

| Servicio | Memoria reservada | Pico medido | Aprovechado | CPU reservada | Pico de CPU |
|---|---|---|---|---|---|
| catalogo | 64 Mi | 17 Mi | 27 % | 50m | 19m |
| contador | 48 Mi | 14 Mi | 29 % | 25m | 17m |
| pedidos | 64 Mi | 16 Mi | 25 % | 50m | 15m |
| puerta | 32 Mi | 3 Mi | **9 %** | 25m | **21m** |

**Entre la cuarta parte y la décima.** Y el clúster cuenta lo reservado como ocupado: el
planificador suma `requests`, no consumos. Un nodo con 400 Mi apartados y 100 usados está,
para él, lleno: rechazará pods que cabrían de sobra.

> **Mire la fila de la puerta, porque es la que enseña algo que las otras no.** Es el
> servicio que **menos memoria** consume de los siete —3 Mi de 32 reservados— y, a la vez,
> **el que más CPU** gasta: 21m, por encima del catálogo y de pedidos. No es una anomalía,
> es exactamente lo que debería ocurrir. nginx está escrito en C y no guarda nada, así que
> su huella de memoria es minúscula frente a la de tres intérpretes de Python; pero por él
> pasa **todo** el tráfico, mientras que cada servicio ve solo la parte que le toca.
>
> **De ahí salen dos conclusiones para el informe, y ninguna es evidente antes de medir.**
> La primera: memoria y CPU no se parecen en nada, y dimensionar las dos con la misma regla
> —o peor, por simetría con los servicios vecinos— cuesta dinero todos los días. La segunda,
> más incómoda: **la pieza más barata del sistema es la más cargada**, y es la única que
> tiene una sola réplica. Guárdelo para la pregunta 13 del paso 20.

> **Esta tabla es el corazón del apartado de uso responsable de recursos.** Cópiela al
> informe con sus propios números y con la captura que la respalda.

### 13.4 Ajustar con el dato

La regla, que es una heurística y conviene presentarla como tal: **reserva ≈ el pico
medido; tope ≈ el doble del pico.** Con los números de arriba, el catálogo pasa de reservar
50m y 64 Mi a reservar 20m y 24 Mi, que sigue dejando holgura sobre su pico de 19m:

```bash
kubectl set resources deployment/catalogo --requests=cpu=20m,memory=24Mi --limits=cpu=100m,memory=64Mi
```

```text
deployment.apps/catalogo resource requirements updated
```

> **El tope de memoria se deja en 64 Mi, no en 34.** El doble del pico sería 34 Mi, y sin
> embargo aquí sería imprudente, por una razón que el informe debe recoger: **el pico que
> usted midió es el de una carga que usted inventó.** Doscientas rondas de tres peticiones
> secuenciales no se parecen a un lunes por la mañana. La heurística sirve para la reserva,
> que solo afecta a dónde cabe el pod; el tope es otra cosa, porque pasarse del tope no
> ralentiza nada: **mata el contenedor**. Apretar la reserva ahorra dinero; apretar el tope
> arriesga una caída. No son decisiones simétricas y no se toman con el mismo nervio.

```bash
kubectl rollout status deployment/catalogo
```

```text
deployment "catalogo" successfully rolled out
```

### 13.5 Comprobar que no rompió nada

```bash
kubectl get pods -l app=catalogo
```

```text
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-78777555c6-h4mnp    1/1     Running   0          28s
catalogo-78777555c6-k9wzt    1/1     Running   0          26s
catalogo-78777555c6-v2rbd    1/1     Running   0          24s
```

Lo que tiene que ver: **`1/1 Running` y `RESTARTS` en 0**. Si en vez de eso aparece
`OOMKilled`, bajó demasiado la memoria:

```text
NAME                        READY   STATUS      RESTARTS   AGE
catalogo-78777555c6-h4mnp    0/1     OOMKilled   2          41s
```

> **No es un fallo del ejercicio: es el ejercicio enseñándole dónde estaba el límite.** Suba
> el tope y vuelva a medir. Lo que **no** se hace es subirlo hasta que deje de pasar sin
> mirar el dato: si detrás hay una fuga de memoria, el servicio volverá a morir más tarde y
> consumiendo más. La diferencia entre un tope mal calculado y una fuga se ve en la forma
> del consumo: uno se estabiliza, el otro sube sin parar.

### 13.6 Por qué se ajustaron las `requests` y no los `limits`

No es un descuido. Los dos números hablan con mecanismos distintos:

| | Qué decide | Qué pasa al llegar |
|---|---|---|
| `requests` | **Al planificador**: cuánto aparta el nodo | Nada. Es una reserva contable |
| `limits` | **Al núcleo del sistema**: cuándo cortar | CPU: se ralentiza. **Memoria: el pod muere** |

La asimetría es física, no una decisión de Kubernetes. El tiempo de procesador es divisible:
si un contenedor pide más del asignado, se le da menos y espera. La memoria ya ocupada no se
le puede quitar a un proceso, así que la única acción posible es terminarlo.

**La consecuencia práctica, que es la que hay que recordar:** un tope de CPU apretado se
diagnostica mirando latencia; un tope de memoria apretado se diagnostica mirando reinicios.

---

## Paso 14 — Escalado automático

La Actividad 6 pide **proponer acciones concretas para mejorar la eficiencia**. Esta es la
más directa: que el sistema se dimensione solo según la carga, en vez de pagar
permanentemente por el pico.

### 14.1 Aplicar el autoescalado

**Este paso no funciona si no ha hecho el 13.4.** No es una recomendación: el autoescalador
mide el consumo como un **porcentaje de las `requests`**, así que con las reservas de
fábrica —50m para el catálogo— el umbral del 70 % está en 35m, y usted acaba de medir que
el pico real ronda los 19m. El autoescalador no subiría **nunca**, y no habría forma de
saber si está mal configurado o es que no hace falta escalar. Compruebe que la reserva
ajustada está puesta:

```bash
kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}'
```

```text
20m
```

Si le devuelve `50m`, vuelva al [paso 13.4](#134-ajustar-con-el-dato) antes de seguir.

> **Esto es lo que significa «autoescalar sobre `requests` inventadas es automatizar una
> decisión equivocada».** No es que escale mal: es que el umbral deja de tener relación con
> la realidad del servicio. Una reserva demasiado alta vuelve el autoescalador sordo; una
> demasiado baja lo vuelve histérico. **El paso 13 no es un preámbulo del 14, es su
> requisito.**

```bash
kubectl apply -f k8s\05-autoescalado.yaml
```

```text
horizontalpodautoscaler.autoscaling/catalogo created
```

```bash
kubectl get hpa
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get hpa
NAME       REFERENCE             TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
catalogo   Deployment/catalogo   3%/70%         2         6         3          25s
```

> **Si `TARGETS` dice `<unknown>/70%`**, falta `metrics-server`: vuelva al paso 13.1. El
> autoescalador no es que funcione mal, es que no tiene de dónde leer la carga y no escalará
> nunca.

Fíjese en que el objetivo es **un porcentaje de las `requests`**, no del límite ni de la
máquina. Con `requests: cpu: 20m` y objetivo 70 %, actúa cuando el consumo medio de las
réplicas pasa de **14m** —y el pico que midió en el paso 13 era de 19m, así que hay margen
para que se dispare—. Con las reservas de fábrica, 50m, el umbral habría estado en 35m y no
se habría disparado jamás.

### 14.2 Verlo subir

**`medir.ps1` no sirve para esto, y la razón es el corazón del paso.** Ese guion lanza un
cliente que hace peticiones en fila, una detrás de otra: produce un **pico** de carga. El
autoescalador está configurado con `stabilizationWindowSeconds: 30` al subir, lo que
significa que toma la recomendación **más baja** de los últimos treinta segundos. Un 80 %
seguido de un 26 % no le convence, y hace bien: **escalar por un instante de tráfico es
como comprar un autobús porque un día hubo cola.**

Para disparar el autoescalador hace falta una **meseta**, no un pico: varios clientes a la
vez, sostenidos durante minutos. Para eso está `cargar.ps1`:

```bash
.\cargar.ps1
```

Son cuatro minutos de seis clientes simultáneos contra `/api/productos` —la ruta que atiende
el catálogo, que es el Deployment que el autoescalador vigila— y luego **hasta ocho minutos**
de observación, porque el descenso es la otra mitad de la lección. El guion imprime una línea
cada veinte segundos:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> .\cargar.ps1
==> 6 clientes en paralelo durante 240 segundos
    destino: http://puerta:8080/api/productos (lo que vigila el autoescalador)

HORA      TARGETS      MIN  MAX  REPLICAS
--------  -----------  ---  ---  --------
23:09:12  5%/70%       2    6    3
23:09:33  5%/70%       2    6    3
23:09:53  197%/70%     2    6    3
23:10:13  402%/70%     2    6    4
23:10:33  417%/70%     2    6    4
23:10:53  312%/70%     2    6    6
23:11:14  209%/70%     2    6    6
23:11:34  188%/70%     2    6    6
23:12:15  188%/70%     2    6    6
23:12:55  192%/70%     2    6    6
23:13:15  192%/70%     2    6    6
--- carga terminada; se vigila el descenso durante 8 minutos ---
23:13:56  95%/70%      2    6    6
23:14:16  5%/70%       2    6    6
23:16:17  5%/70%       2    6    6
23:18:38  5%/70%       2    6    6
23:19:18  5%/70%       2    6    2
```

**Léalo de arriba abajo, que cada línea dice algo distinto:**

1. Reposo al 5 %, con las 3 réplicas de partida.
2. Llega la carga: **197 %**. Y las réplicas **siguen en 3**.
3. Veinte segundos después, y no antes, pasa a 4. Esa demora es la ventana de
   estabilización: el autoescalador esperó a confirmar que la carga no era un suspiro.
4. Sube a 6 y **ahí se queda**, aunque el porcentaje siga por encima del objetivo. Ha
   llegado a `maxReplicas`. Eso no es un fallo; es el techo que usted puso, y de eso trata
   el apartado 14.4.
5. Con seis repartiéndose el trabajo, el porcentaje **baja solo** de 417 % a 188 %. El
   sistema se corrigió sin que nadie interviniera. Que no llegue al 70 % significa que la
   carga era mayor de lo que seis réplicas pueden absorber cómodamente.
6. Termina la carga, el consumo cae al 5 %… **y las réplicas no bajan.** Pasan casi **seis
   minutos** antes de volver a 2.

> **Los 402 % merecen un comentario, porque no son un error.** El objetivo del 70 % no es un
> tope: es el punto a partir del cual hay que reaccionar. El autoescalador no puede impedir
> que la carga suba, solo puede añadir réplicas, y añadirlas lleva tiempo —arrancar un pod,
> pasar su sonda, entrar en el reparto—. Durante esos segundos el sistema **está por encima
> del objetivo y no hay nada que hacer al respecto**. Si esa ventana le parece inaceptable
> para su proyecto, la respuesta no es bajar el umbral hasta el absurdo: es tener réplicas
> de más esperando, y pagar por ellas. **El autoescalado no elimina el compromiso entre
> costo y capacidad de respuesta; lo hace explícito y ajustable.**
>
> **Y si a usted le sale un 402 % donde aquí sale uno, también está bien.** Seis clientes
> contra tres réplicas satura mucho o poco según la máquina. Para una curva más gradual,
> que se ve mejor: `.\cargar.ps1 240 2`.

> **Si en su ejecución nunca pasa del 70 %**, su equipo es más rápido que el de esta prueba
> y seis clientes no bastan para saturar tres réplicas. Suba el número:
> `.\cargar.ps1 240 12`. Que haga falta ajustar la carga a la máquina no es un defecto del
> laboratorio: **es la primera lección de cualquier prueba de carga.** Un número de clientes
> no significa nada por sí solo; significa algo en relación con lo que hay enfrente.

### 14.3 Sube rápido y baja despacio, a propósito

Al subir espera **30 segundos**; al bajar, **300**. No es un valor arbitrario: **equivocarse
al subir y equivocarse al bajar no cuestan lo mismo.** Llegar tarde se paga con usuarios
afectados; retirar una réplica de más se paga con otra subida inmediata, y arrancar un
contenedor cuesta —descargar si no está, iniciar el proceso, pasar la sonda de disponibilidad—.

Sin esa espera, un tráfico irregular produce **oscilación**: sube a seis, baja a dos, sube a
seis. El sistema gasta más en reaccionar que en trabajar.

> **Avise de esto antes de probarlo:** al detener la carga hay que esperar **entre cinco y
> ocho minutos** a que bajen las réplicas. No está trabado.
>
> Los cinco minutos de `stabilizationWindowSeconds` no se cuentan desde que usted detuvo la
> carga, sino **desde la última lectura alta**; y `metrics-server` tarda hasta quince
> segundos más en publicar la primera lectura baja. Por eso `cargar.ps1` observa hasta
> ocho minutos: con cinco, el guion se rendía justo antes de que ocurriera lo interesante.
> Si al terminar sigue viendo seis réplicas, no es un fallo: repita
> `kubectl get hpa catalogo` un par de minutos más.

### 14.4 `maxReplicas` es el techo del gasto

Mire el manifiesto: `maxReplicas: 6`. **No es un detalle de configuración: es el presupuesto
del servicio expresado en contenedores.**

Un autoescalador sin techo convierte tres situaciones distintas en la misma factura:

| Situación | Qué pasa sin techo |
|---|---|
| Una campaña inesperada multiplica el tráfico por veinte | El sistema escala por veinte y la factura también |
| Un ataque de saturación | El servicio **no** se cae: escala y sigue respondiendo. El daño ya no es la caída, es el gasto |
| Un reintento sin límite entre dos servicios | El autoescalado **alimenta** el bucle en vez de frenarlo |

Al llegar al tope el sistema se degrada de forma visible y acotada —una mala tarde con un
límite conocido— frente a una factura sin límite que nadie vio venir. Entre las dos se elige
la primera a propósito.

> El tercer caso enlaza con el paso 9: los reintentos con límite y la clave de idempotencia
> son lo que impide que el autoescalado amplifique un bucle. Aquí se ve por qué eran
> necesarios y no opcionales.

---

## Paso 15 — Secretos fuera de la imagen

### 15.1 Lo que un `Secret` protege, y lo que no

El sistema ya tiene uno: `desplegar.ps1` aplicó `k8s\00-secreto.yaml` en el paso 2, y de ahí
sale el token que ha estado usando para borrar pedidos.

```bash
kubectl get secret credenciales
```

```text
NAME            TYPE     DATA   AGE
credenciales    Opaque   1      38m
```

Ahora compruebe algo incómodo:

```bash
kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}'
```

```text
dG9rZW4tZGUtcHJhY3RpY2EtY2FtYmllbG8tZW4tc3UtcHJveWVjdG8=
```

Eso no está cifrado: está **codificado en base64**, que es una forma de representar datos,
no de protegerlos. Deshágalo:

```bash
kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}' | ForEach-Object { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($_)) }
```

```text
token-de-practica-cambielo-en-su-proyecto
```

> En macOS o Linux: `kubectl get secret credenciales -o jsonpath='{.data.TOKEN_ADMIN}' | base64 -d`.

**El nombre del objeto es el problema.** Se llama «secreto», así que todo el mundo asume que
está protegido. Lo que sí aporta: no aparece en `kubectl describe pod` ni en los registros,
se puede restringir con permisos distintos a los del ConfigMap, y se monta en memoria. Lo
que no aporta: confidencialidad frente a quien pueda leer el namespace.

Las tres alternativas reales están comentadas dentro de `k8s\00-secreto.yaml`, y la pregunta
19 del paso 20 le pide elegir una y justificarla.

### 15.2 La protección, en funcionamiento

Intente borrar los pedidos **sin** la cabecera:

```bash
curl.exe -i -X DELETE http://localhost:30080/api/pedidos
```

```text
HTTP/1.1 401 Unauthorized
{
  "error": "se requiere autorizacion",
  "como": "cabecera Authorization: Bearer <token>"
}
```

**401 y no 403**, y la distinción importa en el informe: 401 significa «no se ha
acreditado»; 403, «se acreditó, pero no tiene permiso». Aquí es lo primero.

Con un token equivocado, lo mismo:

```bash
curl.exe -i -X DELETE -H "Authorization: Bearer token-inventado" http://localhost:30080/api/pedidos
```

```text
HTTP/1.1 401 Unauthorized
{
  "error": "se requiere autorizacion",
  "como": "cabecera Authorization: Bearer <token>"
}
```

### 15.3 Fallar cerrado

Dos cosas distintas protegen esta operación, y se ven por separado. La primera no está en
su código.

**Capa 1: Kubernetes se niega a arrancar lo que no puede configurar.**

Quite el Secret y reinicie el servicio:

```bash
kubectl delete secret credenciales
```

```text
secret "credenciales" deleted from default namespace
```

```bash
kubectl rollout restart deployment/pedidos
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
deployment.apps/pedidos restarted
Waiting for deployment "pedidos" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "pedidos" rollout to finish: 1 out of 2 new replicas have been updated...
error: timed out waiting for the condition
```

**`error: timed out` es el resultado correcto, no un fallo del laboratorio.** Mire qué pasó:

```bash
kubectl get pods -l app=pedidos
```

```text
NAME                       READY   STATUS                       RESTARTS   AGE
pedidos-6f4b9c8d7-k2mzq    0/1     CreateContainerConfigError   0          2m
pedidos-7d9f5b4c2-8xvlt    1/1     Running                      0          34m
pedidos-7d9f5b4c2-r6nwp    1/1     Running                      0          34m
```

Y el motivo exacto. No lo busque en `kubectl describe`, que redacta el mensaje dentro de la
sección *Events* y no siempre con las mismas palabras; pídaselo al propio objeto, que lo
guarda en un campo fijo:

```bash
kubectl get pods -l app=pedidos -o jsonpath='{.items[*].status.containerStatuses[*].state.waiting.message}'
```

```text
secret "credenciales" not found
```

Solo el pod averiado está *esperando* por algo, así que solo él escribe ahí. Los dos que
funcionan no tienen `state.waiting` y no aportan nada a la línea.

El manifiesto pide `TOKEN_ADMIN` de un Secret que ya no existe. Kubernetes **no inventa un
valor vacío ni arranca el contenedor a medias**: lo deja en `CreateContainerConfigError` y,
como el pod nuevo nunca está listo, **no retira los dos viejos**. Por eso, si prueba el
borrado ahora:

```bash
curl.exe -i -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
```

```text
HTTP/1.1 200 OK
{
  "instancia": "pedidos-7d9f5b4c2-8xvlt",
  "borrados": 3
}
```

**200, no 503**, y está bien que así sea: quien respondió fue un pod viejo, que sí recibió
el token cuando arrancó. Esta es la red de seguridad que más veces lo salva en la vida
real: **un despliegue mal configurado no tumba el servicio, se queda a mitad de camino y se
lo dice.** La versión rota nunca llega a recibir tráfico.

> **Anótelo para el informe.** Es la diferencia entre «se cayó producción por un Secret
> faltante» y «el despliegue no avanzó y seguimos sirviendo la versión anterior». La misma
> equivocación, dos desenlaces, y lo que los separa es una propiedad de la plataforma que
> usted no tuvo que programar.

**Capa 2: el código también se inclina a negar.**

Para ver esta segunda capa hay que conseguir que el contenedor **sí** arranque, pero con el
token vacío. Reemplace el Secret por uno cuyo valor no tiene contenido:

```bash
kubectl create secret generic credenciales --from-literal=TOKEN_ADMIN= --dry-run=client -o yaml | kubectl apply -f -
```

```text
secret/credenciales configured
```

```bash
kubectl rollout restart deployment/pedidos
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
deployment.apps/pedidos restarted
deployment "pedidos" successfully rolled out
```

Ahora el Secret existe, el contenedor arranca y `TOKEN_ADMIN` llega vacío. Pruebe la
operación **con el token correcto**:

```bash
curl.exe -i -X DELETE -H "Authorization: Bearer token-de-practica-cambielo-en-su-proyecto" http://localhost:30080/api/pedidos
```

```text
HTTP/1.1 503 Service Unavailable
{
  "error": "operacion administrativa no configurada",
  "detalle": "falta el Secret con TOKEN_ADMIN"
}
```

**Sin configuración, la operación no existe.** Son tres líneas en `app.py`:

```python
if not TOKEN_ADMIN:
    self._responder(503, {
        "error": "operacion administrativa no configurada",
        "detalle": "falta el Secret con TOKEN_ADMIN",
    }, correlacion)
    return
```

Está en `pedidos/app.py`, línea 341, y es lo primero que hace `do_DELETE`: antes de mirar
la cabecera, antes de tocar la lista de pedidos.

La alternativa —dejar pasar porque falta el Secret— convertiría un despiste de despliegue
en una puerta abierta, y nadie se enteraría: el servicio respondería 200 a todo el mundo y
los registros se verían normales.

> **Las dos capas no son redundantes, cubren casos distintos.** La capa 1 actúa cuando falta
> el Secret entero; la capa 2, cuando el Secret existe pero su contenido está vacío, o
> cuando alguien marca la referencia como `optional: true` para que el pod arranque igual.
> Ninguna de las dos cubre lo que cubre la otra. **En el informe, al describir seguridad, no
> basta con nombrar el mecanismo: hay que decir qué equivocación concreta ataja.**

> **Fallar cerrado es un principio, no una línea de código.** Cuando las dos equivocaciones
> posibles tienen costos distintos, el sistema se inclina a propósito hacia la barata: negar
> de más cuesta una queja; permitir de más cuesta una brecha. Es el mismo razonamiento del
> paso 14.3, donde el autoescalado sube rápido y baja despacio.
>
> **Y el matiz honesto:** no todo falla cerrado. Si el catálogo no responde, mostrar precios
> de hace diez minutos es mejor que no mostrar nada, y eso es fallar abierto a propósito. La
> regla aplica donde hay algo que proteger.

Restaure el Secret verdadero antes de seguir:

```bash
kubectl apply -f k8s\00-secreto.yaml
kubectl rollout restart deployment/pedidos
kubectl rollout status deployment/pedidos --timeout=120s
```

```text
secret/credenciales configured
deployment.apps/pedidos restarted
deployment "pedidos" successfully rolled out
```

Compruebe que volvió a su sitio: sin cabecera debe dar **401** y con el token bueno, **200**.

---

## Paso 16 — El contenedor restringido

Los manifiestos ya traen el endurecimiento aplicado. Este paso es para **verlo, comprobarlo
y poder explicarlo**, que es lo que pide el apartado de seguridad del informe.

### 16.1 Las cuatro decisiones

Abra `k8s\02-catalogo.yaml` y busque los dos bloques `securityContext`. Son cuatro
decisiones, cada una de una línea:

| Decisión | Qué cierra |
|---|---|
| `runAsNonRoot` + `runAsUser: 1000` | Si alguien ejecuta código dentro, lo hace como un usuario cualquiera, no como administrador |
| `readOnlyRootFilesystem: true` | Un servicio que no necesita escribir, no puede. Un intruso no deja nada |
| `allowPrivilegeEscalation: false` | Cierra la vía por la que un proceso obtiene más permisos de los que arrancó teniendo |
| `capabilities: drop: ["ALL"]` | Quita las ~40 piezas de privilegio del núcleo. Un servicio HTTP en un puerto alto no necesita ninguna |

**Ninguna evita por sí sola una intrusión.** Lo que hacen es reducir lo que un intruso puede
hacer una vez dentro. Eso es defensa en profundidad, y es un cambio de mentalidad, no una
configuración.

### 16.2 Comprobar que no corre como `root`

```bash
kubectl exec deployment/catalogo -- id
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl exec deployment/catalogo -- id
uid=1000(appuser) gid=1000(appuser) groups=1000(appuser)
```

`uid=1000`, no `uid=0`. Esa única línea es una evidencia válida para el informe.

### 16.3 Comprobar el sistema de archivos de solo lectura

```bash
kubectl exec deployment/catalogo -- touch /prueba.txt
```

```text
touch: cannot touch '/prueba.txt': Read-only file system
command terminated with exit code 1
```

**El error es el resultado correcto.** Guarde esa captura.

> **Si en lugar de `Read-only file system` le sale `Permission denied`**, el endurecimiento
> no está aplicado: lo que le impidió escribir fue el permiso del directorio, porque el
> proceso no es `root`, no el sistema de archivos de solo lectura. Casi siempre significa que
> está desplegando manifiestos de una copia antigua de la carpeta. Compruébelo con
> `kubectl get deployment catalogo -o jsonpath='{.spec.template.spec.containers[0].securityContext}'`:
> si sale vacío, vuelva a aplicar los manifiestos de `k8s`. **Las dos negativas se parecen y
> no son lo mismo**, y distinguirlas es parte de saber leer un error.

### 16.4 La excepción documentada: la puerta

Mire ahora `k8s\04-puerta.yaml`. nginx **no** corre con `runAsNonRoot`, y el manifiesto
explica por qué: la imagen oficial necesita arrancar como `root` para preparar sus
directorios antes de ceder los procesos obreros al usuario `nginx`.

Lo que sí se le aplicó es el sistema de archivos de solo lectura, con **dos volúmenes
temporales** en los únicos directorios que necesita escribir:

```bash
kubectl get deployment puerta -o jsonpath='{.spec.template.spec.containers[0].volumeMounts}'
```

```text
[{"mountPath":"/var/cache/nginx","name":"cache"},{"mountPath":"/var/run","name":"ejecucion"}]
```

### 16.5 Tres capacidades devueltas, y por qué exactamente tres

Mire ahora el bloque `capabilities` de ese mismo archivo. Dice `drop: ["ALL"]`, como los
otros tres servicios, y después **devuelve tres**:

```bash
kubectl get deployment puerta -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities}'
```

```text
{"add":["CHOWN","SETUID","SETGID"],"drop":["ALL"]}
```

Las dos decisiones del apartado anterior **se estorban entre sí**, y de ahí salen estas tres:

| Capacidad | Para qué | Si falta |
|---|---|---|
| `CHOWN` | El volumen vacío borra los directorios temporales que traía la imagen. nginx los recrea y le cambia el dueño al usuario sin privilegios | `[emerg] chown("/var/cache/nginx/client_temp", 101) failed` |
| `SETGID` | Bajar los procesos obreros al grupo `nginx` | `[emerg] setgid(101) failed` |
| `SETUID` | Bajar los procesos obreros al usuario `nginx` | `[emerg] setuid(101) failed` |

Quitando cualquiera de las tres, el pod entra en `CrashLoopBackOff`. **Y no sobra ninguna
cuarta**: `DAC_OVERRIDE`, que parecería necesaria para escribir en directorios ajenos, no
hace falta.

> **Fíjese en la paradoja de las dos últimas.** `SETUID` y `SETGID` suenan a privilegio, y de
> hecho lo son. Pero aquí son **la capacidad de dejar de ser root**: sin ellas, el proceso
> maestro no puede degradar a sus obreros y los que atienden el tráfico se quedarían con
> todos los permisos. Quitar esa capacidad no endurece el contenedor: lo ablanda. Es el
> ejemplo más claro de que la seguridad no se mide contando restricciones.

> **Aquí es donde la seguridad estorba, y donde se decide si se aplica el principio o se
> abandona.** Lo fácil, cuando el pod no arranca, es quitar el bloque entero —el `drop`, el
> solo lectura, todo— porque «nginx no funciona con eso». Eso cambia una necesidad de tres
> capacidades por la devolución de las cuarenta. La alternativa es la de este manifiesto:
> **se acota, se documenta y se justifica línea por línea.** Una excepción sin explicación
> escrita es indistinguible de un descuido para quien lea el manifiesto dentro de seis meses.
>
> Lo correcto en producción sería `nginxinc/nginx-unprivileged`, una variante oficial
> preparada para correr sin root, que no necesitaría ninguna de las tres. No se usa aquí para
> no introducir una imagen más, y **decir eso en el informe vale más que ocultarlo**.

---

## Paso 17 — Estimar el costo

Abra [`costos.md`](laboratorio-03/costos.md) y rellénelo. **Es un entregable, no un anexo
opcional:** el enunciado pide analizar «el consumo de infraestructura, la seguridad, los
costos y las posibilidades de optimización» y proponer **acciones concretas**.

El documento le pide, en este orden:

1. **Datos medidos** (§2) — las dos tablas del paso 13, con la fecha y el contexto del clúster.
2. **El hueco entre lo reservado y lo usado** (§2.2) — el porcentaje aprovechado.
3. **Comportamiento bajo carga** (§2.3) — siete números que ya midió en los pasos 7, 8 y 9.
4. **Estimación** (§3) — precios de la calculadora oficial de un proveedor, con la fecha de
   consulta y el enlace.
5. **Tres reducciones concretas** (§4) — la primera ya está redactada; las otras dos las
   elige usted, con su efecto, su contrapartida y cómo se verifica.

> **Lo que distingue un trabajo de maestría en este apartado** es la columna «qué se
> arriesga». Proponer ahorrar sin decir qué se pierde no es análisis: es una lista de deseos.
> Cada reducción tiene una contrapartida, y nombrarla es lo que demuestra criterio.

---

## Paso 18 — Sacar el sistema de su portátil

Este es el paso que satisface el requisito de **despliegue en un entorno cloud** de la
Actividad 6. Léalo entero antes de empezar, porque lo primero que hay que entender es qué se
evalúa.

> **No hace falta una cuenta de pago ni un nivel gratuito de ningún proveedor para obtener
> la nota completa.** Lo que se evalúa es que el despliegue sea **declarativo y
> reproducible**: que los mismos manifiestos levanten el sistema en cualquier clúster
> conforme, en una máquina que no es la de desarrollo. Que ese clúster esté en el portátil
> de un compañero o en un centro de datos no cambia esa propiedad.

### 18.1 Elija una de las tres

| Opción | Qué es | Cómo |
|---|---|---|
| **Entre compañeros** | Un integrante despliega en el clúster de otro | Pásele la carpeta `laboratorio-03` completa y que ejecute `.\construir.ps1` y `.\desplegar.ps1`. **Si funciona sin tocar nada, los manifiestos son portables** |
| **Un clúster limpio** | Borrar el clúster local y recrearlo | Docker Desktop → Settings → Kubernetes → **Reset Kubernetes Cluster**, y después desplegar otra vez |
| **Un segundo contexto** | Dos clústeres a la vez, para ver la portabilidad | `minikube start -p nube` y `kubectl config use-context nube` |

**La primera es la mejor** y conviene empujarla: cuando un compañero despliega los
manifiestos de otro en su propio clúster, aparecen todas las dependencias ocultas que nadie
había notado —una imagen que solo existe en la máquina del autor, un valor escrito a mano—.
Es la prueba de portabilidad real, y es gratis.

### 18.2 La evidencia que vale

Dos capturas. Primero, que está en un clúster que no es el suyo habitual:

```bash
kubectl config current-context
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl config current-context
nube
```

```bash
kubectl get pods
```

```text
NAME                        READY   STATUS    RESTARTS   AGE
catalogo-78777555c6-h4mnp    1/1     Running   0          54s
catalogo-78777555c6-k9wzt    1/1     Running   0          54s
catalogo-78777555c6-v2rbd    1/1     Running   0          54s
contador-66674b5668-n4zgg    1/1     Running   0          57s
pedidos-8578c56949-8qsrc     1/1     Running   0          51s
pedidos-8578c56949-l8sqs     1/1     Running   0          51s
puerta-59bcd96844-7dj4x      1/1     Running   0          47s
```

Y segundo, una petición funcionando contra él:

```bash
curl.exe http://localhost:30080/api/productos
```

```text
{
  "instancia": "catalogo-78777555c6-k9wzt",
  "productos": [
    {
      "id": 1,
      "nombre": "Teclado mecánico",
      "precio": 249000
    },
    {
      "id": 2,
      "nombre": "Monitor 27 pulgadas",
      "precio": 1150000
    },
    {
      "id": 3,
      "nombre": "Audífonos con cancelación de ruido",
      "precio": 680000
    }
  ]
}
```

> **Lo que NO se acepta** es un despliegue hecho a mano, contenedor por contenedor, con
> `docker run` en un servidor remoto. Eso no es reproducible: es una máquina que alguien
> configuró y nadie puede recrear. La propiedad que se evalúa es precisamente la contraria.

### 18.3 Opcional: una nube de verdad

Si dispone de cuenta con saldo o nivel gratuito, el despliegue es **el mismo**: cambian solo
dos cosas —publicar las imágenes en un registro accesible desde el clúster, y exponer la
puerta con `type: LoadBalancer` en lugar de `NodePort`—. **No otorga puntos adicionales**, y
quien lo haga asume la responsabilidad de apagar lo que cree: un clúster olvidado en una
nube de pago genera cobro aunque nadie lo use.

### 18.4 El diagrama para el informe

El enunciado pide un diagrama de los microservicios y sus mecanismos de comunicación. Este
es el del sistema **tal como queda al terminar el paso 18**, y es el que va en el informe:

```mermaid
flowchart TB
    U["Cliente<br/>curl · navegador"]
    subgraph CL["Clúster de Kubernetes"]
        direction TB
        P["<b>puerta</b> · nginx<br/>Service NodePort 30080<br/>1 réplica"]
        C["<b>catalogo</b> · Python<br/>Service ClusterIP<br/>2-6 réplicas · autoescalado"]
        D["<b>pedidos</b> · Python<br/>Service ClusterIP<br/>2 réplicas"]
        N["<b>contador</b> · Python<br/>Service ClusterIP<br/>1 réplica · dueño del estado"]
        CM[("ConfigMap<br/>ajustes")]
        SE[("Secret<br/>credenciales")]
    end
    U -->|"HTTP · única entrada"| P
    P -->|"/api/productos<br/>/api/visitas"| C
    P -->|"/api/pedidos"| D
    C -->|"HTTP interno<br/>espera 2 s"| N
    D -->|"HTTP interno<br/>espera 2 s · reintentos"| C
    CM -.->|"variables de entorno"| C
    CM -.->|"variables de entorno"| D
    SE -.->|"TOKEN_ADMIN"| D
```

**Lo que el diagrama tiene que dejar ver, y conviene decirlo en el pie de figura:**

- Una sola entrada. Los tres servicios internos son `ClusterIP` y **no son alcanzables desde
  fuera**: la frontera la impone el tipo de Service, no un cortafuegos.
- El contador es **el único dueño** del estado compartido. Esa decisión es la que arregló el
  defecto de la Semana 2.
- La configuración no está en las imágenes: viene de un ConfigMap y de un Secret.
- Las flechas internas llevan **tiempo de espera**, y una de ellas reintentos. Son las
  decisiones de resiliencia de los pasos 8 y 9.

---

## Paso 19 — Limpieza

> **Este paso es el final del laboratorio completo, no el final de la Semana 6.** Si acaba de
> terminar el paso 12, **no limpie nada**: la Semana 7 continúa sobre este mismo sistema y
> volver a construirlo cuesta varios minutos. Deje los pods corriendo y vuelva aquí al
> terminar el paso 20.

Desde su carpeta de trabajo:

```bash
kubectl delete -f k8s\
```

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl delete -f k8s\
configmap "ajustes" deleted from default namespace
secret "credenciales" deleted from default namespace
deployment.apps "contador" deleted from default namespace
service "contador" deleted from default namespace
deployment.apps "catalogo" deleted from default namespace
service "catalogo" deleted from default namespace
deployment.apps "pedidos" deleted from default namespace
service "pedidos" deleted from default namespace
deployment.apps "puerta" deleted from default namespace
service "puerta" deleted from default namespace
horizontalpodautoscaler.autoscaling "catalogo" deleted from default namespace
```

Once líneas: los once objetos de los siete archivos de `k8s\`.

> **Si le salen diez y una línea roja al final, no se asuste.** Significa que uno de los
> once ya no estaba — porque lo borró a mano en una prueba anterior, por ejemplo el Secret
> del paso 15.3. `kubectl` no se calla ese hueco:
>
> ```text
> Error from server (NotFound): error when deleting "k8s\00-secreto.yaml": secrets "credenciales" not found
> ```
>
> Fíjese **dónde** aparece: al final, después de los diez borrados que sí hizo. `kubectl`
> procesa los archivos en orden alfabético, pero **junta los errores y los imprime al
> terminar**, para que el fallo de un archivo no esconda el trabajo de los demás. Es la
> misma idea de la que vive todo este laboratorio: una operación sobre varios objetos
> informa de lo que hizo *y* de lo que no pudo hacer, en vez de pararse en seco en el
> primer tropiezo.

Compruebe que no queda nada:

```bash
kubectl get pods,services,configmap,secret,hpa
```

Tienen que quedar **solo** dos cosas, y las dos son del propio clúster: el Service
`kubernetes` y el ConfigMap `kube-root-ca.crt`. No se tocan.

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl get pods,services,configmap,secret,hpa
NAME                 TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
service/kubernetes   ClusterIP   10.96.0.1    <none>        443/TCP   14d

NAME                         DATA   AGE
configmap/kube-root-ca.crt   1      14d
```

### Empezar de cero a mitad del laboratorio

Otra cosa es querer **reiniciar** sin haber terminado: lleva media hora probando, algo quedó
raro y ya no distingue qué síntoma viene de qué intento. Pasa, y no es un fracaso: es la
situación normal cuando se experimenta sobre un sistema con estado.

El problema de `kubectl delete -f k8s\` para eso es que **solo borra lo que está en esos
archivos**. Un Secret que usted creó a mano en el paso 15.3, o el Service del Laboratorio 02
ocupando el puerto 30080, sobreviven y siguen causando síntomas. Para esos casos hay un
guion:

```bash
.\reiniciar.ps1
```

Borra el autoescalado, los cuatro servicios, la configuración, las credenciales **y** los
restos del Laboratorio 02; espera a que los pods desaparezcan de verdad; y vuelve a
desplegar. Para dejarlo limpio sin desplegar:

```bash
.\reiniciar.ps1 -SoloLimpiar
```

```text
=== 1. Se retira el autoescalado (paso 14) ===
  horizontalpodautoscaler.autoscaling "catalogo" deleted from default namespace

=== 2. Se retiran los cuatro servicios ===
  deployment.apps "puerta" deleted from default namespace
  service "puerta" deleted from default namespace
  deployment.apps "pedidos" deleted from default namespace
  service "pedidos" deleted from default namespace
  deployment.apps "catalogo" deleted from default namespace
  service "catalogo" deleted from default namespace
  deployment.apps "contador" deleted from default namespace
  service "contador" deleted from default namespace

=== 3. Se retiran la configuracion y las credenciales ===
  configmap "ajustes" deleted from default namespace
  secret "credenciales" deleted from default namespace

=== 4. Restos del Laboratorio 02 ===
  (no estaba) deployment servicio-catalogo
  (no estaba) service servicio-catalogo

Esperando a que desaparezcan los pods...
  quedan 7
  quedan 4

Clúster limpio: no queda ningún pod.
Para volver a desplegar: .\desplegar.ps1
```

`(no estaba)` **no es un error**: significa que ese objeto no existía, que es lo normal si
nunca hizo el Laboratorio 02 o si ya lo limpió. El guion está escrito para que borrar algo
inexistente sea un caso previsto y no aborte nada.

> **Lo que `reiniciar.ps1` no toca, a propósito.** Las imágenes de Docker se quedan:
> reconstruirlas tarda minutos y casi nunca es lo que está roto. Y `metrics-server` también
> se queda, porque es infraestructura del clúster, no del laboratorio; si lo borrara, el
> paso 13 habría que rehacerlo entero cada vez. **Reiniciar bien es borrar lo justo**: de
> más, y se pierde tiempo reconstruyendo lo que funcionaba; de menos, y el síntoma
> sobrevive al reinicio y uno acaba desconfiando del método.

Si aun así quedara algo raro —y esto es el último recurso—, Docker Desktop tiene
**Settings → Kubernetes → Reset Kubernetes Cluster**, que borra el clúster entero y lo
vuelve a crear. Tarda varios minutos y obliga a reinstalar `metrics-server`, así que es para
cuando ya no se entiende nada.

**No apague Kubernetes en Docker Desktop** si piensa volver mañana: encenderlo otra vez
tarda más que dejarlo corriendo, y en reposo apenas consume.

---

## Paso 20 — Análisis

Responda por escrito. Estas respuestas son el cuerpo argumentativo del informe de la
**Actividad 6** y la base del **Cuestionario 3**.

### Sobre el estado y el arreglo

1. En el paso 4, las tres réplicas del catálogo informaron el mismo número de visitas.
   Explique el mecanismo. ¿Por qué no bastaba con Kubernetes para lograrlo?

2. El contador tiene **una** réplica. Argumente por qué no se puede escalar a dos, y qué
   consecuencia tiene eso para la disponibilidad del sistema. Añada la segunda mitad del
   problema, la del paso 4.4: su número vive en memoria y un reinicio lo borra. **Las dos
   limitaciones tienen la misma raíz y el mismo arreglo.** Nómbrelo, diga qué añade en
   costo y en complejidad, y defienda si para *este* dato concreto vale la pena.

3. El paso 4.5 mostró que el catálogo «ganó corrección y perdió autonomía». Explique el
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
    Incluya el que aparece en el `DELETE`, que respondió `200` a un borrado que solo alcanzó
    a una réplica. **Argumente por qué ese es más grave que la lectura incompleta**, aunque
    la causa sea la misma, y qué le exige eso a la respuesta de una operación destructiva.

13. La puerta tiene **una sola réplica**. Explique por qué eso convierte al sistema entero en
    dependiente de un solo pod, y por qué el contador —que también tiene una— no se arregla
    de la misma manera.

### Sobre los recursos y el costo

14. Presente su tabla del paso 13.3 y explique el hueco entre lo reservado y lo usado. ¿Qué
    le cuesta a la organización ese hueco, y qué le costaría cerrarlo del todo?

15. Un contenedor murió con `OOMKilled` y otro simplemente se puso lento. Explique por qué el
    exceso de memoria mata al proceso y el exceso de CPU no, y qué señal hay que vigilar en
    cada caso.

16. El autoescalado del catálogo sube en 30 segundos y baja en 300. Justifique la asimetría
    con un argumento de costo y otro de disponibilidad, y diga qué pasaría si ambos fueran 30.

17. `maxReplicas: 6` es el techo del gasto. Describa un escenario en el que llegar a ese
    techo sea **preferible** a escalar sin límite, y uno en el que sea preferible subirlo.

18. De las tres reducciones de costo que propuso en `costos.md`, elija la que **no** haría en
    su caso empresarial y explique por qué la contrapartida no le compensa.

### Sobre la seguridad

19. El paso 15.1 mostró que un `Secret` de Kubernetes solo está codificado en base64.
    Explique entonces qué sí aporta frente a escribir el token en el código, y **elija una de
    las tres alternativas** comentadas en `k8s/00-secreto.yaml` justificando la elección con
    el tamaño y el contexto de su organización.

20. Sin el Secret, la operación de borrado devolvió 503 en vez de ejecutarse. Enuncie el
    principio que eso aplica y dé un ejemplo del laboratorio en el que el sistema hace lo
    contrario **a propósito**.

21. Los contenedores corren como `uid=1000` y no pueden escribir en su sistema de archivos.
    Ninguna de esas dos medidas evita una intrusión. Explique entonces qué aportan, usando el
    concepto de defensa en profundidad.

22. La puerta es la excepción documentada de los pasos 16.4 y 16.5. Describa las dos partes
    —los dos volúmenes y las tres capacidades devueltas—, por qué se acotó en lugar de quitar
    la restricción entera, y qué se habría hecho en producción.

23. `SETUID` y `SETGID` son capacidades de privilegio, y sin embargo quitárselas a la puerta
    haría que sus procesos obreros **conservaran** los permisos de `root`. Explique la
    paradoja y qué dice sobre medir la seguridad contando restricciones.

24. El despliegue usa `--kubelet-insecure-tls` (paso 13.1) y un token escrito en claro dentro
    de un manifiesto versionado. Las dos cosas son aceptables en un laboratorio e
    inaceptables en producción. **Reconózcalas explícitamente en el informe** y diga qué las
    sustituye.

**Conclusión (dos párrafos).** El primero: qué problema del Laboratorio 02 quedó resuelto y a
cambio de qué. El segundo: cuál es el siguiente riesgo que atendería en este sistema, con qué
dato de los que midió lo justifica, y qué no haría todavía.

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `No se puede cargar el archivo ... porque la ejecución de scripts está deshabilitada en este sistema` · `UnauthorizedAccess` | La directiva de ejecución de PowerShell, que por omisión no deja correr guiones `.ps1`. No le falta ningún permiso. | `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` en esa ventana, y vuelva a intentarlo. Ver [paso 1.0](#10-permitir-que-los-guiones-se-ejecuten-una-vez-por-ventana). |
| `error: the path "k8s/00-ajustes.yaml" does not exist` | No está en la carpeta de trabajo. | `cd` a la carpeta que contiene `contrato.yaml` y compruebe con `dir` o `ls`. |
| No encuentra la carpeta por ninguna parte | No clonó el repositorio o lo dejó en otro sitio. | Windows: `Get-ChildItem -Path $HOME -Recurse -Filter contrato.yaml \| Select-Object FullName`. Linux o macOS: `find ~ -name contrato.yaml`. |
| `failed to read dockerfile: open Dockerfile: no such file or directory` | Windows guardó el archivo como `Dockerfile.txt`. | Ejecute `.\construir.ps1`, que lo corrige solo. A mano: `Rename-Item contador\Dockerfile.txt Dockerfile`. |
| `curl : No es posible conectar...` con `InvokeWebRequestCommand` en el error | Está usando el alias `curl` de PowerShell, que es `Invoke-WebRequest`. | Escriba `curl.exe`. Con `-X POST` o `-H` el alias falla siempre. |
| El borrado del paso 15 devuelve **200 sin token** | El pod corre una imagen anterior al paso 15. Pasa si se reconstruyó sin cambiar la etiqueta, o si no se reconstruyó. | Compruébelo: `kubectl exec deployment/pedidos -- grep -c TOKEN_ADMIN /app/app.py` tiene que dar un número mayor que 0. Si da 0: `.\construir.ps1`, `kubectl apply -f k8s\03-pedidos.yaml` y `kubectl rollout restart deployment/pedidos`. |
| `ErrImagePull` / `ImagePullBackOff` en los pods | El clúster no encuentra las imágenes y las busca en Docker Hub, donde no existen. | Con Docker Desktop no debería pasar: compruebe con `docker images` que las cuatro están y que las etiquetas coinciden (`servicio-catalogo:2.0`, no `1.0`). En minikube o kind, [Apéndice A](#apéndice-a--otros-clústeres-minikube-y-kind). |
| `Service "puerta" is invalid: spec.ports[0].nodePort: Invalid value: 30080: provided port is already allocated` | El Service del Laboratorio 02 sigue ocupando ese puerto. | `kubectl delete service catalogo` y vuelva a aplicar `04-puerta.yaml`. |
| El pod `puerta` queda en `CrashLoopBackOff` | nginx resuelve los nombres de los servicios al arrancar. Si `catalogo` o `pedidos` no existen todavía, no arranca. | Aplique los manifiestos en orden (00, 01, 02, 03, 04). Si ya pasó: `kubectl rollout restart deployment/puerta`. |
| La puerta devuelve 502 aunque los pods estén `Running` | Borró y recreó un Service: su IP cambió y nginx tiene la vieja en caché. | `kubectl rollout restart deployment/puerta`. |
| La puerta responde pero un servicio concreto da 502 | El pod de ese servicio no está `Ready` todavía. | `kubectl get pods -l app=pedidos` y `kubectl describe pod <nombre>`, sección *Events*. |
| `curl: (7) Failed to connect to localhost port 30080` o un código `000` | No hay nada escuchando en ese puerto. Cuatro causas, en este orden: los pods no están `Running`; el Service `puerta` no existe; `kubectl` apunta a otro clúster; o **Docker Desktop no publica los NodePort en Windows**. | Pasos 3.2 y **3.3**. Si `kubectl get pods`, `kubectl get service puerta` y `kubectl config current-context` están bien pero `netstat -ano \| findstr :30080` no devuelve nada, es el cuarto caso: abra un túnel con `kubectl port-forward service/puerta 30080:8080` en otra ventana. |
| `curl: (6) Could not resolve host: puerta` | Copió un comando con `http://puerta:8080`. Ese nombre solo existe **dentro** del clúster. | Desde Windows la dirección es siempre `http://localhost:30080`. |
| `/api/visitas` devuelve 503 y no entiende por qué | El contador no está disponible, o está lento. | `kubectl get pods -l app=contador`, `kubectl logs -l app=contador`. Compruebe que `RETARDO_MS` sea 0: `kubectl set env deployment/contador RETARDO_MS=0`. |
| `The request is invalid: the server rejected our request due to an error in our request` al aplicar un parche | PowerShell retira las comillas dobles al pasar argumentos a un programa que no es suyo, así que `kubectl` recibe un JSON deformado. El mensaje no lo dice. | Nunca pegue JSON detrás de `-p=` en Windows. Use `--patch-file archivo.json`, como en el [paso 13.1](#paso-13--medir-el-consumo-real-y-ajustar-los-recursos). |
| `rollout status` termina en `error: timed out waiting for the condition` | El pod nuevo no arranca. Causa frecuente: pide un ConfigMap o un Secret que no existe. | `kubectl get pods -l app=<servicio>`: si dice `CreateContainerConfigError`, el motivo exacto lo da `kubectl get pods -l app=<servicio> -o jsonpath='{.items[*].status.containerStatuses[*].state.waiting.message}'`. Los pods viejos siguen sirviendo: el servicio no se cayó, el despliegue se quedó a medias. |
| Lleva varios intentos y ya no sabe qué síntoma viene de cuál | El clúster acumula objetos de todos los intentos: un HPA del paso 14, un Secret vacío de una prueba del 15.3, un Service del Laboratorio 02. | `.\reiniciar.ps1`, que borra todo eso y vuelve a desplegar. Ver [paso 19](#paso-19--limpieza). |
| El contador de visitas volvió a empezar en 0 o en 1 | El pod del contador se reinició. Su número vive en memoria y muere con el contenedor. **No es una avería.** | Nada que arreglar: ver [paso 4.4](#44-la-otra-cara-el-número-vuelve-a-cero). Si necesita que sobreviva, hace falta persistencia, que está fuera del alcance del laboratorio. |
| Apagó un servicio y la ruta que depende de él sigue devolviendo **200** | Midió antes de que el pod muriera. Kubernetes le concede hasta 30 segundos para terminar, y mientras tanto sigue atendiendo. | `kubectl wait --for=delete pod -l app=<servicio> --timeout=90s` antes de medir. Nunca una espera a ojo. |
| Tras `kubectl set env`, el servicio se comporta a veces de una forma y a veces de otra | `successfully rolled out` significa que el pod nuevo está listo, no que el viejo se haya ido. Durante unos segundos **conviven las dos versiones** y el Service reparte entre ambas. | `kubectl get pods -l app=<servicio>` hasta que quede **uno solo**. Ver [paso 8.1](#81-hacer-lento-el-contador-a-propósito). |
| Cambió el ConfigMap y no pasó nada | Un ConfigMap leído como variable de entorno se aplica al arrancar el contenedor, no en caliente. | `kubectl rollout restart deployment/catalogo` (o el que corresponda). |
| Los pods quedan en `Pending` | El nodo no tiene recursos para las `requests` declaradas. Siete pods piden más que tres. | `kubectl describe pod <nombre>` y leer *Events*. Baje `replicas` del catálogo a 2, o dé más memoria al clúster. |
| `kubectl logs -l app=catalogo` mezcla las tres réplicas | Es lo que hace `-l`: junta los registros de todos los pods con esa etiqueta. | Para una sola: `kubectl logs <nombre-del-pod>`. Para distinguirlas, use el identificador de correlación. |
| `400 Bad Request` al crear un pedido, quejándose del JSON | Escribió el cuerpo con comillas dobles por fuera y PowerShell se comió las de dentro. | Comillas **simples** por fuera y barra invertida dentro: `-d '{\"producto_id\":2}'`. Paso 5.1. |
| El pod `probador` del Apéndice B ya existe y no arranca otro | Quedó de un intento anterior que no se cerró con `exit`. | `kubectl delete pod probador --force` y vuelva a lanzarlo. |

---

## Comandos de referencia

| Acción | Comando |
|---|---|
| Ver los siete pods | `kubectl get pods -o wide` |
| Ver los cuatro servicios | `kubectl get services` |
| Ver a qué pods apunta un Service | `kubectl get endpointslices -l kubernetes.io/service-name=catalogo` |
| Llamar al sistema | `curl.exe http://localhost:30080/api/productos` |
| Entrar al clúster con una terminal (Apéndice B) | `kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh` |
| Registros de un servicio completo | `kubectl logs -l app=pedidos --tail=50` |
| Seguir registros en vivo | `kubectl logs -l app=catalogo -f` |
| Rastrear una petición | `kubectl logs -l app=catalogo \| Select-String <identificador>` |
| Cambiar un ajuste de un servicio | `kubectl set env deployment/pedidos REINTENTOS=2` · en Windows **no** use `kubectl patch` con el JSON pegado detrás de `-p=` |
| Aplicar el cambio de ajuste | `kubectl rollout restart deployment/catalogo` |
| Cambiar una variable de entorno | `kubectl set env deployment/contador RETARDO_MS=9000` |
| Tumbar un servicio a propósito | `kubectl scale deployment contador --replicas=0` |
| Volver a levantarlo | `kubectl scale deployment contador --replicas=1` |
| Esperar a que un cambio termine | `kubectl rollout status deployment/catalogo` |
| Por qué un pod no arranca | `kubectl describe pod <nombre>` |
| Borrar todo el laboratorio | `kubectl delete -f k8s/` |
| Empezar de cero (borra además los restos de otros intentos) | `.\reiniciar.ps1` · solo limpiar: `.\reiniciar.ps1 -SoloLimpiar` |
| Generar carga sostenida y vigilar el autoescalado | `.\cargar.ps1` · con más clientes: `.\cargar.ps1 240 12` |

---

## Apéndice A — Otros clústeres (minikube y kind)

> **No lea este apéndice si usa Docker Desktop.** Todo lo que necesita está en el cuerpo del
> documento. Esto es solo para quien trabaje con minikube o kind.

El laboratorio es idéntico: los mismos manifiestos, los mismos servicios, los mismos
experimentos. Cambian **dos cosas**, y las dos son del entorno, no del sistema.

### A.1 Las imágenes hay que cargarlas a mano

En Docker Desktop, el clúster comparte el almacén de imágenes con su Docker local. En
minikube y kind **no**: son dos almacenes distintos, y si no carga las imágenes, los pods
quedan en `ErrImagePull`.

Después del paso 1 (construir) y antes del paso 2 (desplegar):

```bash
minikube image load servicio-contador:1.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:1.0
```

Con kind:

```bash
kind load docker-image servicio-contador:1.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:1.0 --name kind
```

Sustituya `kind` por el nombre que le dé `kubectl config current-context` sin el prefijo
`kind-`.

### A.2 El NodePort no se ve en `localhost`

Esta es la diferencia que más confunde. En minikube y kind, el NodePort vive en la IP
interna del nodo, no en `localhost`. Un `curl` a `localhost:30080` responde:

```text
curl: (7) Failed to connect to localhost port 30080 after 20 ms: Could not connect to server
```

**No significa que el despliegue esté mal.** Significa que la dirección es otra. Pídasela a
minikube:

```bash
minikube service puerta --url
```

```text
http://192.168.49.2:31234
```

Guárdela en una variable y úsela en lugar de `http://localhost:30080` en **todos** los
comandos del laboratorio.

En PowerShell:

```bash
$PUERTA = (minikube service puerta --url)
```

En macOS o Linux:

```bash
PUERTA=$(minikube service puerta --url)
```

Compruebe que quedó bien antes de seguir:

```bash
echo $PUERTA
```

A partir de ahí, un comando del cuerpo del documento como:

```bash
curl.exe http://localhost:30080/api/productos
```

se escribe así:

```bash
curl.exe "$PUERTA/api/productos"
```

> **Si `minikube service puerta --url` se queda colgado sin devolverle el prompt**, no está
> fallando. Con el driver de Docker en Windows abre un túnel, y **la dirección solo vive
> mientras esa ventana siga abierta**. Déjela abierta, abra una segunda terminal y vuelva a
> definir `$PUERTA` ahí con la dirección que imprimió la primera.

### A.3 Al terminar

```bash
minikube stop
```

---

## Apéndice B — Entrar al clúster con una terminal propia

> **No hace falta para completar el laboratorio.** Sirve para una cosa concreta: comprobar
> con sus propios ojos que los servicios internos existen y responden, aunque desde Windows
> sean inalcanzables.

En el paso 3.5 vimos que el contador no se puede tocar desde fuera. Esa afirmación se puede
verificar, y para hacerlo hay que estar **dentro** del clúster. Kubernetes permite lanzar un
contenedor desechable con una terminal interactiva:

```bash
kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh
```

Tarda unos segundos en descargar la imagen y le deja un símbolo `~ $`. **Ya está dentro.**
Desde ahí, los nombres de los Service sí se resuelven:

```text
PS C:\Users\estudiante\docs\unidad-3\semana-06\laboratorio-03> kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh
If you don't see a command prompt, try pressing enter.
~ $ curl http://contador:8000/api/contador/visitas
{
  "valor": 3,
  "instancia": "contador-66674b5668-n4zgg"
}
~ $ curl http://catalogo:8000/api/productos
{
  "instancia": "catalogo-78777555c6-dmn5w",
  "productos": [
    {
      "id": 1,
      "nombre": "Teclado mecánico",
      "precio": 249000
    }
  ]
}
~ $ exit
pod "probador" deleted from default namespace
```

**Ahí está la demostración completa:** el contador responde perfectamente, y sin embargo
desde Windows no hay forma de alcanzarlo. No está apagado ni protegido por contraseña:
simplemente **no tiene ninguna dirección fuera del clúster**, porque su Service es
`ClusterIP`. Esa es toda la frontera, y la impone el tipo de Service, no un cortafuegos.

Dentro de ese pod, las direcciones son las internas —`http://catalogo:8000`,
`http://contador:8000`, `http://pedidos:8000`, `http://puerta:8080`—, no `localhost:30080`.

> **Al salir con `exit` el pod se borra solo**, que es lo que hace `--rm`. Si cierra la
> ventana sin escribir `exit`, el pod queda colgado y el siguiente intento falla diciendo
> que ya existe. Se arregla con `kubectl delete pod probador --force`.

---

| ← | Semana 6 | → |
|---|---|---|
| [Bloque conceptual](01-apis-rest-y-comunicacion.md) | **Laboratorio 03** | [Actividad 4](../../actividades/actividad-4-tarea-2.md) · [Actividad 5](../../actividades/actividad-5-cuestionario-3.md) |
