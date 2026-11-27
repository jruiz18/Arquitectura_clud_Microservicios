# Glosario del módulo

Términos que se van incorporando a medida que avanzan las unidades.

## Unidad 1

| Término | Definición |
|---|---|
| **Computación en la nube** | Modelo de acceso ubicuo, bajo demanda y por red a un pool compartido de recursos configurables, rápidamente aprovisionables y liberables con mínima gestión (NIST SP 800-145). |
| **Autoservicio bajo demanda** | Capacidad de aprovisionar recursos de forma unilateral, sin interacción humana con el proveedor. |
| **Acceso amplio por red** | Disponibilidad de las capacidades a través de la red mediante mecanismos estándar. |
| **Agrupación de recursos** | Modelo multiinquilino en que los recursos del proveedor se asignan dinámicamente entre consumidores. |
| **Elasticidad rápida** | Aprovisionamiento y liberación automáticos de recursos siguiendo la demanda, en ambos sentidos. |
| **Servicio medido** | Medición, control y reporte del consumo como base de la facturación y la transparencia. |
| **Escalabilidad** | Capacidad del sistema de atender más carga añadiendo recursos. |
| **Escalamiento horizontal** | Añadir instancias del mismo componente. |
| **Escalamiento vertical** | Aumentar los recursos de una instancia existente. |
| **Multitenencia** | Un conjunto de recursos físicos sirve a múltiples clientes lógicamente aislados. |
| **Región** | Área geográfica donde el proveedor opera centros de datos. |
| **Zona de disponibilidad** | Conjunto de centros de datos aislados dentro de una región, con fallos independientes. |
| **Hipervisor** | Capa que virtualiza el hardware y permite ejecutar múltiples sistemas operativos huésped. |
| **Contenedor** | Unidad de empaquetado que aísla una aplicación y sus dependencias compartiendo el kernel del anfitrión. |
| **Imagen** | Artefacto inmutable y versionado del que se instancian contenedores. |
| **Capa** | Cada paso de construcción de una imagen; permite caché y reutilización. |
| **Responsabilidad compartida** | Reparto de obligaciones de seguridad y operación entre proveedor y cliente, variable según el modelo de servicio. |
| **Vendor lock-in** | Dependencia tecnológica que eleva el costo de migrar de proveedor. |
| **Aplicación sin estado** | Aplicación que no conserva información entre peticiones en la memoria o el disco de la instancia. |
| **Estado conversacional** | Información que un proceso servidor conserva en su propia memoria entre peticiones sucesivas de un mismo cliente. |
| **Afinidad de sesión** | Forzar que cada cliente vuelva siempre a la misma instancia. Sostiene el estado conversacional a costa del reparto de carga y de la tolerancia a fallos. |
| **API** | Conjunto de operaciones que un componente expone, con sus formatos de entrada y salida y sus condiciones de error. Es el contrato, no una dirección. |
| **Endpoint** | Punto concreto donde una operación de una API está disponible: un verbo más una ruta. Una API tiene muchos endpoints. |
| **Recurso** | Entidad del dominio que una API expone y sobre la que operan los verbos. No es un archivo en disco. |
| **JSON** | *JavaScript Object Notation*. Formato de intercambio de datos basado en texto: colecciones de pares clave/valor y listas ordenadas de valores (RFC 8259). |
| **curl** | *Client URL*. Cliente HTTP de línea de comandos que emite peticiones y muestra la respuesta sin interpretarla. |
| **Puerto** | Número que identifica a qué proceso de una máquina va dirigida una petición. Un contenedor tiene su propio espacio de puertos. |
| **Proxy inverso** | Componente que recibe peticiones en nombre de uno o varios servidores que están detrás y las reenvía. El cliente no sabe cuántos hay ni cuál lo atendió. |
| **nginx** | Servidor web y proxy inverso de código abierto. Cumple tres papeles: entregar archivos, reenviar peticiones y repartir carga entre varias copias. |
| **Repartidor de carga** | Componente que distribuye las peticiones entrantes entre N copias de un servicio. |
| **Namespaces** | Mecanismo del kernel que determina qué ve un proceso: qué archivos, qué red, qué otros procesos. Base del aislamiento del contenedor. |
| **cgroups** | Mecanismo del kernel que limita cuánto consume un proceso: CPU, memoria, entrada y salida. |
| **Orquestación** | Gestión automatizada del ciclo de vida de contenedores sobre un conjunto de máquinas, a partir de un estado deseado declarado. |
| **Estado deseado declarado** | Descripción del resultado que se quiere («tres copias de este servicio»). El orquestador compara el estado real con él y corrige la diferencia. |
| **Monolito distribuido** | Sistema partido en servicios que, sin embargo, deben desplegarse coordinadamente. Acumula los costos de ambos modelos sin las ventajas de ninguno. |
| **Consistencia eventual** | Garantía de que los datos de varios servicios convergerán, pero no de inmediato. Es la contrapartida de dar a cada servicio su propio almacén. |
| **Idempotencia** | Propiedad de una operación cuya ejecución repetida produce el mismo efecto que una sola. Permite reintentar sin duplicar. |
| **Contexto acotado** | Ámbito dentro del cual un término del negocio tiene un significado único. Señala una frontera natural entre servicios. |

> El glosario de la Unidad 1 cubre los dos ejes de la Semana 1 —fundamentos cloud y
> principios de microservicios— más el vocabulario del Laboratorio 01.

## Unidad 2

> Se completa en las semanas 4 y 5.

## Unidad 3

> Se completa en las semanas 6 a 8.
