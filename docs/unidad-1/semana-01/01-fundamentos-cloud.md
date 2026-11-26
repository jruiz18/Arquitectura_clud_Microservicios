# Fundamentos y características de la computación en la nube

**Semana 1 · Unidad 1 · RAE 1**

---

## 1. El problema antes de la solución

Una organización que opera su propio centro de datos enfrenta una decisión incómoda cada vez
que debe dimensionar infraestructura: **comprar para el pico o comprar para el promedio**.

- Si compra para el pico, paga durante todo el año una capacidad que solo usa unos días.
- Si compra para el promedio, el servicio se degrada o cae justo cuando más se usa.

A esto se suma que la compra es lenta —cotización, aprobación, entrega, instalación,
configuración— y que la decisión es difícil de revertir: el hardware ya comprado no se
devuelve.

```mermaid
flowchart LR
    subgraph TRAD["Centro de datos tradicional"]
        direction TB
        T1["Capacidad fija comprada<br/>por adelantado"] --> T2["Sobrecapacidad<br/>la mayor parte del tiempo"]
        T1 --> T3["Saturación<br/>en los picos"]
    end
    subgraph CLOUD["Computación en la nube"]
        direction TB
        C1["Capacidad solicitada<br/>cuando se necesita"] --> C2["Se paga<br/>lo consumido"]
        C1 --> C3["Se libera<br/>al dejar de usarse"]
    end
    TRAD -.->|"elasticidad +<br/>autoservicio"| CLOUD
```

La computación en la nube es, en esencia, la respuesta industrial a ese problema: convertir
la infraestructura de un **activo que se compra** en un **servicio que se consume**.

Es importante no quedarse en esa formulación económica. Lo que hace que la nube sea
relevante para un arquitecto de software no es que sea más barata —muchas veces no lo es—
sino que **cambia las propiedades del sustrato sobre el que corre la aplicación**, y por
tanto cambia cómo debe diseñarse la aplicación. Esa es la tesis que recorre todo el módulo.

---

## 2. Definición de referencia: el modelo NIST

La definición más usada académica e industrialmente es la del **National Institute of
Standards and Technology** de Estados Unidos (Mell y Grance, 2011, NIST SP 800-145):

> «La computación en la nube es un modelo que permite el acceso ubicuo, conveniente y bajo
> demanda a través de la red a un conjunto compartido de recursos computacionales
> configurables (por ejemplo, redes, servidores, almacenamiento, aplicaciones y servicios)
> que pueden ser rápidamente aprovisionados y liberados con un esfuerzo mínimo de gestión o
> interacción del proveedor de servicios.»

El valor de esta definición no está en la frase sino en su descomposición: NIST establece
**cinco características esenciales, tres modelos de servicio y cuatro modelos de
despliegue**. Las cinco características funcionan como criterio de clasificación: si una
infraestructura no las cumple todas, no es nube en sentido estricto, por más que esté
alojada en un proveedor externo.

```mermaid
flowchart TD
    N["Modelo NIST<br/>de computación en la nube"]
    N --> E["5 características<br/>esenciales"]
    N --> S["3 modelos<br/>de servicio"]
    N --> D["4 modelos<br/>de despliegue"]
    E --> E1["Autoservicio bajo demanda"]
    E --> E2["Acceso amplio por red"]
    E --> E3["Agrupación de recursos"]
    E --> E4["Elasticidad rápida"]
    E --> E5["Servicio medido"]
    S --> S1["IaaS"]
    S --> S2["PaaS"]
    S --> S3["SaaS"]
    D --> D1["Pública"]
    D --> D2["Privada"]
    D --> D3["Comunitaria"]
    D --> D4["Híbrida"]
```

> **Alcance de esta semana.** Aquí se estudian las **cinco características esenciales**.
> Los modelos de servicio y de despliegue son el objeto de la **Unidad 2** (semanas 4 y 5),
> donde se analizan en profundidad y con criterios de selección.

---

## 3. Las cinco características esenciales

### 3.1 Autoservicio bajo demanda (*on-demand self-service*)

El consumidor puede aprovisionar capacidad de cómputo de forma unilateral —una máquina
virtual, almacenamiento, una base de datos— **sin requerir interacción humana con el
proveedor**.

La palabra clave es *unilateral*. No hay ticket, no hay aprobación del proveedor, no hay
llamada. El aprovisionamiento ocurre por una consola web, una API o una línea de comandos,
y se completa en segundos o minutos.

**Consecuencia arquitectónica.** Si crear infraestructura es una llamada a una API,
entonces la infraestructura puede describirse como código y versionarse junto con la
aplicación. Esta característica es la que hace posible la *infraestructura como código*, y
con ella los pipelines de entrega continua que se estudian en la Unidad 3.

**Contraejemplo.** Un proveedor de hosting donde se solicita un servidor por correo y lo
entregan en 48 horas no cumple esta característica, aunque el servidor esté en un centro de
datos remoto.

### 3.2 Acceso amplio por red (*broad network access*)

Las capacidades están disponibles a través de la red y se acceden mediante **mecanismos
estándar** que promueven el uso desde plataformas heterogéneas: teléfonos, tabletas,
portátiles, estaciones de trabajo y otros sistemas.

«Mecanismos estándar» significa, en la práctica, protocolos de Internet: HTTP/HTTPS, APIs
REST o gRPC, TLS. No protocolos propietarios que exijan un cliente específico.

**Consecuencia arquitectónica.** La interfaz de todo componente es una interfaz de red. Esto
elimina de entrada la posibilidad de acoplar componentes por memoria compartida o por
llamadas locales, y obliga a pensar en **contratos de API** desde el diseño —tema central de
la Semana 6.

### 3.3 Agrupación de recursos (*resource pooling*)

Los recursos del proveedor se agrupan para servir a múltiples consumidores mediante un
modelo **multiinquilino** (*multi-tenant*), con recursos físicos y virtuales asignados y
reasignados dinámicamente según la demanda.

NIST añade un elemento que suele pasarse por alto: existe un grado de **independencia de la
ubicación**. El cliente generalmente no controla ni conoce la ubicación exacta de los
recursos, aunque sí puede especificarla a un nivel de abstracción mayor —país, región, zona
de disponibilidad.

**Consecuencias.**

- *Técnica*: la multitenencia es la razón de que la nube sea económicamente viable. También
  es el origen del fenómeno del «vecino ruidoso» (*noisy neighbour*): otro inquilino sobre
  el mismo hardware físico puede degradar el rendimiento percibido.
- *Legal y de cumplimiento*: la independencia de ubicación entra en tensión con las normas de
  residencia de datos. Es por esto que los proveedores exponen el concepto de **región** y
  permiten fijarla explícitamente.
- *De seguridad*: compartir hardware con desconocidos es un vector de amenaza propio de este
  modelo. Peña-Robayo y Moreno (2024) documentan amenazas emergentes específicas del entorno
  cloud; se profundiza en la Unidad 2.

### 3.4 Elasticidad rápida (*rapid elasticity*)

Las capacidades pueden aprovisionarse y liberarse elásticamente —en algunos casos de forma
automática— para escalar rápidamente hacia afuera y hacia adentro en proporción a la
demanda. **Para el consumidor, las capacidades disponibles aparecen como ilimitadas** y
pueden apropiarse en cualquier cantidad y en cualquier momento.

Conviene distinguir dos conceptos que suelen confundirse:

| Concepto | Definición | Ejemplo |
|---|---|---|
| **Escalabilidad** | Capacidad del sistema de atender más carga añadiendo recursos | Pasar de 2 a 10 servidores para soportar 5× de tráfico |
| **Elasticidad** | Capacidad de hacerlo **automáticamente y en ambos sentidos**, siguiendo la demanda | Pasar de 2 a 10 servidores en el pico y volver a 2 cuando baja |

Y dos formas de escalar:

```mermaid
flowchart LR
    subgraph V["Escalamiento vertical (scale up)"]
        direction TB
        V1["1 instancia<br/>2 vCPU / 4 GB"] --> V2["1 instancia<br/>16 vCPU / 64 GB"]
    end
    subgraph H["Escalamiento horizontal (scale out)"]
        direction TB
        H1["1 instancia"] --> H2["N instancias<br/>tras un balanceador"]
    end
```

| | Vertical | Horizontal |
|---|---|---|
| Qué se hace | Agrandar la instancia | Añadir instancias |
| Límite | El tamaño máximo de máquina disponible | Teóricamente ninguno |
| Requiere cambiar la aplicación | Normalmente no | **Sí: la aplicación debe poder ejecutarse en N copias** |
| Efecto sobre la disponibilidad | Punto único de fallo | Tolerancia a fallo de instancia |
| Interrupción | Suele requerir reinicio | Sin interrupción |

**Esta es la bisagra conceptual del módulo.** La elasticidad real exige escalamiento
horizontal, y el escalamiento horizontal exige que la aplicación **no guarde estado en la
instancia**: si la petición siguiente puede caer en otra copia, no puede haber sesión en
memoria local, ni archivos subidos al disco del servidor, ni contadores en variables de
instancia. Una aplicación que no cumple esto no puede escalar elásticamente, por más nube
que haya debajo.

De aquí se desprende directamente el interés por los microservicios: son una forma de
organizar el sistema para que sus partes puedan replicarse, desplegarse y escalar de manera
independiente. Es el tema de la Semana 2.

### 3.5 Servicio medido (*measured service*)

Los sistemas cloud controlan y optimizan automáticamente el uso de recursos mediante
capacidades de medición apropiadas al tipo de servicio: almacenamiento, procesamiento, ancho
de banda, cuentas de usuario activas. El uso puede monitorearse, controlarse y reportarse,
dando **transparencia** tanto al proveedor como al consumidor.

**Consecuencias.**

- El costo se vuelve una **métrica de ingeniería observable en tiempo real**, no una cifra
  que aparece en el presupuesto anual. Una decisión de diseño tiene un precio medible.
- La medición es la base de la facturación por consumo y, con ella, de la disciplina de
  gestión de costos (*FinOps*).
- Para el estudiante esto tiene una traducción inmediata y práctica: **lo que deje
  encendido, se cobra**. La gestión responsable de los recursos de infraestructura es
  precisamente el objeto del RAE 3 y se evalúa en la Actividad 6.

### 3.6 Lista de verificación

Use este cuadro para clasificar cualquier infraestructura:

| Característica | Pregunta de verificación |
|---|---|
| Autoservicio bajo demanda | ¿Puedo crear un recurso ahora mismo, solo, sin pedírselo a nadie? |
| Acceso amplio por red | ¿Se accede por protocolos estándar desde cualquier cliente? |
| Agrupación de recursos | ¿El proveedor sirve a múltiples clientes sobre un pool compartido? |
| Elasticidad rápida | ¿Puedo crecer y decrecer rápido, idealmente de forma automática? |
| Servicio medido | ¿Se mide el consumo y pago por lo que uso? |

Si falta alguna, se trata de **hosting**, **virtualización** o **alojamiento gestionado**,
pero no de computación en la nube según NIST.

---

## 4. El sustrato técnico: de la virtualización a los contenedores

La nube no es un concepto puramente comercial: descansa sobre tecnologías concretas de
abstracción del hardware. Entender esa pila es necesario para las semanas 3 y 7.

### 4.1 Evolución

```mermaid
flowchart LR
    A["<b>Servidor físico</b><br/>1 app por máquina<br/>Baja utilización<br/>Aprovisionamiento en semanas"]
    B["<b>Virtualización</b><br/>N VM por máquina<br/>Cada VM con su SO<br/>Aprovisionamiento en minutos"]
    C["<b>Contenedores</b><br/>N contenedores por host<br/>SO compartido<br/>Arranque en segundos"]
    D["<b>Orquestación</b><br/>Contenedores sobre<br/>un clúster, gestionados<br/>de forma declarativa"]
    A --> B --> C --> D
```

### 4.2 Máquinas virtuales frente a contenedores

Un **hipervisor** virtualiza el hardware: cada máquina virtual incluye un sistema operativo
huésped completo. Un **motor de contenedores** virtualiza el sistema operativo: los
contenedores comparten el kernel del anfitrión y empaquetan únicamente la aplicación, sus
bibliotecas y sus dependencias.

```mermaid
flowchart TB
    subgraph VM["Máquinas virtuales"]
        direction TB
        VMH["Hardware"] --> VMO["Sistema operativo anfitrión"]
        VMO --> VMHY["Hipervisor"]
        VMHY --> VM1["SO huésped<br/>+ libs + App A"]
        VMHY --> VM2["SO huésped<br/>+ libs + App B"]
    end
    subgraph CT["Contenedores"]
        direction TB
        CTH["Hardware"] --> CTO["Sistema operativo anfitrión<br/>(kernel compartido)"]
        CTO --> CTE["Motor de contenedores"]
        CTE --> CT1["libs + App A"]
        CTE --> CT2["libs + App B"]
        CTE --> CT3["libs + App C"]
    end
```

| Criterio | Máquina virtual | Contenedor |
|---|---|---|
| Unidad de aislamiento | Hardware virtualizado | Procesos del sistema operativo |
| Kernel | Propio, por cada VM | Compartido con el anfitrión |
| Tamaño típico de imagen | Gigabytes | Decenas o cientos de megabytes |
| Tiempo de arranque | Decenas de segundos a minutos | Milisegundos a segundos |
| Densidad por host | Decenas | Cientos |
| Grado de aislamiento | Más fuerte | Más débil (kernel compartido) |
| SO huésped distinto al anfitrión | Posible | No (comparten kernel) |
| Caso de uso característico | Cargas heredadas, aislamiento estricto, SO distintos | Microservicios, CI/CD, escalamiento rápido |

**No son alternativas excluyentes.** En la práctica industrial los contenedores corren
*dentro* de máquinas virtuales: los nodos de un clúster de Kubernetes gestionado son VM del
proveedor cloud. Se combinan la seguridad de aislamiento del hipervisor con la agilidad y
densidad del contenedor.

### 4.3 Por qué los contenedores importan para este módulo

Tres propiedades los convierten en la unidad de despliegue natural de los microservicios:

1. **Portabilidad.** La imagen incluye la aplicación y sus dependencias. Lo que funciona en
   el portátil del desarrollador funciona igual en el clúster, porque es el mismo artefacto.
   Esto elimina la clase de fallo «en mi máquina sí funciona».
2. **Inmutabilidad.** Las imágenes no se modifican, se reconstruyen. Esto permite que el
   despliegue sea reproducible y que el rollback consista simplemente en volver a la
   etiqueta anterior.
3. **Granularidad.** Si la unidad de despliegue es ligera y arranca en segundos, desplegar
   veinte servicios pequeños deja de ser absurdo y pasa a ser viable. Sin contenedores, los
   microservicios serían operativamente insostenibles.

Mamani-Rodríguez et al. (2020) muestran cómo esta combinación de contenedores,
microservicios y prácticas DevOps sostiene un ciclo de ingeniería de software continua. La
Semana 3 lleva estos conceptos a la práctica con Docker y Kubernetes.

---

## 5. Modelo de responsabilidad compartida

Contratar un servicio cloud **no transfiere toda la responsabilidad al proveedor**. La
frontera se desplaza según el modelo de servicio, pero nunca desaparece.

```mermaid
flowchart TB
    subgraph L["Capas de la pila"]
        direction TB
        A1["Datos y clasificación de la información"]
        A2["Gestión de identidades y accesos"]
        A3["Aplicación"]
        A4["Configuración de red y controles"]
        A5["Sistema operativo"]
        A6["Virtualización"]
        A7["Servidores, almacenamiento y red física"]
        A8["Seguridad física del centro de datos"]
    end
    R1["<b>Siempre del cliente</b><br/>Datos, identidades y<br/>uso que hace del servicio"]
    R2["<b>Siempre del proveedor</b><br/>Infraestructura física<br/>y virtualización"]
    R3["<b>Variable</b><br/>Según IaaS / PaaS / SaaS"]
    A1 --- R1
    A5 --- R3
    A8 --- R2
```

Dos reglas prácticas que conviene retener desde ahora:

- **Los datos y las identidades son siempre responsabilidad del cliente**, en cualquier
  modelo de servicio. Un bucket de almacenamiento mal configurado y expuesto a Internet es
  una falla del cliente, no del proveedor.
- **La seguridad física y la virtualización son siempre del proveedor.**

Lo que varía es el medio —sistema operativo, tiempo de ejecución, parches de la plataforma—
y ese reparto depende del modelo de servicio. Se detalla en la **Semana 4**.

---

## 6. Economía de la nube y su efecto en la arquitectura

### 6.1 CapEx a OpEx

| | Modelo tradicional | Modelo cloud |
|---|---|---|
| Naturaleza del gasto | Capital (CapEx) | Operacional (OpEx) |
| Momento del desembolso | Por adelantado | Mensual, según consumo |
| Unidad de compra | Servidor, licencia perpetua | Hora de cómputo, GB almacenado, petición atendida |
| Barrera de entrada | Alta | Baja |
| Costo de un experimento fallido | El hardware comprado | Las horas efectivamente consumidas |

El último punto es el más relevante para la innovación tecnológica que plantea el RAE 3:
cuando el costo de probar una alternativa cae, **la experimentación arquitectónica se vuelve
viable**. Se puede levantar un entorno, medirlo, compararlo y destruirlo.

### 6.2 Lo que la nube no resuelve por sí sola

Un análisis académicamente prudente —criterio explícito de evaluación de este módulo—
reconoce que la nube no es gratuita ni neutra:

| Desafío | Descripción |
|---|---|
| **Costo no controlado** | La facilidad de aprovisionar lleva a recursos olvidados encendidos. El gasto puede superar al del centro de datos propio. |
| **Dependencia del proveedor** (*vendor lock-in*) | Cuanto más gestionado es el servicio, más difícil es migrar. Es un trade-off deliberado, no un accidente. |
| **Latencia y ubicación** | La distancia física sigue existiendo. La región elegida afecta el tiempo de respuesta. |
| **Cumplimiento y residencia de datos** | Normativas que exigen que ciertos datos permanezcan en un territorio. |
| **Superficie de ataque** | Entorno multiinquilino, APIs de gestión expuestas, configuraciones erróneas (Peña-Robayo y Moreno, 2024). |
| **Complejidad operativa** | Un sistema distribuido es más difícil de depurar que un monolito. Observabilidad y trazabilidad dejan de ser opcionales. |
| **Continuidad** | Una caída regional del proveedor afecta a todos sus clientes simultáneamente. |

Mantener presentes estas limitaciones es parte del pensamiento crítico que la Actividad 4
evalúa de manera explícita.

---

## 7. Qué cambia en el diseño de aplicaciones

Síntesis de la semana: si el sustrato es elástico, medido y multiinquilino, el software que
corre encima debe cumplir ciertas condiciones para aprovecharlo.

| Propiedad del entorno cloud | Exigencia sobre la aplicación |
|---|---|
| Las instancias se crean y destruyen continuamente | **Ausencia de estado local**: la sesión, los archivos y la caché van a servicios externos |
| El fallo de una instancia es un evento normal, no excepcional | **Diseño para el fallo**: reintentos, tiempos de espera, degradación controlada |
| El escalamiento es horizontal | **Replicabilidad**: N copias idénticas tras un balanceador, sin afinidad de sesión |
| La configuración cambia entre entornos | **Configuración externa**, inyectada por variables de entorno, no compilada en el artefacto |
| Todo se consume por red | **Contratos de API explícitos y versionados** |
| El consumo se mide y se cobra | **Eficiencia como requisito**, no como optimización posterior |

Estas exigencias están formuladas de manera sistemática en la metodología **Twelve-Factor
App** (https://12factor.net), referencia técnica que acompañará las semanas 2 y 6.

```mermaid
flowchart LR
    C["<b>Entorno cloud</b><br/>elástico, medido,<br/>multiinquilino,<br/>falible"]
    A["<b>Aplicación</b><br/>sin estado, replicable,<br/>configurable, tolerante<br/>a fallos"]
    M["<b>Microservicios</b><br/>Semana 2"]
    D["<b>Contenedores</b><br/>Semana 3"]
    C -->|"impone"| A
    A -->|"se organiza como"| M
    A -->|"se empaqueta en"| D
```

---

## 8. Glosario de la semana

| Término | Definición |
|---|---|
| **Computación en la nube** | Modelo de acceso ubicuo, bajo demanda y por red a un pool compartido de recursos configurables, rápidamente aprovisionables y liberables con mínima gestión (NIST SP 800-145). |
| **Elasticidad** | Capacidad de aprovisionar y liberar recursos automáticamente siguiendo la demanda, en ambos sentidos. |
| **Escalamiento horizontal** | Añadir instancias del mismo componente. |
| **Escalamiento vertical** | Aumentar los recursos de una instancia existente. |
| **Multitenencia** | Un mismo conjunto de recursos físicos sirve a múltiples clientes lógicamente aislados. |
| **Región** | Área geográfica donde el proveedor opera centros de datos. |
| **Zona de disponibilidad** | Conjunto de uno o más centros de datos aislados dentro de una región, con fallos independientes. |
| **Hipervisor** | Capa que virtualiza el hardware y permite ejecutar múltiples sistemas operativos huésped. |
| **Contenedor** | Unidad de empaquetado que aísla una aplicación y sus dependencias compartiendo el kernel del anfitrión. |
| **Imagen** | Artefacto inmutable y versionado a partir del cual se instancian contenedores. |
| **Responsabilidad compartida** | Reparto de obligaciones de seguridad y operación entre proveedor y cliente, variable según el modelo de servicio. |
| **Servicio medido** | Medición y reporte del consumo de recursos como base de la facturación y la transparencia. |
| **Vendor lock-in** | Dependencia tecnológica que eleva el costo de migrar de proveedor. |

---

## 9. Ejercicio de clasificación (trabajo independiente, 1 h)

Para cada uno de los siguientes escenarios, determine si constituye computación en la nube
según NIST. **Justifique marcando cuáles de las cinco características esenciales se cumplen
y cuáles no.** No basta con responder sí o no.

1. Una empresa arrienda dos servidores dedicados a un proveedor de hosting. Los solicitó por
   correo electrónico y se los entregaron configurados en tres días. Paga una mensualidad
   fija.
2. El área de TI de una universidad montó un clúster de virtualización interno. Las
   facultades piden máquinas virtuales por un portal de autoservicio, se crean en minutos, y
   el consumo se descuenta de la cuota anual asignada a cada facultad.
3. Un equipo de desarrollo usa un servicio de repositorios de código con planes por usuario
   activo al mes, accesible por web y API desde cualquier dispositivo.
4. Una compañía contrata máquinas virtuales en un proveedor público, pero las dimensionó
   para el pico de diciembre y las mantiene encendidas todo el año con el mismo tamaño.
5. Un comercio electrónico ejecuta su catálogo en contenedores sobre un clúster gestionado,
   configurado para pasar de 3 a 40 réplicas según la cantidad de peticiones por segundo.

> **Pista para el caso 4.** El proveedor ofrece las cinco características; el cliente usa
> solo algunas. ¿Es nube la infraestructura, o es nube el uso que se hace de ella?
> Distinguir ambos planos es el punto del ejercicio.

**Pregunta de cierre.** Tome la organización donde trabaja o una que conozca bien. ¿Cuál de
las cinco características esenciales le resultaría **más difícil de adoptar**, y por qué?
Guarde esta respuesta: puede ser el punto de partida del caso empresarial que su equipo
elegirá en la Actividad 2.

---

## 10. Referencias

Beltrán-López, C. E. (2025). Cloud computing as an Industry 5.0 enabling technology.
*Revista Ingeniería e Investigación, 45*(2), 1–10. Universidad Nacional de Colombia.

Dziak, M. (2022). Cloud computing. *Cloud Computing-ELL*, 1–4.

Mamani-Rodríguez, Z., del Pino-Rodríguez, L., y Gonzales-Suarez, J. C. (2020). Arquitectura
basada en microservicios y DevOps para una ingeniería de software continua. *Industrial
Data, 23*(2), 141–149. Universidad Nacional Mayor de San Marcos.

Mell, P., y Grance, T. (2011). *The NIST definition of cloud computing. Recommendations of
the National Institute of Standards and Technology* (NIST Special Publication 800-145).
U.S. Department of Commerce.

Peña-Robayo, M., y Moreno, A. (2024). Amenazas emergentes en la computación en la nube:
desafíos de seguridad y respuesta. *Revista Vínculos, 21*(1), 1–16.

---

| ← | Semana 1 | → |
|---|---|---|
| [Guía de la semana](README.md) | **Teoría** | [Laboratorio 01](03-laboratorio-01-entorno.md) |
