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
| **Monolito** | Aplicación desplegada como una sola unidad: un artefacto, un proceso, un almacén de datos. |
| **Monolito modular** | Monolito con fronteras internas explícitas entre módulos. Su modularidad es una convención, no una restricción del despliegue. |
| **Microservicio** | Servicio desplegable de forma independiente, modelado alrededor de un dominio de negocio, que se comunica por red mediante contratos explícitos. |
| **Autonomía de despliegue** | Capacidad de poner en producción una versión nueva de un servicio sin desplegar ningún otro ni coordinar con otro equipo. Criterio decisivo del estilo. |
| **Base de datos por servicio** | Principio según el cual cada servicio es el único que accede a su almacén de datos. |
| **Capacidad de negocio** | Actividad que la organización reconoce y nombra: facturar, despachar, autenticar. Criterio de descomposición recomendado. |
| **Lenguaje ubicuo** | Vocabulario compartido entre expertos del dominio y desarrolladores dentro de un contexto acotado. |
| **Acoplamiento de implementación** | Dependencia de un servicio respecto de la estructura interna de otro, como su esquema de datos. El más dañino de los cuatro tipos. |
| **Acoplamiento temporal** | Dependencia que obliga a un servicio a esperar la respuesta de otro para poder responder. |
| **Acoplamiento de despliegue** | Necesidad de desplegar dos o más servicios al mismo tiempo. Niega la autonomía de despliegue. |
| **Acoplamiento de dominio** | Dependencia respecto de los conceptos de negocio de otro servicio. Inevitable y aceptable: es el único que debería quedar. |
| **Ley de Conway** | La estructura de un sistema reproduce la estructura de comunicación de la organización que lo construye (Conway, 1968). |
| **Falacias de la computación distribuida** | Ocho supuestos falsos sobre la red —que es confiable, que la latencia es cero, que es segura…— formulados por Deutsch (1994). |
| **Teorema CAP** | Ante una partición de red, un sistema distribuido debe elegir entre consistencia y disponibilidad. No es «elija dos de tres». |
| **Compromiso en dos fases** (2PC) | Protocolo de transacción distribuida. Se evita por bloqueo de recursos, punto único de fallo y falta de escalabilidad. |
| **Saga** | Secuencia de transacciones locales, cada una con su transacción compensatoria, que sustituye a una transacción distribuida. |
| **Transacción compensatoria** | Operación que contrarresta el efecto de otra ya confirmada. No la deshace: deja huella visible para el negocio. |
| **Higuera estranguladora** (*strangler fig*) | Patrón de migración incremental: extraer capacidades de un monolito y redirigir su tráfico, en lugar de reescribir. |
| **Monolito primero** | Recomendación de iniciar con un monolito modular y extraer servicios cuando un dolor concreto lo justifique (Fowler, 2015). |
| **Carga cognitiva** | Cantidad de sistema que un equipo puede sostener mentalmente. Límite práctico al número de servicios por equipo. |
| **Monolito distribuido** | Sistema partido en servicios que, sin embargo, deben desplegarse coordinadamente. Acumula los costos de ambos modelos sin las ventajas de ninguno. |
| **Consistencia eventual** | Garantía de que los datos de varios servicios convergerán, pero no de inmediato. Es la contrapartida de dar a cada servicio su propio almacén. |
| **Idempotencia** | Propiedad de una operación cuya ejecución repetida produce el mismo efecto que una sola. Permite reintentar sin duplicar. |
| **Contexto acotado** | Ámbito dentro del cual un término del negocio tiene un significado único. Señala una frontera natural entre servicios. |

> El glosario de la Unidad 1 cubre los dos ejes de la Semana 1 —fundamentos cloud y
> principios de microservicios— más el vocabulario de los Laboratorios 01 y 02. Las
> definiciones extensas, con su justificación y sus fuentes, están en
> [§8 del eje 1](../unidad-1/semana-01/01-fundamentos-cloud.md) y
> [§11 del eje 2](../unidad-1/semana-01/02-microservicios.md).

## Unidad 2

Glosarios completos, con su justificación y sus fuentes, en
[§5 del eje 1](../unidad-2/semana-05/01-modelos-de-servicio-y-despliegue.md) y
[§10 del eje 2](../unidad-2/semana-05/02-arquitecturas-y-criterios-de-seleccion.md).

### Modelos de servicio y de despliegue

| Término | Definición |
|---|---|
| **IaaS** | Modelo en que el proveedor ofrece cómputo, almacenamiento y red, y el cliente gestiona desde el sistema operativo hacia arriba (NIST SP 800-145). |
| **PaaS** | Modelo en que el proveedor gestiona también el sistema operativo y el entorno de ejecución; el cliente aporta la aplicación y su configuración. |
| **SaaS** | Modelo en que el cliente usa una aplicación operada íntegramente por el proveedor, con configuración limitada. |
| **CaaS** | Contenedores gestionados: el proveedor opera el plano de control y los nodos; el cliente aporta imágenes y manifiestos. **No** está en la taxonomía de NIST. Es el modelo que este módulo practica. |
| **FaaS** | Funciones como servicio: se despliega una función y su disparador. Escala a cero. |
| **DBaaS** | Base de datos gestionada: el proveedor opera motor, respaldos y réplicas. |
| **Nube pública** | Infraestructura abierta al público general, propiedad y operación del proveedor. |
| **Nube privada** | Infraestructura de uso exclusivo de una organización, en sus instalaciones o alojada por un tercero. |
| **Nube comunitaria** | Uso exclusivo de una comunidad de organizaciones con intereses compartidos. Está en NIST y suele omitirse. |
| **Nube híbrida** | Composición de dos o más modelos de despliegue **distintos**, unidos por tecnología que permite portabilidad de datos y aplicaciones. |
| **Multinube** | Uso simultáneo de **varios proveedores públicos**. No es un modelo de NIST. |
| **Mínimo común denominador** | Capacidades disponibles en todos los proveedores usados; límite efectivo de una carga multinube. |
| **Portabilidad efectiva** | Capacidad real de mover una carga, medida en costo de salida, ventana de parada y código a reescribir. |
| **Residencia de datos** | Exigencia sobre la ubicación geográfica en que los datos pueden almacenarse y tratarse. |
| **Transferencia internacional de datos** | Envío de datos personales a un responsable situado en otro país. Regulada por la Ley 1581 de 2012, título VIII. |
| **Datos sensibles** | Categoría con régimen reforzado: salud, biometría, origen étnico, convicciones, orientación política y sexual. |
| **Arranque en frío** (*cold start*) | Latencia añadida de la primera petición a una función sin instancia activa. |

### Arquitecturas, patrones y criterios

| Término | Definición |
|---|---|
| **Arquitectura de referencia** | Solución documentada y reutilizable para una clase de problema, con sus componentes, relaciones y razones. No es un diagrama para copiar. |
| **Marco de buena arquitectura** | Preguntas de evaluación organizadas por pilares: fiabilidad, seguridad, costos, operación, desempeño y sostenibilidad. |
| **Patrón** | Solución conocida a un problema recurrente en un contexto, **con sus consecuencias**. Sin el problema, es complejidad gratuita. |
| **Backend for Frontend (BFF)** | Una puerta de entrada por tipo de cliente, adaptada a sus necesidades. |
| **Mamparo** (*bulkhead*) | Aislamiento de recursos por dependencia, para que la saturación de una no agote las demás. |
| **Composición por API** | Resolver una consulta que cruza servicios llamándolos y combinando sus respuestas. Suma latencia y multiplica disponibilidad. |
| **Bandeja de salida transaccional** | Escribir el evento en una tabla propia dentro de la misma transacción que el dato, y publicarlo después desde ahí. |
| **CQRS** | Separación del modelo de escritura y el de lectura, sincronizados de forma asíncrona. Implica consistencia eventual entre ambos. |
| **Abastecimiento de eventos** (*event sourcing*) | Almacenar la secuencia de eventos como fuente de verdad y derivar el estado reproduciéndolos. Choca con el derecho de supresión de datos personales. |
| **Proyección** | Vista derivada del estado, construida a partir de los eventos. |
| **RTO** | Objetivo de tiempo de recuperación: cuánto puede tardar el servicio en volver. |
| **RPO** | Objetivo de punto de recuperación: cuántos datos, medidos en tiempo, se puede perder. |
| **Disponibilidad en serie** | Disponibilidad de una cadena de dependencias; se multiplica y por tanto **disminuye**. |
| **Disponibilidad en paralelo** | Disponibilidad con réplicas **independientes**; se compensa y por tanto aumenta. |
| **Mínimo privilegio** | Cada componente tiene exactamente los permisos que necesita y ninguno más. |
| **Defensa en profundidad** | Varios controles independientes, de modo que el fallo de uno no abra el sistema. |
| **Costo total de propiedad (TCO)** | Costo completo de una opción, incluidas las horas de ingeniería y el costo de salida. |
| **Análisis de sensibilidad** | Comprobación de si la decisión cambia al variar los pesos de los criterios. |
| **ADR** | Registro de decisión arquitectónica: documento corto con contexto, decisión y **consecuencias positivas y negativas**. |

## Unidad 3

Términos seleccionados de las semanas 6 y 7. Los glosarios completos —21 y 34 términos— están
en [§12 de la Semana 6](../unidad-3/semana-06/01-apis-rest-y-comunicacion.md) y
[§11 de la Semana 7](../unidad-3/semana-07/01-observabilidad-y-recursos.md).

### Comunicación entre servicios (Semana 6)

| Término | Definición |
|---|---|
| **REST** | Estilo arquitectónico para sistemas distribuidos basado en recursos identificados por URI y manipulados con los métodos de HTTP (Fielding, 2000). |
| **Método seguro** | Método HTTP que no modifica el estado del servidor: `GET`, `HEAD`, `OPTIONS`. |
| **Método idempotente** | Método cuya repetición produce el mismo estado final: `GET`, `PUT`, `DELETE`. `POST` no lo es. |
| **OpenAPI** | Especificación estándar para describir una API HTTP en un documento legible por personas y por máquinas. |
| **Contrato** | Descripción publicada y versionada de lo que una API ofrece. Lo único que un consumidor puede conocer de un servicio. |
| **API Gateway** | Punto único de entrada que enruta las peticiones a los servicios internos, que quedan sin exponer. |
| **Descubrimiento de servicios** | Mecanismo por el que un servicio localiza a otro sin conocer su dirección. En Kubernetes, el DNS del clúster. |
| **Tiempo de espera** (*timeout*) | Límite de duración de una llamada remota. Sin él, un servicio lento bloquea a quien lo llama indefinidamente. |
| **Retroceso exponencial** (*exponential backoff*) | Estrategia de reintento que duplica la espera entre intentos, con una componente aleatoria, para no sincronizar a todos los clientes. |
| **Tormenta de reintentos** | Agravamiento de una caída por el efecto acumulado de los reintentos de todos los clientes a la vez. |
| **Interruptor de circuito** (*circuit breaker*) | Mecanismo que deja de llamar a una dependencia caída tras N fallos, y la vuelve a probar al cabo de un tiempo (Nygard). |
| **Fallo en cascada** | Propagación de la caída de un servicio a quienes dependen de él, y de ahí al sistema entero. |
| **Degradación parcial** | Diseño en que la caída de una dependencia hace fallar una función y no el sistema completo. |
| **Identificador de correlación** | Valor único que acompaña a una petición por todos los servicios que la atienden, y permite reconstruir su recorrido. |
| **Clave de idempotencia** | Identificador que el cliente envía para que el servidor reconozca un reintento y no duplique el efecto. |
| **Entrega al menos una vez** | Garantía de mensajería que admite duplicados. Exige que el receptor sea idempotente. |

### Observabilidad y recursos (Semana 7)

| Término | Definición |
|---|---|
| **Observabilidad** | Propiedad de un sistema que permite entender su estado interno desde las señales que emite, incluidas preguntas no previstas al diseñarlo. |
| **Monitoreo** | Vigilancia de un conjunto predefinido de indicadores con umbrales de alarma. No es lo mismo que observabilidad. |
| **Registro estructurado** | Registro emitido como objetos con campos fijos, normalmente un JSON por línea. Consultable, no solo legible. |
| **Métrica** | Valor numérico agregado en el tiempo, con etiquetas que lo clasifican. |
| **Counter** | Métrica que solo aumenta; se reinicia a cero si el proceso reinicia. Sirve para calcular tasas. |
| **Gauge** | Métrica que puede subir y bajar. Representa un valor instantáneo. |
| **Percentil** (p95, p99) | Valor por debajo del cual queda un porcentaje de las observaciones. Revela los casos lentos que la media esconde. |
| **Cardinalidad** | Número de combinaciones distintas de etiquetas de una métrica. |
| **Explosión de cardinalidad** | Crecimiento descontrolado de series por usar etiquetas de valores ilimitados, como un identificador. Causa habitual de caída del sistema de métricas. |
| **Rastreo distribuido** | Reconstrucción del recorrido de una petición por todos los servicios que la atendieron, con el tiempo de cada tramo. |
| **`requests`** | Recursos que el nodo reserva para un pod. Determinan dónde se puede planificar y se cuentan como ocupados, se usen o no. |
| **`limits`** | Techo de consumo de un contenedor. Superar el de CPU ralentiza; superar el de memoria mata el proceso. |
| **`OOMKilled`** | Terminación de un contenedor por el kernel al superar su límite de memoria. |
| **HPA** | *HorizontalPodAutoscaler*. Ajusta el número de réplicas según una métrica, comparada contra un porcentaje de las `requests`. |
| **Ventana de estabilización** | Periodo de observación antes de aplicar un cambio de escala. Deliberadamente asimétrica: corta al subir, larga al bajar. |
| **Oscilación** (*flapping*) | Subidas y bajadas repetidas del número de réplicas por reaccionar demasiado rápido. Cuesta más que el exceso de capacidad que evita. |
| **Egress** | Datos que salen de la nube hacia internet. Se facturan por gigabyte; la entrada, casi siempre, no. |
| **Recurso huérfano** | Recurso que se sigue facturando aunque ya no esté asociado a nada en uso: un balanceador sin servicio, un disco sin pod, una IP reservada. |
| **Fallar cerrado** | Diseño en el que, ante la ausencia de una condición de seguridad, la operación se deniega en lugar de permitirse. |
| **Secret** | Objeto de Kubernetes para datos sensibles. Está codificado en base64, **no cifrado**, salvo que el administrador configure el cifrado en reposo. |
