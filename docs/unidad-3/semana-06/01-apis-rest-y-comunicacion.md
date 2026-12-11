# APIs REST y comunicación entre microservicios

**Semana 6 · Unidad 3 · RAE 3 · Bloque conceptual de 2 h**

> Este documento sostiene el [Laboratorio 03](03-laboratorio-03-comunicacion.md) y el
> [Cuestionario 3](../../actividades/actividad-5-cuestionario-3.md). Cada apartado señala el
> paso del laboratorio donde el concepto se comprueba con datos propios.

---

## 1. El problema: lo que cambia al cruzar la red

Hasta la Semana 5 el sistema ha sido **un** servicio replicado. Replicar no introduce
problemas nuevos de comunicación: las tres copias del catálogo no se hablan entre sí.

Esta semana aparece la segunda flecha del diagrama: un servicio que **necesita a otro** para
poder responder. Y con ella aparece una categoría entera de problemas que no existe dentro
de un proceso.

Compare las dos formas de obtener el precio de un producto:

| | Llamada local | Llamada a otro servicio |
|---|---|---|
| **Qué es** | `producto.precio` | `GET http://catalogo:8000/api/productos/2` |
| **Tiempo** | Nanosegundos, predecible | Milisegundos, variable |
| **¿Puede fallar?** | No, si el objeto existe | Sí: red caída, servicio caído, servicio lento, respuesta perdida |
| **¿Sabe si se ejecutó?** | Siempre | **No necesariamente.** Puede ejecutarse y perderse la respuesta |
| **Coste del error** | Excepción local | Hay que decidir: reintentar, rendirse, degradar |
| **Quién paga la latencia** | Nadie | El usuario final, acumulada en toda la cadena |

La cuarta fila es la que más consecuencias tiene y la que peor se entiende. **No poder
distinguir «no se ejecutó» de «se ejecutó y no me enteré»** es el origen de la mitad de los
problemas de integración, y la razón por la que existe la idempotencia (§4).

> **Deuda de la semana anterior.** El estado mutable del sistema estaba en la memoria de cada
> réplica. La solución —darle un dueño único al que las demás preguntan— es lo que convierte
> el sistema en distribuido. Arreglar el estado y adquirir dependencias de red son **la misma
> decisión**, vista por sus dos caras.
>
> *Se comprueba en el paso 4 del laboratorio.*

---

## 2. Las ocho falacias de la computación distribuida

Formuladas por **L. Peter Deutsch** en Sun Microsystems en 1994, con las dos últimas añadidas
por James Gosling. Son las suposiciones que un programador arrastra sin darse cuenta al pasar
de un proceso a varios.

| # | Falacia | Por qué es falsa | Dónde se ve en el laboratorio |
|---|---|---|---|
| 1 | La red es fiable | Paquetes se pierden, conexiones se cortan | Paso 7: el contador cae y el catálogo responde 503 |
| 2 | La latencia es cero | Cada salto suma milisegundos | Paso 8: 2,3 s de espera medidos |
| 3 | El ancho de banda es infinito | Las respuestas grandes cuestan | — |
| 4 | La red es segura | El tráfico interno también se intercepta | Paso 3.4: el contador no se expone |
| 5 | La topología no cambia | Los pods nacen y mueren con IP nuevas | Paso 6: las IP cambian, el sistema sigue |
| 6 | Hay un solo administrador | Equipos distintos operan servicios distintos | — |
| 7 | El coste de transporte es cero | Serializar y deserializar consume CPU | — |
| 8 | La red es homogénea | Protocolos, versiones y formatos difieren | §5: versionado |

> **La utilidad práctica de la lista** no es memorizarla: es revisar un diseño preguntando,
> para cada flecha entre servicios, cuál de las ocho se está dando por buena.

---

## 3. APIs REST: el modelo y su vocabulario

**REST** (*Representational State Transfer*) es un estilo arquitectónico, no un protocolo.
Lo definió **Roy Fielding** en su tesis doctoral (2000), en el mismo trabajo en que
especificó HTTP/1.1.

### 3.1 El recurso es el centro

En REST el sistema se modela como un conjunto de **recursos** —sustantivos— identificados por
URL, sobre los que se actúa con un conjunto fijo de **verbos**.

| Bien | Mal | Por qué |
|---|---|---|
| `GET /api/productos/2` | `GET /api/obtenerProducto?id=2` | El verbo va en el método HTTP, no en la URL |
| `POST /api/pedidos` | `POST /api/crearPedido` | `POST` ya significa crear |
| `DELETE /api/pedidos/abc` | `POST /api/borrarPedido` | El método existe para esto |

El contrato del laboratorio lo respeta: tres recursos (`productos`, `visitas`, `pedidos`) y
ningún verbo en la ruta.

### 3.2 Los métodos y sus propiedades

Dos propiedades se definen en la **RFC 9110** y hay que distinguirlas:

- **Seguro** (*safe*): no modifica el estado del servidor.
- **Idempotente**: ejecutarlo N veces tiene el mismo efecto que ejecutarlo una vez.

| Método | Seguro | Idempotente | Uso |
|---|---|---|---|
| `GET` | Sí | Sí | Leer |
| `HEAD` | Sí | Sí | Leer solo las cabeceras |
| `PUT` | No | **Sí** | Reemplazar por completo |
| `DELETE` | No | **Sí** | Borrar |
| `POST` | No | **No** | Crear, o cualquier cosa que no encaje |
| `PATCH` | No | No necesariamente | Modificar parcialmente |

> **`PUT` es idempotente y `POST` no, y ahí está casi todo.** `PUT /api/productos/2` con un
> cuerpo determinado deja el recurso en ese estado, lo ejecute una vez o diez.
> `POST /api/pedidos` crea un pedido **cada vez**.

### 3.3 Códigos de estado: el que acierta y el que miente

Un código de estado es información para la máquina, no un adorno para el humano. Devolver
`200` con un `{"error": ...}` dentro rompe a todo cliente automático.

| Rango | Significado | Quién tiene el problema |
|---|---|---|
| **2xx** | Funcionó | Nadie |
| **3xx** | Está en otro sitio | Nadie |
| **4xx** | La petición está mal | **El cliente** |
| **5xx** | El servidor no pudo | **El servidor** |

Los seis que este laboratorio usa, y la razón de cada uno:

| Código | Nombre | Cuándo | Ejemplo del laboratorio |
|---|---|---|---|
| **200** | OK | Se leyó, o se devolvió algo ya existente | Clave de idempotencia repetida |
| **201** | Created | Se creó un recurso nuevo | Pedido nuevo |
| **400** | Bad Request | El cuerpo o los parámetros están mal | `cantidad: 0` |
| **404** | Not Found | El recurso no existe | `producto_id: 99` |
| **503** | Service Unavailable | Una dependencia no respondió | El contador caído |
| **504** | Gateway Timeout | Se agotó la espera en un intermediario | La puerta a los 5 s |

**La distinción 404 / 503 es la más importante de la tabla**, y la que más se equivoca:

- **404** significa «el otro servicio **sí** respondió, y dijo que no existe». Es un **dato**.
  Reintentar es inútil.
- **503** significa «el otro servicio **no** respondió». Es una **avería**. Reintentar más
  tarde tiene sentido.

Un cliente que las confunde reintenta eternamente lo imposible, o se rinde ante lo
recuperable.

> *Se comprueba en los pasos 5.2 y 5.3 del laboratorio.*

### 3.4 Qué REST no es

Conviene decirlo, porque el término se usa mal con frecuencia. Fielding definió seis
restricciones, entre ellas **HATEOAS** (que las respuestas incluyan los enlaces a las
acciones posibles). Casi ninguna API llamada «REST» la cumple, incluida la de este
laboratorio.

Lo honesto es decir que se construye una **API HTTP orientada a recursos**, que es lo que
casi todo el mundo llama REST. El modelo de madurez de **Leonard Richardson** da cuatro
niveles; la industria vive en el nivel 2 y este laboratorio también.

---

## 4. Idempotencia: la defensa contra el reintento

### 4.1 Definición

> **Idempotencia.** Propiedad de una operación cuya ejecución repetida produce el mismo
> efecto observable que una sola ejecución.

No significa «devuelve lo mismo»: significa **«no hace más daño»**.

### 4.2 El escenario que la hace imprescindible

```mermaid
sequenceDiagram
    participant C as Cliente
    participant P as Pedidos
    C->>P: POST /api/pedidos
    P->>P: crea el pedido #1
    P--xC: la respuesta se pierde
    Note over C: no recibí nada,<br/>debió de fallar
    C->>P: POST /api/pedidos (reintento)
    P->>P: crea el pedido #2
    P->>C: 201 Created
    Note over C,P: el usuario pidió uno<br/>y le llegan dos
```

El cliente no se equivocó: hizo lo razonable. El servidor tampoco: hizo lo que le pidieron.
**El defecto está en el diseño de la operación.**

### 4.3 La solución: clave de idempotencia

El cliente genera un identificador único **de su intención** y lo envía en una cabecera:

```
POST /api/pedidos
Idempotency-Key: pedido-juan-2026-03-14-001
```

El servidor guarda la clave con el resultado. Si llega otra vez la misma clave, devuelve el
resultado guardado **sin ejecutar nada**, con un `200` en lugar de un `201`.

Es el mecanismo que usan las pasarelas de pago. No es una ocurrencia académica: es la razón
de que no le cobren dos veces cuando su conexión se corta a mitad de una compra.

### 4.4 La trampa que el laboratorio deja a la vista

La tabla de claves usadas **también es estado mutable**. Si vive en la memoria de cada
réplica y el reintento cae en otra réplica, esa no conoce la clave y crea un duplicado.

> **La defensa contra duplicados puede tener el mismo defecto que pretendía arreglar.**
> Comprobarlo es el paso 12.4 del laboratorio, y es el tipo de observación que separa aplicar
> un patrón de entenderlo.

---

## 5. Contratos: OpenAPI y la evolución sin rupturas

### 5.1 Por qué un contrato formal

Si la única descripción de una API es su código, entonces:

- un cliente no puede escribirse hasta que el servidor exista;
- nadie sabe qué cambios rompen a quién;
- la documentación y la realidad divergen desde el primer día.

**OpenAPI** (antes Swagger) describe una API HTTP en un archivo YAML o JSON legible por
máquinas. De ese archivo salen documentación navegable, clientes generados, servidores
simulados para pruebas y validación automática de peticiones.

El contrato del laboratorio está en
[`laboratorio-03/contrato.yaml`](laboratorio-03/contrato.yaml): 6 rutas, 8 operaciones.

> **Un contrato describe la frontera, no las tripas.** El `servicio-contador` no aparece en
> el contrato, a propósito: es un detalle interno. Si mañana se reemplaza por Redis, el
> contrato no cambia —y **por eso** se puede reemplazar. Lo que no está en el contrato es
> libre de cambiar; lo que está, no.

### 5.2 Qué rompe a un consumidor y qué no

| Cambio | ¿Rompe? | Por qué |
|---|---|---|
| Añadir un campo opcional a la respuesta | **No** | Un cliente que no lo conoce lo ignora |
| Añadir una ruta nueva | **No** | Nadie la usaba |
| Añadir un campo **obligatorio** a la petición | **Sí** | Las peticiones antiguas pasan a ser inválidas |
| Quitar o renombrar un campo de la respuesta | **Sí** | El cliente lo busca y no lo encuentra |
| Cambiar el tipo de un campo | **Sí** | `"1150000"` no es `1150000` |
| Cambiar el significado de un código de estado | **Sí** | Y es peor, porque es silencioso |
| Estrechar un rango de valores aceptados | **Sí** | Lo que antes valía ahora se rechaza |

La regla que organiza la tabla es el **principio de robustez** (*ley de Postel*): sea
permisivo con lo que recibe y estricto con lo que envía. Añadir es casi siempre seguro;
quitar, renombrar y restringir, casi nunca.

### 5.3 Versionado

| Estrategia | Forma | Ventaja | Inconveniente |
|---|---|---|---|
| En la ruta | `/api/v2/pedidos` | Visible, trivial de encaminar | Duplica rutas; la versión está en la identidad del recurso |
| En una cabecera | `Accept: application/vnd.api.v2+json` | La URL identifica el recurso, no la versión | Invisible, difícil de probar a mano |
| Por parámetro | `/api/pedidos?version=2` | Simple | Se olvida y se cachea mal |

La industria usa mayoritariamente la primera por pragmatismo. **Lo que importa más que la
estrategia es la política**: cuántas versiones se mantienen a la vez, con cuánta antelación
se anuncia una retirada y cómo se avisa a los consumidores.

> Un detalle del laboratorio: la imagen del catálogo pasó de `1.0` a `2.0` porque su código
> cambió, aunque su contrato público sea compatible. **Versionar el artefacto y versionar el
> contrato son dos cosas distintas** y conviene no confundirlas.

---

## 6. Síncrono frente a asíncrono

### 6.1 Las dos formas

**Síncrona (petición–respuesta).** Quien llama espera. Es lo que hace el laboratorio:
pedidos llama al catálogo y aguarda.

**Asíncrona (mensajes o eventos).** Quien llama deja un mensaje y sigue. Otro servicio lo
recoge cuando puede.

```mermaid
flowchart TB
    subgraph S["Síncrona"]
        direction LR
        A1["Pedidos"] -->|"pregunta y espera"| B1["Catálogo"]
        B1 -->|"responde"| A1
    end
    subgraph AS["Asíncrona"]
        direction LR
        A2["Pedidos"] -->|"publica 'pedido creado'"| M["Cola o<br/>bus de eventos"]
        M -->|"lo recoge cuando puede"| B2["Facturación"]
        M -->|"lo recoge cuando puede"| C2["Inventario"]
    end
```

### 6.2 Comparación

| | Síncrona | Asíncrona |
|---|---|---|
| **Acoplamiento temporal** | Alto: el otro debe estar vivo **ahora** | Bajo: puede estar caído |
| **Consistencia** | Inmediata | Eventual |
| **Depuración** | Directa: la pila de llamadas se sigue | Difícil: no hay pila |
| **Latencia percibida** | Suma de todos los saltos | Mínima para quien publica |
| **Fallo de una dependencia** | Afecta de inmediato | Se absorbe en la cola |
| **Infraestructura** | Nada adicional | Un intermediario que operar |

### 6.3 Cuándo cada una

**Síncrona** cuando el resultado es necesario para responder. Validar que un producto existe
antes de aceptar un pedido es el caso típico: sin ese dato no hay respuesta posible.

**Asíncrona** cuando el resultado no es necesario para responder. Enviar el correo de
confirmación, actualizar el inventario, generar la factura: nada de eso debe hacer esperar al
usuario, y nada de eso debe fallar el pedido si el servicio correspondiente está caído.

> **El error frecuente** es elegir asíncrono por moda y acabar con un sistema imposible de
> depurar donde nadie sabe si una operación terminó. El segundo error frecuente es elegir
> síncrono para todo y construir una cadena de seis servicios donde la caída de cualquiera
> tumba el sistema entero.

---

## 7. Patrones de comunicación y resiliencia

### 7.1 Puerta de entrada (API Gateway)

Un único punto de entrada por delante de varios servicios internos.

**Qué resuelve.** El cliente trata con una dirección en lugar de con N. Las
responsabilidades transversales —autenticación, límites de uso, registro, correlación— se
implementan una vez y no N veces. Los servicios internos dejan de estar expuestos.

**Qué cuesta.** Es un punto único de fallo y un posible cuello de botella; hay que replicarla.
Y existe la tentación constante de meterle lógica de negocio, que es cómo una puerta se
convierte con los años en el monolito que se quería evitar.

> **Regla de la puerta:** encamina, autentica, mide y corta esperas. **No decide reglas de
> negocio.** En el laboratorio, la puerta no sabe qué es un pedido.

### 7.2 Descubrimiento de servicios

En un clúster los pods nacen y mueren con direcciones IP nuevas. Escribir una IP en la
configuración es escribir un dato caduco.

Kubernetes lo resuelve con **DNS interno**: el nombre `catalogo` se resuelve a la IP estable
del Service, que reparte entre las réplicas vivas. El llamante no sabe cuántas hay.

> *Se comprueba en el paso 6: se borran pods, cambian todas las IP, y el sistema sigue
> funcionando sin tocar la configuración.*

### 7.3 Tiempo de espera (timeout)

**Qué es.** Un límite máximo de espera, tras el cual se abandona la llamada.

**Qué resuelve, y no es lo que parece.** No hace que el otro responda más rápido. Evita que
**la lentitud del otro se convierta en su propia caída**: sin límite, los hilos se acumulan
esperando, se agota el grupo de hilos y el servicio sano deja de atender a todos. Se llama
**fallo en cascada**.

**La regla del orden.** En una cadena, los tiempos de espera deben decrecer desde el borde
hacia dentro:

```
puerta (5 s)  >  catálogo (2 s)  >  contador
```

Si un servicio interno espera más que el borde, su paciencia es inútil: nadie estará
escuchando cuando conteste.

> *Se comprueba en el paso 8, con cronómetro: 2,3 s de respuesta ante un retardo de 9 s.*

### 7.4 Reintento (retry)

**Qué resuelve.** Un fallo momentáneo de red se supera volviendo a intentar.

**Qué puede estropear.** Un reintento sobre una operación **no idempotente** duplica
trabajo. Y en un incidente, reintentar en masa añade carga justo cuando el sistema está al
límite: se llama **tormenta de reintentos**.

Tres condiciones para que un reintento sea responsable:

1. **Solo sobre operaciones idempotentes**, o con clave de idempotencia.
2. **Con retroceso exponencial y aleatorio** (*exponential backoff with jitter*): esperar
   1 s, 2 s, 4 s, con una variación al azar, para no sincronizar a todos los clientes.
3. **Solo ante errores recuperables**: un 503 sí; un 400 o un 404, nunca.

> *Se comprueba en el paso 9: dos peticiones idénticas crean dos pedidos; con
> `Idempotency-Key`, crean uno.*

### 7.5 Interruptor de corte (circuit breaker)

Formulado por **Michael Nygard** en *Release It!* (2007).

Si un servicio falla repetidamente, seguir llamándolo desperdicia recursos y retrasa la
recuperación. El interruptor cuenta los fallos y, pasado un umbral, **deja de intentarlo**:
falla de inmediato sin tocar la red. Tras un tiempo deja pasar una llamada de prueba.

| Estado | Comportamiento |
|---|---|
| **Cerrado** | Las llamadas pasan. Se cuentan los fallos. |
| **Abierto** | Las llamadas fallan de inmediato, sin intentarlo. |
| **Semiabierto** | Pasa una llamada de prueba. Si va bien, cierra; si falla, abre otra vez. |

> El laboratorio implementa tiempo de espera y reintento, **no** interruptor de corte.
> Diseñarlo para el servicio de pedidos es una de las extensiones propuestas en la
> Actividad 6.

### 7.6 Correlación y rastreo distribuido

Con siete pods y varios servicios, los registros de una petición están repartidos en varios
sitios y entremezclados con todo el demás tráfico.

**La solución es un identificador que se propaga.** Lo genera quien recibe la petición en el
borde, viaja en una cabecera (`X-Correlacion`) y cada servicio lo escribe en cada línea de
su registro. Un `grep` reconstruye el recorrido completo.

Herramientas como **Jaeger** o **Zipkin** hacen lo mismo con más lujo —dibujan el árbol de
llamadas y miden cada tramo—, pero el mecanismo de fondo es exactamente este.

> *Se comprueba en el paso 10: una petición rastreada por los registros de tres servicios.*

---

## 8. Integración y entrega continua

El RAE 3 incluye las prácticas de integración y despliegue. Con cuatro artefactos en lugar
de uno, dejan de ser una comodidad.

### 8.1 Qué cambia con cuatro servicios

| | Un monolito | Cuatro servicios |
|---|---|---|
| Artefactos a construir | 1 | 4 |
| Pruebas antes de desplegar | Unas | Unas, de contrato y de integración |
| Despliegues por semana | Pocos | Muchos, e independientes |
| ¿Se puede desplegar a mano? | Con esfuerzo | **No** |

La automatización no es una mejora opcional cuando hay cuatro imágenes que construir,
etiquetar, probar y desplegar en orden. Es el requisito para que el modelo sea sostenible.

### 8.2 Las etapas mínimas

```mermaid
flowchart LR
    A["Confirmar<br/>cambio"] --> B["Construir<br/>imagen"] --> C["Pruebas<br/>unitarias"] --> D["Pruebas de<br/>contrato"] --> E["Publicar en<br/>el registro"] --> F["Desplegar en<br/>pruebas"] --> G["Pruebas de<br/>integración"] --> H["Desplegar en<br/>producción"]
```

**Las pruebas de contrato** son la etapa propia de este modelo: verifican que el servicio
sigue cumpliendo lo que su OpenAPI promete, y que los consumidores siguen pudiendo
consumirlo. Sin ellas, un cambio compatible «en apariencia» rompe a otro equipo en
producción.

> El paso 11.3 del laboratorio es una prueba de contrato hecha a mano: se comprueba que los
> códigos de estado reales coinciden con los documentados. Automatizar esa comprobación es
> una extensión propuesta en la Actividad 6.

### 8.3 Estrategias de despliegue

| Estrategia | Cómo | Cuándo |
|---|---|---|
| **Recreate** | Apaga todo, levanta la versión nueva | Hay interrupción. Solo si se admite |
| **Rolling update** | Sustituye réplicas de a pocas | El valor por omisión de Kubernetes |
| **Blue–green** | Dos entornos completos, se conmuta el tráfico | Reversión instantánea; cuesta el doble |
| **Canary** | Un porcentaje pequeño del tráfico a la versión nueva | Detectar problemas con poco daño |

Los Deployment del laboratorio usan *rolling update* por omisión. El paso 8 lo usa sin
nombrarlo: `kubectl rollout restart` sustituye las réplicas de a una, y el servicio no se
interrumpe.

---

## 9. Glosario de la semana

| Término | Definición |
|---|---|
| **API** | *Application Programming Interface.* Conjunto de operaciones que un componente ofrece a otros, con sus formatos de entrada y salida. Es un contrato, no una implementación. |
| **Endpoint** | Una dirección concreta de una API que acepta operaciones: la combinación de método y ruta, como `POST /api/pedidos`. |
| **REST** | Estilo arquitectónico definido por Fielding (2000) que modela el sistema como recursos identificados por URL sobre los que se actúa con los verbos de HTTP. |
| **Recurso** | La entidad que una API expone, nombrada con un sustantivo: `productos`, `pedidos`. |
| **Método seguro** | Método HTTP que no modifica el estado del servidor: `GET`, `HEAD`. |
| **Idempotencia** | Propiedad de una operación cuya ejecución repetida produce el mismo efecto que una sola. |
| **Clave de idempotencia** | Identificador que el cliente envía para que el servidor reconozca un reintento y no duplique el efecto. |
| **OpenAPI** | Especificación para describir una API HTTP en un archivo legible por máquinas, del que se generan documentación, clientes y pruebas. |
| **Contrato** | Lo que una API promete y se compromete a no romper. Define la frontera del servicio. |
| **Cambio incompatible** | Modificación que invalida a los consumidores existentes: quitar un campo, hacer obligatorio uno nuevo, cambiar un tipo. |
| **Puerta de entrada** | Punto único de acceso por delante de varios servicios internos. Encamina y asume responsabilidades transversales. |
| **Descubrimiento de servicios** | Mecanismo por el que un servicio localiza a otro sin tener su dirección escrita. En Kubernetes, el DNS interno. |
| **Tiempo de espera** | Límite máximo de espera de una respuesta, tras el cual se abandona la llamada. |
| **Fallo en cascada** | Propagación de una caída: un servicio lento agota los recursos de quien le espera, que a su vez cae. |
| **Retroceso exponencial** | Estrategia de reintento que duplica la espera en cada intento, con variación aleatoria. |
| **Tormenta de reintentos** | Agravamiento de un incidente por la carga adicional que generan los reintentos simultáneos. |
| **Interruptor de corte** | Mecanismo que deja de llamar a un servicio que falla repetidamente, fallando de inmediato. |
| **Degradación parcial** | Pérdida de parte de la funcionalidad conservando el resto, en lugar de caer por completo. |
| **Identificador de correlación** | Valor que acompaña una petición por todos los servicios que la atienden, para poder reconstruir su recorrido. |
| **Rastreo distribuido** | Técnica de observabilidad que sigue una petición a través de varios servicios, midiendo cada tramo. |
| **Prueba de contrato** | Verificación automática de que un servicio sigue cumpliendo lo que su contrato promete. |

---

## 10. Ejercicio (trabajo independiente, 1 h)

Para **su caso empresarial** de la Actividad 2:

1. **Dibuje las flechas.** Identifique al menos tres servicios y las dependencias entre
   ellos. Para cada flecha indique si es síncrona o asíncrona, y **justifique la elección con
   el criterio del §6.3**: ¿se necesita el resultado para responder?

2. **Enumere los recursos.** Escriba las rutas de la API pública de uno de esos servicios,
   respetando el §3.1: sustantivos, sin verbos en la ruta.

3. **Asigne los códigos.** Para la operación de creación más importante, liste qué devuelve
   en cada caso: éxito, petición mal formada, recurso referido inexistente, dependencia
   caída. Use la tabla del §3.3.

4. **Encuentre la operación peligrosa.** Identifique una operación no idempotente cuyo
   reintento causaría daño real al negocio. Diga qué daño, y cómo lo evitaría.

5. **Ordene los tiempos de espera.** Proponga un valor para cada flecha del punto 1,
   respetando la regla del §7.3. Justifique el del borde.

Este ejercicio es el borrador del apartado de arquitectura del informe de la Actividad 6.

---

## 11. Referencias

**Fuentes primarias**

- Fielding, R. T. (2000). *Architectural Styles and the Design of Network-based Software
  Architectures* [tesis doctoral]. University of California, Irvine.
  https://ics.uci.edu/~fielding/pubs/dissertation/top.htm
- Fielding, R., Nottingham, M. y Reschke, J. (2022). *HTTP Semantics* (RFC 9110). IETF.
  https://www.rfc-editor.org/rfc/rfc9110.html
- OpenAPI Initiative. (2021). *OpenAPI Specification v3.1.0*.
  https://spec.openapis.org/oas/latest.html

**Libros**

- Nygard, M. T. (2018). *Release It! Design and Deploy Production-Ready Software* (2.ª ed.).
  Pragmatic Bookshelf. — Origen del interruptor de corte y del catálogo de patrones de
  estabilidad.
- Newman, S. (2021). *Building Microservices: Designing Fine-Grained Systems* (2.ª ed.).
  O'Reilly. — Capítulos 4 y 5: comunicación entre microservicios.
- Richardson, C. (2018). *Microservices Patterns*. Manning. — Patrones de comunicación,
  idempotencia y Saga.

**Documentación técnica**

- Kubernetes. *DNS for Services and Pods*.
  https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/
- nginx. *Module ngx_http_proxy_module*.
  https://nginx.org/en/docs/http/ngx_http_proxy_module.html
- Stripe. *Idempotent Requests*. https://docs.stripe.com/api/idempotent_requests —
  Referencia de industria sobre claves de idempotencia.

**Lectura breve recomendada**

- Rotem-Gal-Oz, A. *Fallacies of Distributed Computing Explained*.
  https://www.rgoarchitects.com/Files/fallacies.pdf

---

| ← | Semana 6 | → |
|---|---|---|
| [Guía de la semana](README.md) | **Bloque conceptual** | [Laboratorio 03](03-laboratorio-03-comunicacion.md) |
