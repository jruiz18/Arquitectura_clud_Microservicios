# Recursos — Semana 6

**Unidad 3 · APIs REST y comunicación entre microservicios**

## Lectura obligatoria

| # | Referencia | Qué leer | Tiempo |
|---|---|---|---|
| 1 | Newman, S. (2021). *Building Microservices* (2.ª ed.). O'Reilly. | Capítulo 4, «Microservice Communication Styles», completo. | 60 min |
| 2 | Rotem-Gal-Oz, A. *Fallacies of Distributed Computing Explained*. [PDF](https://www.rgoarchitects.com/Files/fallacies.pdf) | Las ocho falacias. Son 10 páginas. | 25 min |
| 3 | Stripe. *Idempotent Requests*. [Documentación](https://docs.stripe.com/api/idempotent_requests) | La página completa. Es la referencia de industria. | 10 min |

> La tercera es deliberadamente una fuente de producto y no académica. Conviene ver cómo una
> empresa que mueve dinero real documenta la idempotencia a sus clientes.

## Lectura complementaria

| Referencia | Para qué |
|---|---|
| Fielding, R. T. (2000). *Architectural Styles and the Design of Network-based Software Architectures* [tesis]. [Capítulo 5](https://ics.uci.edu/~fielding/pubs/dissertation/rest_arch_style.htm) | La definición original de REST, de primera mano. Útil para ver cuánto se ha desvirtuado el término. |
| Nygard, M. T. (2018). *Release It!* (2.ª ed.). Pragmatic Bookshelf. | Capítulos 4 y 5: antipatrones de estabilidad y patrones de estabilidad. Origen del interruptor de corte. |
| Richardson, C. (2018). *Microservices Patterns*. Manning. | Capítulos 3 y 8: comunicación, Saga y consistencia entre servicios. |
| RFC 9110, *HTTP Semantics*. [IETF](https://www.rfc-editor.org/rfc/rfc9110.html) | Secciones 9 (métodos) y 15 (códigos de estado). Es la norma, no una interpretación. |

## Documentación técnica de consulta

| Tema | Enlace |
|---|---|
| OpenAPI 3.1, especificación | https://spec.openapis.org/oas/latest.html |
| Editor OpenAPI en el navegador | https://editor.swagger.io |
| DNS de Services y Pods en Kubernetes | https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/ |
| ConfigMap | https://kubernetes.io/docs/concepts/configuration/configmap/ |
| nginx, módulo proxy | https://nginx.org/en/docs/http/ngx_http_proxy_module.html |
| nginx, variables integradas (`$request_id`) | https://nginx.org/en/docs/http/ngx_http_core_module.html#variables |
| Patrón API Gateway | https://microservices.io/patterns/apigateway.html |
| Patrón Circuit Breaker | https://microservices.io/patterns/reliability/circuit-breaker.html |

## Herramientas que conviene tener a mano

| Herramienta | Para qué | Instalación |
|---|---|---|
| `kubectl` | Ya instalado desde la Semana 3 | — |
| Un clúster local | minikube, kind o Docker Desktop | Ya instalado desde la Semana 3 |
| `curl` | Probar las APIs. En Windows, `curl.exe` | Ya viene con Windows 10 y posteriores |
| Editor Swagger | Ver el contrato como documentación | Nada: es web, https://editor.swagger.io |
| `jq` *(opcional)* | Leer JSON cómodamente en la terminal | https://jqlang.github.io/jq/ |

> **Sobre `jq`.** No es obligatorio y el laboratorio no lo usa, pero una vez instalado cuesta
> volver atrás. Con él, `curl -s http://puerta:8080/api/pedidos | jq '.total'` saca el dato
> directo.

## Material de clase

| Pieza | Enlace |
|---|---|
| Bloque conceptual de la semana | [01-apis-rest-y-comunicacion.md](01-apis-rest-y-comunicacion.md) |
| Laboratorio 03, guía paso a paso | [03-laboratorio-03-comunicacion.md](03-laboratorio-03-comunicacion.md) |
| Código y manifiestos | [laboratorio-03/](laboratorio-03/) |
| Contrato de la API | [laboratorio-03/contrato.yaml](laboratorio-03/contrato.yaml) |
| Glosario del módulo | [../../recursos/glosario.md](../../recursos/glosario.md) |

## Para las actividades de esta semana

**Actividad 4 · Tarea 2** (ABP Paso 2). Evalúa el contenido de la
[Semana 5](../../unidad-2/semana-05/README.md), no el de esta. La bibliografía que necesita
es la de la Unidad 2. Ver su [ficha](../../actividades/actividad-4-tarea-2.md).

**Actividad 5 · Cuestionario 3.** Cubre el bloque conceptual de esta semana, más los
laboratorios anteriores. Ver [qué repasar](../../actividades/actividad-5-cuestionario-3.md).

## Lo que esta semana deja fuera, a propósito

Para que no se confunda la ausencia con el olvido:

| Tema | Por qué no está |
|---|---|
| gRPC y Protocol Buffers | Alternativa seria a REST entre servicios internos, pero añade compilación de esquemas y oscurecería el concepto. Se menciona en el §3 del bloque conceptual. |
| Mensajería real (Kafka, RabbitMQ) | Exige operar un intermediario. La comunicación asíncrona se trata conceptualmente en el §6, sin laboratorio. |
| Malla de servicios (Istio, Linkerd) | Implementa tiempos de espera, reintentos e interruptores **sin tocar el código**. Es la evolución natural de lo que hoy se hace a mano, y queda para módulos posteriores. |
| GraphQL | Otro modelo de API, con otros problemas. Fuera del alcance del PAC. |
| Autenticación y autorización | La puerta es el sitio donde se implementa, pero el tema exige su propio espacio. Se nombra en el §7.1. |

> La malla de servicios merece una nota: cuando en el laboratorio escriba a mano un tiempo de
> espera y un contador de reintentos, está implementando a mano lo que una malla hace por
> configuración. Hacerlo a mano una vez es la mejor forma de entender qué resuelve la malla.
