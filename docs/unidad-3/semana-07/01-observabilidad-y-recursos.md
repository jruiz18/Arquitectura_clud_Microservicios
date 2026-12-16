# Observabilidad, elasticidad y uso responsable de recursos

**Semana 7 · Unidad 3 · RAE 3 y 4 · Bloque conceptual: 2 h**

> Este documento es la base de los **pasos 13 a 20 del Laboratorio 03**, que es el laboratorio
> de esta semana: el mismo de la Semana 6, continuado. Léalo entero antes de clase.
>
> **No todas las secciones tienen práctica, y conviene saber cuáles.** Las secciones 7 a 10
> —`requests` y `limits`, elasticidad, facturación, uso responsable— son exactamente lo que se
> hace en los pasos 13, 14 y 17. Las secciones 3 a 6 —los tres pilares, el registro
> estructurado, los tipos de métrica, el rastreo— se practican **en parte**: el identificador
> de correlación y el registro se trabajaron en el paso 10, pero **instrumentar `/metrics` con
> Prometheus no se hace en este módulo**, y está entre lo que
> [la semana deja fuera a propósito](04-recursos.md#lo-que-esta-semana-deja-fuera-a-propósito).
> Se estudian porque son el vocabulario con el que se discute un sistema en producción, y
> porque el Cuestionario 3 los pregunta.

---

## 1. El problema: un sistema que funciona y nadie entiende

Al terminar la Semana 6 el sistema hace su trabajo: cuatro servicios, una puerta de entrada,
tolerancia a fallos parciales, contrato publicado. Y aun así, hay un conjunto de preguntas que
no se pueden responder:

| Pregunta | Por qué no se puede responder |
|---|---|
| ¿Cuánto tarda en responder? | Nadie mide el tiempo |
| Cuando va lento, ¿quién va lento? | No se sabe cuánto tardó cada tramo |
| ¿Cuántas peticiones falla al día? | Los registros no se pueden contar |
| ¿Cuánta CPU consume? | No se ha mirado nunca |
| ¿Cuánto costaría en la nube? | No hay datos de consumo |
| ¿Qué pasa si llega diez veces más tráfico? | No hay forma de saberlo sin probarlo |

Un sistema del que no se pueden responder estas preguntas se opera por reacción: se interviene
cuando alguien se queja. Eso funciona con un monolito en un servidor, donde hay un sitio al que
mirar. Con una docena de servicios repartidos en veinte pods, no funciona.

El término que describe la capacidad de responder esas preguntas es **observabilidad**.

---

## 2. Monitoreo y observabilidad no son lo mismo

La distinción no es terminológica; cambia qué se construye.

| | Monitoreo | Observabilidad |
|---|---|---|
| Pregunta que responde | «¿Está bien lo que yo decidí vigilar?» | «¿Por qué pasó esto?» |
| Se diseña | De antemano, con fallos conocidos | Para preguntas que aún no se han formulado |
| Funciona con | Un conjunto fijo de alarmas | Datos con suficiente detalle para explorar |
| Falla cuando | Ocurre algo que nadie previó | — |

Un sistema **monitoreado** tiene una alarma para «CPU por encima del 90 %». Responde bien a la
pregunta prevista. Si lo que ocurre es que un 2 % de los pedidos de un cliente concreto fallan
por un tiempo de espera agotado hacia un servicio que nadie sospechaba, el monitoreo no dice
nada: la CPU está perfecta.

Un sistema **observable** permite llegar a esa respuesta sin haberla previsto, porque conserva
suficiente información sobre cada petición.

> Woods y Hollnagel, en la ingeniería de sistemas resilientes, lo formulan así: la pregunta no
> es si el sistema falla, sino si el operador puede **entender** el fallo cuando ocurre. La
> observabilidad es una propiedad del sistema, no una herramienta que se instala.

---

## 3. Los tres pilares

La práctica actual organiza la observabilidad en tres tipos de señal. No son alternativas: cada
una responde una clase distinta de pregunta, y las tres juntas permiten el diagnóstico.

```mermaid
graph LR
    P["Una petición<br/>lenta"] --> M["<b>Métricas</b><br/>¿cuántas, cuánto,<br/>con qué frecuencia?"]
    M --> R["<b>Registros</b><br/>¿qué pasó<br/>exactamente?"]
    R --> T["<b>Rastreo</b><br/>¿en qué tramo<br/>se fue el tiempo?"]
    T --> D["Diagnóstico"]

    style P fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
    style M fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style R fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style T fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style D fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
```

### 3.1 Métricas

Números agregados en el tiempo: peticiones por segundo, latencia media, uso de memoria.

- **Baratas**: un contador en memoria no cuesta nada.
- **De volumen acotado**: unas decenas de series por servicio, por muchas peticiones que haya.
- **Sirven para alarmas y tableros**, porque son comparables en el tiempo.
- **No sirven para explicar un caso individual.** «La latencia media subió a 800 ms» no dice
  qué petición ni por qué.

### 3.2 Registros (*logs*)

Un apunte por cada suceso. Lo contrario de las métricas en todos los ejes:

- **Caros**: el volumen crece con el tráfico, linealmente. Y se paga por almacenarlos.
- **Detallados**: traen el caso concreto, con sus identificadores.
- **Sirven para investigar** un incidente del que ya se sabe cuándo ocurrió.
- **No sirven para vigilar**: nadie lee un millón de líneas al día.

### 3.3 Rastreo distribuido (*tracing*)

El recorrido de **una** petición por todos los servicios que la atendieron, con el tiempo de
cada tramo.

- **Es lo único que localiza un cuello de botella** en un sistema distribuido.
- **Caro si se guarda todo**, por lo que en la práctica se muestrea (p. ej., 1 de cada 100).
- Herramientas: Jaeger, Zipkin, Tempo; con el estándar **OpenTelemetry** por encima.

> **Cómo se combinan en la práctica.** Una métrica dispara la alarma («el p99 del catálogo pasó
> de 2 s»). Un rastreo señala el tramo («el 90 % del tiempo está en la llamada al contador»).
> Un registro explica el caso («el contador devolvió 503 a la petición `a3f91c`»). Quitar
> cualquiera de los tres deja un hueco en esa cadena.

---

## 4. Registro estructurado: por qué JSON y no texto

Un registro legible para una persona y un registro consultable por una máquina son dos cosas
distintas, y hay que elegir.

**Texto corrido** (lo del Laboratorio 03):

```
[catalogo-7c9d8f5b4-2kxmp] corr=28bff7252c7e "GET /api/productos/2 HTTP/1.1" 200 -
```

**Estructurado** (lo de esta semana):

```json
{"ts":"2026-12-11T05:29:25.113+00:00","servicio":"catalogo","instancia":"catalogo-7c9d8f5b4-2kxmp","corr":"28bff7252c7e","metodo":"GET","ruta":"/api/productos/2","codigo":200,"ms":0.36}
```

El segundo se lee peor. A cambio, admite la pregunta «¿cuántas peticiones de la última hora
tardaron más de un segundo?», que sobre el primero exige una expresión regular frágil que se
rompe el día que alguien cambia el formato.

### 4.1 Las reglas que hacen un registro útil

| Regla | Por qué |
|---|---|
| **Una línea por suceso** (*JSON lines*) | Un suceso partido en varias líneas se mezcla con los de otros procesos concurrentes |
| **A la salida estándar**, nunca a un archivo | El contenedor es efímero: su disco desaparece con él. Kubernetes recoge la salida estándar |
| **Siempre los mismos campos**, con los mismos nombres | Un campo que a veces se llama `user_id` y a veces `usuario` no se puede consultar |
| **Nunca datos personales ni secretos** | Los registros se replican, se exportan y los ve mucha gente |
| **Volcar en cada línea** (`flush`) | Si el proceso muere, lo que quedó en el búfer se pierde: justo las líneas del fallo |

> **La cuarta regla es la que más se incumple.** Un registro que incluye el cuerpo completo de
> la petición «para depurar» acaba copiando números de tarjeta, contraseñas y datos personales a
> un sistema de almacenamiento que se conserva meses y al que tiene acceso todo el equipo.
> Es, además, un incumplimiento normativo directo: en Colombia, de la Ley 1581 de 2012.

### 4.2 El costo de registrar

Un dato que casi nunca se calcula antes de diseñar:

```
1 000 peticiones/s × 300 bytes/línea × 86 400 s/día ≈ 26 GB/día
```

Con 30 días de retención, 780 GB almacenados. Los proveedores de nube facturan la ingesta de
registros por gigabyte, y a precios que sorprenden. **El nivel de registro es una decisión
económica.**

---

## 5. Métricas: los cuatro tipos y los dos errores

### 5.1 Tipos de métrica

| Tipo | Comportamiento | Ejemplo | Qué se calcula con ella |
|---|---|---|---|
| **Counter** | Solo sube. Se reinicia a cero si el proceso reinicia | `peticiones_total` | **Tasas** (derivada en el tiempo) |
| **Gauge** | Sube y baja | `memoria_en_uso_bytes` | **Valor actual** |
| **Histogram** | Reparte las observaciones en rangos | `duracion_segundos_bucket` | **Percentiles** |
| **Summary** | Calcula percentiles en el cliente | — | Percentiles, sin agregar entre instancias |

El reinicio a cero del `counter` no es un defecto: los sistemas de consulta lo detectan y lo
corrigen al calcular la tasa. Lo que no se puede hacer es leer el valor absoluto de un
`counter` y sacar conclusiones, porque depende de cuándo arrancó el proceso.

### 5.2 Primer error: la media

```
latencia media = suma de duraciones / número de peticiones
```

Es lo que mide el laboratorio de esta semana, y es insuficiente. Con 99 peticiones de 10 ms y
una de 10 s:

- Media: **110 ms**. Parece aceptable.
- p99: **10 s**. Hay un usuario cuya experiencia es inaceptable.

A escala, ese «1 %» son miles de personas al día. **La media esconde exactamente lo que hay que
encontrar**, y por eso la práctica profesional trabaja con percentiles: p50, p95, p99.

Para calcular un percentil hace falta un histograma: cuántas observaciones cayeron en cada
rango de duración. Es más costoso en memoria y más complejo de implementar, y es la razón de
que en la industria se use una biblioteca (`prometheus_client`) en lugar de escribirlo a mano.

### 5.3 Segundo error: la cardinalidad

Una **serie temporal** es una métrica con una combinación concreta de etiquetas:

```
peticiones_total{servicio="catalogo", ruta="/api/productos", codigo="200"}
```

Cada combinación distinta es una serie, y cada serie ocupa memoria en el sistema de métricas.
Si una etiqueta puede tomar muchos valores, el número de series se multiplica:

```
peticiones_total{ruta="/api/productos/1"}
peticiones_total{ruta="/api/productos/2"}
peticiones_total{ruta="/api/productos/58301"}
...
```

Con un catálogo de 50 000 productos, 50 000 series en una métrica. Añádase el código de estado
y el servicio y se cuenta por millones. Esto se llama **explosión de cardinalidad** y es la
causa más frecuente de que un Prometheus se quede sin memoria.

| Etiqueta | ¿Cardinalidad acotada? | ¿Admisible? |
|---|---|---|
| `servicio` | Decenas | Sí |
| `codigo` | Unas docenas | Sí |
| `ruta` **normalizada** (`/api/productos/{id}`) | Decenas | Sí |
| `ruta` sin normalizar | Ilimitada | **No** |
| `usuario_id` | Millones | **No** |
| `correlacion_id` | Una por petición | **Nunca** |

**La regla:** lo de cardinalidad alta va en los registros y en los rastreos, donde cada suceso
se guarda aparte. En las métricas va solo lo de cardinalidad acotada.

Y hay un ángulo de seguridad: si la ruta no se normaliza, cualquiera que pida identificadores
inventados crea series nuevas a voluntad. Es una denegación de servicio contra el sistema de
métricas, provocada desde fuera.

---

## 6. Rastreo distribuido: lo que el identificador de correlación hace posible

En la Semana 6 ya se propaga un identificador de correlación por la cadena de servicios. Esta
semana se le añade lo que faltaba: **el tiempo de cada tramo**.

Con las dos cosas, el reparto del tiempo se reconstruye con una resta:

| Tramo | Dato | Origen |
|---|---|---|
| Total visto por el cliente | 8,00 ms | `ms_total` de la puerta |
| Trabajo de `pedidos` | 6,42 ms | `ms` de pedidos |
| Trabajo de `catalogo` | 0,41 ms | `ms` de catálogo |
| **`pedidos` sin la espera a `catalogo`** | **6,01 ms** | 6,42 − 0,41 |
| Puerta y red | 1,58 ms | 8,00 − 6,42 |

Eso es un rastreo distribuido elemental. Las herramientas especializadas añaden tres cosas:

1. **Jerarquía explícita** (*spans* con padre e hijo), en lugar de deducirla por restas.
2. **Visualización en cascada**, que hace evidente el cuello de botella.
3. **Muestreo**, para no guardar millones de rastreos idénticos.

El mecanismo de fondo —un identificador que viaja y un tiempo por tramo— es el mismo.

### 6.1 Por qué la puerta mide algo que ningún servicio puede medir

Un servicio sabe cuánto tardó **él**. No sabe cuánto tardó la petición desde el punto de vista
del cliente, porque no ve el tiempo de red, el de la cola ni el de la puerta.

| Métrica | Quién puede medirla | Qué revela |
|---|---|---|
| `ms` del servicio | El servicio | Su propio trabajo |
| `ms_total` de la puerta | Solo la puerta | Lo que experimenta el cliente |
| La diferencia entre ambas | Solo comparándolas | Red, cola, puerta |

Si el cliente ve 500 ms y el servicio registra 10 ms, el problema no está en el servicio, y
mirarlo es perder el tiempo. **Esa conclusión solo se puede alcanzar con las dos medidas.**

---

## 7. `requests` y `limits`: lo que de verdad reserva un pod

Es el concepto con más consecuencias económicas de todo el módulo, y el que más se usa mal.

```yaml
resources:
  requests:            # lo que el nodo RESERVA
    cpu: "50m"
    memory: "64Mi"
  limits:              # el TECHO
    cpu: "200m"
    memory: "128Mi"
```

| | `requests` | `limits` |
|---|---|---|
| Qué es | Lo que el planificador **reserva** en el nodo | El techo que el contenedor no puede pasar |
| Para qué sirve | Decidir **en qué nodo cabe** el pod | Cortar el consumo excesivo |
| Si se queda corto | El pod no arranca: `Pending` | CPU: se ralentiza. Memoria: **el pod muere** |
| Si se pone de más | **Capacidad pagada que nadie usa** | Un pod puede consumir más de lo previsto |

### 7.1 La asimetría entre CPU y memoria

La diferencia es técnica y tiene consecuencias prácticas:

- **La CPU es comprimible.** Un proceso que quiere más CPU de su límite simplemente va más
  despacio. Se le estrangula (*throttling*). Molesto, pero no fatal.
- **La memoria no es comprimible.** Un proceso que pide más memoria que su límite no puede «ir
  más despacio en memoria». El kernel lo mata: **`OOMKilled`**.

De ahí la regla práctica: **el límite de CPU puede ser ajustado; el de memoria necesita
holgura.**

### 7.2 Por qué reservar de más no es prudencia

Un nodo con 2000m de CPU asignable y pods que reservan 1800m en `requests` está, para el
planificador, al 90 %. **No admite más pods, aunque el consumo real sea de 60m.**

Las consecuencias se acumulan:

1. Capacidad pagada que nadie aprovecha.
2. El nodo parece lleno antes de tiempo, lo que **dispara el escalado del clúster** y añade
   nodos innecesarios, que se facturan.
3. El autoescalado de pods, que compara el consumo con un porcentaje de las `requests`, **nunca
   se activa**, porque el porcentaje nunca sube.

La forma correcta de fijarlos no es la intuición:

```
1. Desplegar con una estimación inicial generosa.
2. MEDIR el consumo real bajo carga representativa.
3. Ajustar las requests a algo cercano al consumo habitual, con margen.
4. Dejar los limits con holgura para los picos.
5. Repetir cuando el perfil de carga cambie.
```

El paso 2 es el que se salta casi todo el mundo, y es el que convierte la decisión en una
medida en lugar de una corazonada. Es el paso 6 del laboratorio.

### 7.3 `Capacity` no es `Allocatable`

Un nodo de 2 vCPU y 4 GiB no ofrece 2000m y 4096Mi a las aplicaciones. Kubernetes se reserva
una parte para el `kubelet`, el `kube-proxy`, el DNS y el sistema operativo:

```bash
kubectl describe node | grep -A 8 "Allocatable"
```

En un nodo pequeño, la diferencia puede ser del 20 % o más. Dimensionar con `Capacity` es
sobrestimar lo disponible.

---

## 8. Elasticidad: escalar de verdad

### 8.1 Las tres dimensiones

```mermaid
graph TB
    A["<b>Escalado horizontal de pods</b><br/>HPA · más réplicas"] --> B["<b>Escalado vertical de pods</b><br/>VPA · más recursos por réplica"]
    B --> C["<b>Escalado del clúster</b><br/>Cluster Autoscaler · más nodos"]

    style A fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style B fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style C fill:#FFFFFF,stroke:#3C56A8,color:#15171C
```

| Mecanismo | Qué añade | Cuándo sirve |
|---|---|---|
| **HPA** (horizontal) | Réplicas | Servicios sin estado, carga variable. **Lo habitual** |
| **VPA** (vertical) | CPU y memoria por réplica | Procesos que no se pueden paralelizar |
| **Cluster Autoscaler** | Nodos | Cuando los pods quedan en `Pending` por falta de hueco |

Los tres se combinan, y el orden importa: el HPA crea pods; si no caben, el Cluster Autoscaler
añade nodos. Un HPA sin autoescalado de clúster se queda sin sitio; un autoescalado de clúster
sin HPA no tiene a quién colocar.

### 8.2 El HPA compara contra las `requests`

```yaml
metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

Ese 70 % es **el 70 % de las `requests`**, no de la máquina ni del límite. Con
`requests: cpu: 50m`, el umbral de actuación son 35m.

> **De ahí sale la dependencia que organiza el laboratorio de esta semana:** medir va **antes**
> de autoescalar. Con `requests` infladas el HPA nunca actúa; con `requests` demasiado bajas
> actúa sin motivo. Autoescalar sobre `requests` inventadas es automatizar una decisión
> equivocada, y hacerlo rápido.

### 8.3 La oscilación y las ventanas de estabilización

Un autoescalador que reacciona de inmediato a cada variación entra en **oscilación**
(*flapping*): sube, baja, sube, baja. Cada cambio implica arrancar pods, esperar sondas de
disponibilidad y reequilibrar tráfico. El costo de la oscilación supera el del exceso de
capacidad que pretendía evitar.

La solución son ventanas de observación, **deliberadamente asimétricas**:

```yaml
behavior:
  scaleUp:
    stabilizationWindowSeconds: 30     # subir: rápido
  scaleDown:
    stabilizationWindowSeconds: 300    # bajar: despacio
```

| Dirección | Ventana | Razón |
|---|---|---|
| Subir | 30 s | Una réplica de más un minuto cuesta céntimos; rechazar peticiones cuesta clientes |
| Bajar | 300 s | Evitar retirar capacidad que en un minuto hará falta otra vez |

### 8.4 `maxReplicas` es un control de gasto

```yaml
minReplicas: 2
maxReplicas: 6
```

Un autoescalador sin techo es una factura sin techo. Si algo genera tráfico anómalo —un bucle
en un cliente, un rastreador, un ataque de denegación de servicio—, el autoescalador responde
escalando, y escalar cuesta dinero. Hay casos documentados de facturas de decenas de miles de
dólares en pocas horas por esta vía.

`maxReplicas` es, por tanto, **una decisión económica expresada como parámetro técnico**. Y
`minReplicas: 2`, su simétrica: nunca una sola réplica de nada que importe, porque una réplica
es un punto único de fallo.

### 8.5 Qué no se puede autoescalar

El HPA funciona con servicios **sin estado**. Un servicio que guarda datos en memoria —como el
contador del laboratorio— no se puede replicar, porque cada réplica tendría datos distintos.
Fue el defecto del Laboratorio 02 y la razón de que el contador tenga una sola réplica.

**La elasticidad no es gratis: hay que diseñar para ella.** Un servicio con estado solo se
puede escalar después de sacar el estado a un almacén compartido, y eso es un cambio de
arquitectura, no un parámetro.

---

## 9. Lo que la nube factura de verdad

| Concepto | Cómo se factura | Comentario |
|---|---|---|
| Cómputo (nodos) | Por hora de nodo encendido | Se paga el nodo, no lo que los pods usan |
| Plano de control gestionado | Tarifa fija por hora y clúster | Suele quedar **fuera** del nivel gratuito |
| Balanceador de carga | Por hora **y por datos procesados** | **Existe aunque no reciba una sola petición** |
| Almacenamiento persistente | Por GB aprovisionado y mes | Se paga lo reservado, no lo escrito |
| Registro de imágenes | Por GB almacenado | Las imágenes antiguas se acumulan |
| **Salida de datos** (*egress*) | **Por GB que sale** | La sorpresa más común en la primera factura |
| Entrada de datos | Casi siempre gratuita | La asimetría es deliberada |
| Retención de registros | Por GB ingerido y por GB-mes | La segunda sorpresa |
| Direcciones IP fijas | Por hora, **también sin usar** | Una IP reservada y olvidada se factura |
| Instantáneas y copias | Por GB y mes | Se acumulan sin que nadie las mire |

### 9.1 Las dos sorpresas

**La salida de datos.** Entrar datos en la nube es gratis; sacarlos, no. Un sistema que sirve
imágenes o descargas puede pagar más por el tráfico de salida que por el cómputo. Y es, además,
un mecanismo de retención de clientes: migrar a otro proveedor implica pagar la salida de todos
los datos.

**Los recursos huérfanos.** Un balanceador sin servicio detrás, un disco sin pod, una IP
reservada, una instantánea de hace un año. **Ninguno aparece en un `kubectl get pods`** y todos
se facturan. Es la causa más común de gasto inexplicable, y la razón de que el paso 12 del
laboratorio sea contenido y no limpieza administrativa.

### 9.2 Modelos de compra

| Modelo | Descuento | A cambio de |
|---|---|---|
| A demanda | — | Nada: flexibilidad total |
| Reservado / compromiso de uso | 30–70 % | Comprometerse 1 o 3 años |
| Interrumpible (*spot*) | 60–90 % | El proveedor puede retirar la máquina con minutos de aviso |

El modelo interrumpible encaja bien con trabajos por lotes y con servicios sin estado que
toleran que una réplica desaparezca. Encaja mal con bases de datos. **Decidir esto exige
conocer el perfil de tolerancia a fallos de cada componente**, que es precisamente lo que se
diseñó en la Semana 6.

---

## 10. Uso responsable de recursos

El RAE 4 habla de uso responsable. Conviene separar tres dimensiones que suelen confundirse.

### 10.1 Dimensión económica

Reservar lo que se usa, apagar lo que no se usa, poner techo al autoescalado, revisar los
recursos huérfanos. Es la dimensión medible, y la que el laboratorio cuantifica.

### 10.2 Dimensión ambiental

Un nodo encendido consume electricidad y agua de refrigeración, independientemente de si sus
pods hacen algo. Los centros de datos representan una fracción creciente del consumo eléctrico
mundial, y el cómputo inactivo es puro desperdicio: ni produce valor ni se puede recuperar.

Dos consecuencias prácticas, poco conocidas:

- **La región importa.** La intensidad de carbono de la electricidad varía mucho entre
  regiones de un mismo proveedor. Elegir una región con red eléctrica más limpia reduce la
  huella sin cambiar una línea de código.
- **Los proveedores publican datos de huella** por servicio y región. Es información
  consultable, no una estimación.

### 10.3 Dimensión de equidad

La menos discutida y la más relevante en un contexto académico. Un equipo que reserva el
triple de lo que usa en una infraestructura compartida —un clúster institucional, por
ejemplo— está consumiendo capacidad que otros equipos no pueden usar. Y en un presupuesto
público, un gasto en cómputo inactivo es un gasto que no se hizo en otra cosa.

> **El laboratorio pide medir y recortar. La justificación no es solo la factura.**

### 10.4 La asimetría de esfuerzo

| Acción | Esfuerzo | Ahorro típico |
|---|---|---|
| Apagar lo que no se usa | Minutos | Alto, inmediato |
| Ajustar `requests` con datos medidos | Una hora | 30–70 % de la capacidad reservada |
| Poner techo al autoescalado | Minutos | Evita el desastre, no reduce la media |
| Borrar recursos huérfanos | Una hora | Variable, a veces sorprendente |
| Reescribir el servicio para que consuma menos | Semanas | Bajo, comparado con lo anterior |

**El orden de esa tabla es la recomendación.** La optimización del código es lo último, no lo
primero: casi siempre hay más ahorro en apagar lo que nadie usa que en hacer el código un 20 %
más rápido.

---

## 11. Glosario de la semana

| Término | Definición |
|---|---|
| **Observabilidad** | Propiedad de un sistema que permite entender su estado interno a partir de las señales que emite, incluidas preguntas no previstas al diseñarlo |
| **Monitoreo** | Vigilancia de un conjunto predefinido de indicadores con umbrales de alarma |
| **Métrica** | Valor numérico agregado en el tiempo, con etiquetas que lo clasifican |
| **Serie temporal** | Una métrica con una combinación concreta de valores de etiqueta |
| **Counter** | Métrica que solo aumenta; se reinicia a cero si el proceso reinicia |
| **Gauge** | Métrica que puede subir y bajar; representa un valor instantáneo |
| **Histogram** | Métrica que reparte las observaciones en rangos, para calcular percentiles |
| **Percentil (p95, p99)** | Valor por debajo del cual queda un porcentaje de las observaciones |
| **Cardinalidad** | Número de combinaciones distintas de etiquetas de una métrica |
| **Explosión de cardinalidad** | Crecimiento descontrolado de series por usar etiquetas de valores ilimitados |
| **Registro estructurado** | Registro emitido como objetos con campos fijos, normalmente JSON, uno por línea |
| **JSON lines** | Formato de un objeto JSON completo por línea de texto |
| **Rastreo distribuido** | Reconstrucción del recorrido de una petición por todos los servicios que la atendieron |
| **Span** | Un tramo de un rastreo: una operación con inicio, fin y relación de padre e hijo |
| **Muestreo** | Guardar solo una fracción de los rastreos, para acotar el costo |
| **OpenTelemetry** | Estándar abierto de instrumentación para métricas, registros y rastreos |
| **Prometheus** | Sistema de recolección y consulta de métricas; su formato de texto es un estándar de hecho |
| **`requests`** | Recursos que el nodo reserva para un pod; determinan dónde se puede planificar |
| **`limits`** | Techo de consumo de un contenedor |
| **`OOMKilled`** | Terminación de un contenedor por el kernel al superar su límite de memoria |
| **Throttling** | Estrangulamiento de CPU cuando un contenedor supera su límite |
| **`Capacity` / `Allocatable`** | Recursos totales del nodo frente a los disponibles para pods, descontando el sistema |
| **HPA** | *HorizontalPodAutoscaler*: ajusta el número de réplicas según una métrica |
| **VPA** | *VerticalPodAutoscaler*: ajusta los recursos de cada réplica |
| **Cluster Autoscaler** | Ajusta el número de nodos del clúster |
| **Oscilación (*flapping*)** | Subidas y bajadas repetidas del número de réplicas por reaccionar demasiado rápido |
| **Ventana de estabilización** | Periodo de observación antes de aplicar un cambio de escala |
| **`metrics-server`** | Componente que expone el consumo de CPU y memoria; requisito de `kubectl top` y del HPA |
| **Egress** | Datos que salen de la nube hacia internet; se facturan por gigabyte |
| **Recurso huérfano** | Recurso facturado que ya no está asociado a nada en uso |
| **Instancia interrumpible (*spot*)** | Capacidad con gran descuento que el proveedor puede retirar con poco aviso |
| **Fallar cerrado** | Diseño en el que, ante la falta de una condición de seguridad, la operación se deniega |
| **`readOnlyRootFilesystem`** | Opción que impide al contenedor escribir en su sistema de archivos |
| **Secret** | Objeto de Kubernetes para datos sensibles; **codificado en base64, no cifrado** por omisión |

---

## 12. Ejercicio previo a la clase

Sin ejecutar nada, con lápiz y papel:

1. Un servicio tiene `requests: cpu: 500m` y consume habitualmente 40m. Hay 6 réplicas, y el
   nodo tiene 2000m asignables. **¿Cuántas réplicas más caben en ese nodo? ¿Y si las
   `requests` se ajustaran a 60m?** Comente la diferencia.

2. Un HPA tiene objetivo del 70 % y el servicio `requests: cpu: 500m`. **¿A partir de qué
   consumo real escala?** Si el servicio nunca pasa de 40m, **¿escalará alguna vez?**

3. Un sistema registra el cuerpo completo de cada petición «por si hace falta depurar». Recibe
   500 peticiones por segundo y cada cuerpo pesa 2 KB. **¿Cuántos GB al día?** Enumere dos
   problemas además del costo.

4. Se decide etiquetar la métrica `peticiones_total` con el identificador del usuario, para
   saber quién usa más el sistema. El sistema tiene 200 000 usuarios y 40 rutas. **¿Cuántas
   series como máximo?** Proponga una forma correcta de obtener esa información.

5. Las dos mediciones de una petición son: el cliente vio 1 200 ms; el servicio registró 15 ms.
   **¿Dónde se fue el tiempo?** Enumere tres causas posibles y, para cada una, cómo la
   distinguiría de las otras dos.

---

## 13. Referencias

### Obligatorias

- Beyer, B., Jones, C., Petoff, J. y Murphy, N. R. (2016). *Site Reliability Engineering*.
  O'Reilly. Capítulo 6, «Monitoring Distributed Systems».
  <https://sre.google/sre-book/monitoring-distributed-systems/>
- Kubernetes. *Managing Resources for Containers*.
  <https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/>
- Kubernetes. *Horizontal Pod Autoscaling*.
  <https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/>

### Complementarias

- Majors, C., Fong-Jones, L. y Miranda, G. (2022). *Observability Engineering*. O'Reilly.
- Nygard, M. (2018). *Release It!* (2.ª ed.). Pragmatic Bookshelf. Capítulo sobre
  transparencia.
- Google Cloud. *The Four Golden Signals*.
  <https://sre.google/sre-book/monitoring-distributed-systems/#xref_monitoring_golden-signals>
- Prometheus. *Metric and Label Naming*.
  <https://prometheus.io/docs/practices/naming/>
- Prometheus. *Histograms and Summaries*.
  <https://prometheus.io/docs/practices/histograms/>
- OpenTelemetry. *Observability Primer*.
  <https://opentelemetry.io/docs/concepts/observability-primer/>
- Kubernetes. *Secrets* — con la advertencia sobre el cifrado en reposo.
  <https://kubernetes.io/docs/concepts/configuration/secret/>
- Kubernetes. *Pod Security Standards*.
  <https://kubernetes.io/docs/concepts/security/pod-security-standards/>

### Normativa y contexto

- Congreso de Colombia. *Ley 1581 de 2012* — protección de datos personales. Relevante para
  lo que **no** debe aparecer en un registro.
- Green Software Foundation. *Software Carbon Intensity Specification*.
  <https://sci.greensoftware.foundation/>

---

| ← | Semana 7 | → |
|---|---|---|
| [README de la semana](README.md) | **Bloque conceptual** | [Laboratorio 03, paso 13 →](../semana-06/03-laboratorio-03-comunicacion.md#paso-13--medir-el-consumo-real-y-ajustar-los-recursos) |
