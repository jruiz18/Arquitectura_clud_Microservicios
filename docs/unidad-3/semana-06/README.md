# Semana 6 — Laboratorio: comunicación entre microservicios

**Unidad 3 · RAE 3 · Semana de laboratorio · 6 h HTD + 12 h HTI**

## Propósito de la semana

Hasta aquí ha habido **un** servicio replicado. Esta semana deja de estar solo: aparecen tres
servicios más y, con ellos, todos los problemas que no existen cuando el código vive en un
solo proceso. Una llamada entre servicios puede tardar, puede fallar a medias y puede
responder algo inesperado.

Y se paga la deuda de la Semana 2: **el contador de visitas deja de fragmentarse entre
réplicas.**

> **El laboratorio de esta semana es el proyecto de la Actividad 6**, no un ensayo previo. No
> hay un proyecto aparte que empiece después ni un segundo laboratorio en la Semana 7: es este
> mismo, continuado en sus pasos 13 a 20. La tabla del encabezado del laboratorio asocia cada
> paso con el apartado del informe que alimenta.

## Agenda de la sesión (6 h)

| Bloque | Duración | Contenido |
|---|---|---|
| **Conceptual** | 2 h | [APIs REST y comunicación entre microservicios](01-apis-rest-y-comunicacion.md) |
| **Laboratorio** | 3 h | [Laboratorio 03, pasos 0 a 11](03-laboratorio-03-comunicacion.md) |
| **Cierre** | 1 h | Paso 12: encontrar el defecto que queda · planteamiento de la Actividad 6 |

El paso 12 se completa en el trabajo independiente. **Los pasos 13 a 20 son la Semana 7**, y se
hacen sobre este mismo sistema sin volver a construirlo.

## Material de la semana

| # | Documento | Qué es |
|---|---|---|
| 01 | [APIs REST y comunicación](01-apis-rest-y-comunicacion.md) | Bloque conceptual: REST, idempotencia, contratos, patrones de resiliencia |
| 03 | [Laboratorio 03](03-laboratorio-03-comunicacion.md) | Práctica guiada de 21 pasos. **Esta semana son los pasos 0 a 12**; los pasos 13 a 20 son la Semana 7 |
| — | [laboratorio-03/](laboratorio-03/) | Código de los cuatro servicios, manifiestos y contrato OpenAPI |
| 04 | [Recursos](04-recursos.md) | Lecturas obligatorias y complementarias |

## Lo que se construye

```mermaid
flowchart LR
    U["curl"] -->|"puerto 30080"| P["<b>puerta</b><br/>nginx"]
    P -->|"/api/productos<br/>/api/visitas"| C["<b>catalogo</b><br/>3 réplicas"]
    P -->|"/api/pedidos"| D["<b>pedidos</b><br/>2 réplicas"]
    C -->|"¿cuántas visitas?"| N["<b>contador</b><br/>1 réplica"]
    D -->|"¿existe el producto?"| C
```

Cuatro servicios, siete pods, **una sola dirección pública**. Los tres servicios internos
dejan de estar expuestos al exterior.

## Contenidos

**Bloque conceptual (2 h)**

- Lo que cambia al cruzar la red: una llamada local frente a una llamada a otro servicio.
- Las ocho falacias de la computación distribuida, con el laboratorio como referente.
- Diseño de APIs REST: recursos, verbos, métodos seguros e idempotentes, códigos de estado.
- La distinción 404 / 500 / 503, y por qué confundirlas rompe a los clientes.
- Idempotencia y claves de idempotencia.
- Contratos con OpenAPI: qué cambios rompen a un consumidor y qué cambios no.
- Versionado de APIs.
- Comunicación síncrona frente a asíncrona: cuándo cada una.
- Patrones: puerta de entrada, descubrimiento de servicios, tiempo de espera, reintento,
  interruptor de corte, correlación.
- Integración y entrega continua con cuatro artefactos en lugar de uno.

**Laboratorio 03 (3 h + 12 h HTI)**

- Construir y desplegar cuatro servicios con una puerta de entrada única.
- Comprobar que el contador ya no se fragmenta, y medir qué costó el arreglo.
- Crear un pedido que exige que dos servicios se hablen.
- Ver el descubrimiento por nombre: borrar pods, cambiar todas las IP, y que siga funcionando.
- Provocar la caída de una dependencia y observar degradación parcial.
- Medir con cronómetro el efecto de un tiempo de espera.
- **Duplicar un pedido con un reintento**, y después impedirlo con una clave de idempotencia.
- Rastrear una petición por los registros de tres servicios.
- Verificar que el contrato OpenAPI no miente.
- Encontrar los dos defectos que quedan sin arreglar.

## Qué se evalúa esta semana

**Actividad 5 · Cuestionario 3** (individual). Cubre el bloque conceptual de esta semana más
los laboratorios anteriores. Ver [ficha](../../actividades/actividad-5-cuestionario-3.md).

**Actividad 4 · Tarea 2 — ABP Paso 2** (colaborativa). Evalúa el contenido de la
[Semana 5](../../unidad-2/semana-05/README.md) y se entrega al cierre de esta semana.
Ver [ficha](../../actividades/actividad-4-tarea-2.md).

> Las dos entregas no compiten: una es un cuestionario autocalificable y la otra es el
> informe que el equipo redacta durante el trabajo independiente.

## Antes de la clase

| Requisito | Comprobación |
|---|---|
| Docker funcionando | `docker ps` devuelve una tabla |
| Un clúster local | `kubectl get nodes` muestra un nodo `Ready` |
| Saber qué clúster es | Anote lo que diga `kubectl config current-context` |
| Lectura 1 y 2 de [recursos](04-recursos.md) | Capítulo 4 de Newman y las ocho falacias |

> Si el clúster del Laboratorio 02 sigue desplegado, el laboratorio de hoy se encarga de
> limpiar lo que estorbe. No hace falta borrar nada por adelantado.

## Trabajo independiente (12 h)

| Dedicación | Horas |
|---|---|
| Lecturas obligatorias de [recursos](04-recursos.md) | 2 h |
| Completar el paso 12 del laboratorio | 2 h |
| Responder por escrito las preguntas 1 a 13 del paso 20 | 3 h |
| Ejercicio del §10 del bloque conceptual, sobre su caso | 1 h |
| Redacción de la Actividad 4 con el equipo | 3 h |
| Cuestionario 3 | 1 h |

## Conexión con lo que sigue

Al terminar la semana hay una aplicación distribuida que funciona en un clúster local, con
dos defectos conocidos y documentados. La **[Semana 7](../semana-07/README.md)** continúa el
**mismo laboratorio** en sus pasos 13 a 20: mide lo que consume, lo asegura, lo costea y lo
saca de la máquina del estudiante. Y es la semana en que se entrega la Actividad 6.

> **No borre nada al terminar hoy.** El paso 19 (limpieza) es el final del laboratorio
> completo, no el final de la semana. La Semana 7 empieza con los siete pods corriendo.

## Referencias

[Bibliografía de la Unidad 3](../../00-programa/05-bibliografia.md)
