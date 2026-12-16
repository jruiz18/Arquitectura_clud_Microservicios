# Modelos de servicio y modelos de despliegue en la nube

**Semana 5 · Unidad 2 · RAE 2 · Eje 1**

> Las cuatro semanas anteriores respondieron **cómo** se empaqueta y se orquesta un servicio.
> Esta responde **qué se delega** y **dónde se ejecuta**. Es la semana de las decisiones, y
> alimenta directamente la matriz comparativa de la [Actividad 4](../../actividades/actividad-4-tarea-2.md).

---

## 1. La pregunta de la semana

En la Semana 1 quedó establecido que la nube es un modelo de acceso a recursos, no un lugar.
Lo que no se decidió es **cuánto de la pila se gestiona uno mismo**.

Esa decisión no es técnica en primer término. Es una decisión sobre **dónde quiere la
organización gastar su capacidad de ingeniería**. Toda hora dedicada a parchear un sistema
operativo es una hora que no se dedicó al dominio del negocio; toda delegación al proveedor
reduce ese esfuerzo y, a cambio, reduce también el margen de maniobra.

La semana se organiza alrededor de tres preguntas encadenadas:

```mermaid
flowchart LR
    A["<b>¿Qué se delega?</b><br/>Modelo de servicio<br/>IaaS · PaaS · SaaS"]
    B["<b>¿Dónde se ejecuta?</b><br/>Modelo de despliegue<br/>pública · privada ·<br/>híbrida · multinube"]
    C["<b>¿Con qué forma?</b><br/>Arquitectura de referencia<br/>y patrones"]
    D["<b>¿Con qué criterio<br/>se decide?</b><br/>Matriz comparativa"]
    A --> B --> C --> D

    style A fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style B fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style D fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

Este documento cubre las dos primeras. El [eje 2](02-arquitecturas-y-criterios-de-seleccion.md)
cubre las dos últimas.

---

## 2. Modelos de servicio: una frontera que se mueve

### 2.1 Las tres definiciones de referencia

El mismo documento que define la computación en la nube define los tres modelos de servicio
(NIST SP 800-145, sección 3). Conviene leer las definiciones con atención, porque cada una
está construida sobre lo que el consumidor **no** controla.

> **Infraestructura como servicio (IaaS).** «La capacidad que se provee al consumidor es
> aprovisionar procesamiento, almacenamiento, redes y otros recursos de cómputo
> fundamentales, donde el consumidor puede desplegar y ejecutar software arbitrario, que
> puede incluir sistemas operativos y aplicaciones. El consumidor no gestiona ni controla la
> infraestructura cloud subyacente, pero tiene control sobre los sistemas operativos, el
> almacenamiento y las aplicaciones desplegadas, y posiblemente un control limitado de
> componentes de red seleccionados.»

> **Plataforma como servicio (PaaS).** «La capacidad que se provee al consumidor es desplegar
> en la infraestructura cloud aplicaciones creadas por el consumidor o adquiridas, usando
> lenguajes de programación, bibliotecas, servicios y herramientas soportados por el
> proveedor. El consumidor no gestiona ni controla la infraestructura subyacente —redes,
> servidores, sistemas operativos o almacenamiento—, pero tiene control sobre las
> aplicaciones desplegadas y, posiblemente, sobre los ajustes de configuración del entorno de
> alojamiento.»

> **Software como servicio (SaaS).** «La capacidad que se provee al consumidor es usar las
> aplicaciones del proveedor que corren en una infraestructura cloud. […] El consumidor no
> gestiona ni controla la infraestructura subyacente, ni siquiera las capacidades de la
> aplicación individual, con la posible excepción de ajustes limitados de configuración
> específicos del usuario.»
>
> — Mell, P. y Grance, T. (2011). *The NIST Definition of Cloud Computing*, NIST SP 800-145.

### 2.2 La pila, capa por capa

La forma más operativa de verlo es una tabla de quién gestiona qué. **P** = proveedor,
**C** = cliente.

| Capa | En servidor propio | IaaS | PaaS | SaaS |
|---|---|---|---|---|
| Datos y su clasificación | **C** | **C** | **C** | **C** |
| Identidades y permisos de acceso | **C** | **C** | **C** | **C** |
| Configuración de la aplicación | C | C | C | C limitado |
| Código de la aplicación | C | C | **C** | P |
| Entorno de ejecución (*runtime*) | C | C | **P** | P |
| Middleware y bibliotecas de plataforma | C | C | P | P |
| Sistema operativo y sus parches | C | **C** | P | P |
| Virtualización | C | P | P | P |
| Servidores físicos | C | P | P | P |
| Almacenamiento | C | P | P | P |
| Red física | C | P | P | P |
| Instalaciones y energía | C | P | P | P |

Dos lecturas de esta tabla, y la segunda es la importante:

1. **La frontera se desplaza hacia arriba** a medida que se va de IaaS a SaaS. Eso es lo
   obvio.
2. **Las dos primeras filas no se mueven nunca.** Los datos, su clasificación y las
   identidades con acceso a ellos son del cliente en los cuatro modelos. Ningún contrato
   cambia eso.

> **Es la fila del sistema operativo la que suele decidir el modelo en la práctica.** En
> IaaS, los parches del sistema operativo de cada máquina son responsabilidad del cliente. Una
> organización sin capacidad de mantener un inventario de parches al día está asumiendo, con
> IaaS, una obligación operativa continua que probablemente no cumplirá. Eso no es un
> argumento tecnológico contra IaaS: es un argumento de capacidad del equipo.

### 2.3 Qué se gana y qué se pierde en cada modelo

| | IaaS | PaaS | SaaS |
|---|---|---|---|
| **Control** | Alto | Medio | Mínimo |
| **Esfuerzo operativo del cliente** | Alto | Medio | Mínimo |
| **Velocidad de puesta en marcha** | Días | Horas | Minutos |
| **Portabilidad entre proveedores** | Alta | **Baja** | Nula o irrelevante |
| **Adecuación a software heredado** | **Alta** | Media | Nula |
| **Dónde está el límite** | Hay que operar todo lo de arriba | Se programa como el proveedor permite | Se usa como viene |
| **Ejemplo de uso natural** | Migración de un sistema existente sin reescribirlo | Servicio nuevo que no necesita tocar el sistema operativo | Correo, nómina, CRM |

### 2.4 Los modelos intermedios que NIST no nombra

El documento de 2011 define tres modelos. Desde entonces aparecieron categorías intermedias
que se usan constantemente y que **no están en la taxonomía original**. Conviene saber que no
lo están, para no citarlas como si fueran normativas.

| Categoría | Qué delega | Qué conserva el cliente | Dónde encaja |
|---|---|---|---|
| **CaaS** — contenedores gestionados | El plano de control de Kubernetes, los nodos y su parcheo | La imagen, los manifiestos, los recursos declarados | Entre IaaS y PaaS |
| **FaaS** — funciones | Todo salvo el código de la función y su configuración | Una función y su disparador | Entre PaaS y SaaS |
| **DBaaS** — bases de datos gestionadas | Motor, respaldos, réplicas, parches | El esquema, las consultas, los datos | PaaS especializado |

**CaaS es el modelo que este módulo practica.** Un clúster de Kubernetes gestionado delega el
plano de control —los componentes que la [Semana 3](../../unidad-1/semana-03/01-orquestacion-kubernetes.md)
describió— y deja al equipo exactamente lo que los Laboratorios 02 a 04 producen: imágenes y
manifiestos.

Y tiene una propiedad que lo hace atractivo frente a PaaS: **la portabilidad del artefacto.**
Un manifiesto de Kubernetes y una imagen de contenedor funcionan en cualquier clúster
conforme, sea de un proveedor o del propio centro de datos. Es el argumento central para
elegir CaaS cuando la dependencia del proveedor es una preocupación real.

### 2.5 Dependencia del proveedor: el eje que atraviesa los tres modelos

La **dependencia del proveedor** (*vendor lock-in*) no es un defecto que algunos servicios
tengan y otros no: es una magnitud que aumenta con cada capa delegada.

| Qué se usó | Costo de migrar |
|---|---|
| Una máquina virtual con Linux | Bajo: se recrea en otro proveedor |
| Un clúster de Kubernetes gestionado | Bajo-medio: los manifiestos son portables; la red y el almacenamiento, no tanto |
| Una base de datos gestionada con motor estándar | Medio: se exporta e importa, con parada de servicio |
| Un servicio propietario de colas, identidad o aprendizaje automático | **Alto: hay que reescribir** |
| Una plataforma de aplicaciones completa del proveedor | **Muy alto** |

> **El error frecuente no es aceptar dependencia: es aceptarla sin saberlo.** Evitar toda
> dependencia tiene un costo —hay que construir lo que el proveedor ya ofrece— y casi nunca se
> justifica. La decisión profesional es **elegir dónde aceptarla**: típicamente, sí en
> servicios de infraestructura intercambiables, y con mucho más cuidado en lo que toca el
> núcleo del dominio.
>
> Una práctica concreta que lo hace manejable: **aislar el servicio propietario detrás de una
> interfaz propia**. Si mañana hay que cambiarlo, se reescribe una clase y no doscientos
> archivos. Es el mismo razonamiento del principio 3.4 de la
> [teoría de microservicios](../../unidad-1/semana-01/02-microservicios.md).

### 2.6 El criterio que de verdad decide

Después de todas las tablas, la pregunta que resuelve la elección no es «qué modelo es mejor»,
sino:

> **¿Qué puede operar este equipo, de forma sostenida, con la gente que tiene?**

| Situación del equipo | Modelo que suele corresponder |
|---|---|
| Sin personal dedicado a infraestructura | SaaS para lo que exista, PaaS o FaaS para lo propio |
| Con capacidad de desarrollo, sin capacidad de operación | PaaS o CaaS gestionado |
| Con equipo de plataforma y prácticas de operación maduras | CaaS o IaaS, según el caso |
| Con software heredado que no se puede reescribir | IaaS, al menos para esa parte |
| Con exigencia regulatoria de control sobre la infraestructura | IaaS, o nube privada (sección 3) |

**Casi ninguna organización usa un solo modelo.** Lo habitual —y lo correcto— es combinarlos:
SaaS para el correo y la nómina, CaaS para los servicios propios, DBaaS para los datos, FaaS
para tareas programadas. La pregunta se responde **por carga de trabajo**, no para la empresa
entera.

---

## 3. Modelos de despliegue: dónde se ejecuta

### 3.1 Los cuatro de NIST, y el quinto que no lo es

Aquí hay una precisión que conviene tener clara antes de redactar el informe de la Actividad 4.

**NIST SP 800-145 define cuatro modelos de despliegue:** nube **privada**, nube
**comunitaria**, nube **pública** y nube **híbrida**.

El PAC de este módulo pide comparar **pública, privada, híbrida y multinube**. Es decir:
omite la comunitaria y añade la multinube, que **no forma parte de la taxonomía de NIST**.

| Modelo | ¿En NIST? | Definición breve |
|---|---|---|
| **Pública** | Sí | Infraestructura abierta al público general, propiedad del proveedor |
| **Privada** | Sí | Infraestructura de uso exclusivo de una organización; puede estar en sus instalaciones o alojada por un tercero |
| **Comunitaria** | Sí | Uso exclusivo de una comunidad con intereses compartidos: un consorcio de hospitales, un grupo de universidades |
| **Híbrida** | Sí | Composición de dos o más de las anteriores, que siguen siendo entidades distintas pero están unidas por tecnología que permite portabilidad de datos y aplicaciones |
| **Multinube** | **No** | Uso de servicios de **varios proveedores públicos** a la vez |

> **Lo que se espera en el informe:** comparar los cuatro que el PAC pide y, si se menciona
> NIST como fuente, señalar que la multinube es una categoría de uso posterior al documento.
> Nombrar la nube comunitaria es un acierto, no un exceso: en el sector salud y en el
> universitario colombiano hay casos reales.

### 3.2 Híbrida no es lo mismo que multinube

Es la confusión más común de esta sección, y se distinguen por **qué** se combina:

```mermaid
flowchart TB
    subgraph HIB["Híbrida — se combinan modelos distintos"]
        direction LR
        H1["Nube privada<br/>o centro de datos propio"] <--> H2["Nube pública<br/>de un proveedor"]
    end
    subgraph MUL["Multinube — se combinan varios proveedores públicos"]
        direction LR
        M1["Proveedor A"] -.-> M2["Proveedor B"]
        M2 -.-> M3["Proveedor C"]
    end

    style H1 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style H2 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style M1 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style M2 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style M3 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
```

Y se pueden dar a la vez: una organización con su centro de datos, cargas en un proveedor
público y un servicio concreto en otro es **híbrida y multinube** simultáneamente.

### 3.3 Las motivaciones reales de cada modelo

Las listas de ventajas de los folletos sirven de poco. Estas son las razones por las que las
organizaciones eligen de verdad cada modelo:

| Modelo | Por qué se elige realmente |
|---|---|
| **Pública** | Elasticidad genuina, catálogo de servicios gestionados, cero inversión inicial. Es la opción por omisión para la mayoría |
| **Privada** | Exigencia regulatoria o contractual de control; inversión en hardware ya amortizada que sería absurdo desechar; cargas constantes y predecibles donde no hay elasticidad que aprovechar |
| **Comunitaria** | Varias entidades del mismo sector comparten exigencias e infraestructura: redes académicas, consorcios hospitalarios |
| **Híbrida** | Un sistema heredado que no se puede mover junto a servicios nuevos que sí van a la nube. **Es el estado real de la mayoría de las organizaciones establecidas**, más por historia que por diseño |
| **Multinube** | Capacidad de negociación con los proveedores; un servicio concreto que solo uno ofrece bien; exigencia de continuidad ante la caída de un proveedor; y, muy a menudo, **adquisiciones y fusiones** |

> **Dos observaciones honestas.** La híbrida se presenta como estrategia y suele ser
> consecuencia: el resultado de una migración que no terminó. Y la multinube aparece a menudo
> en el organigrama antes que en la arquitectura: dos áreas que eligieron distinto, o dos
> empresas que se fusionaron.

### 3.4 El impuesto de la multinube

La multinube se promueve como protección contra la dependencia del proveedor. La protección
es real, y tiene un precio que conviene calcular antes:

| Costo | Detalle |
|---|---|
| **Mínimo común denominador** | Para que una carga corra en dos proveedores, solo puede usar lo que ambos ofrecen. Se renuncia a los servicios gestionados que justificaban ir a la nube |
| **Doble conocimiento** | Dos consolas, dos modelos de permisos, dos sistemas de facturación, dos formas de diagnosticar |
| **Tráfico entre nubes** | La salida de datos se factura, y mover datos entre proveedores es de lo más caro de la factura |
| **Observabilidad fragmentada** | Las herramientas nativas de cada proveedor no ven la otra nube; hace falta una capa común |
| **Seguridad duplicada** | Dos superficies de ataque, dos configuraciones que mantener coherentes |

**Cuándo sí vale la pena:** cuando la continuidad ante la caída de un proveedor es un
requisito explícito del negocio, cuando hay poder de negociación real que ejercer, o cuando un
servicio concreto solo existe en un proveedor.

**Cuándo no:** cuando la razón es «para no depender de nadie» sin un requisito que la
sostenga. En ese caso suele salir más barato aceptar la dependencia y aislarla detrás de
interfaces propias (sección 2.5).

### 3.5 Portabilidad efectiva frente a portabilidad declarada

Que algo sea técnicamente portable no significa que moverlo sea viable. La portabilidad hay
que medirla con tres preguntas:

1. **¿Cuánto cuesta sacar los datos?** El tráfico de salida se factura por gigabyte. Mover
   decenas de terabytes es una partida presupuestaria, no un comando.
2. **¿Cuánto tiempo estaría el servicio detenido?** Una migración de base de datos tiene una
   ventana de parada. Si el negocio no la tolera, hay que construir replicación, que es un
   proyecto en sí.
3. **¿Qué habría que reescribir?** La tabla de la sección 2.5 responde esto.

> **La prueba de la portabilidad es haberla ejercido.** Una arquitectura «portable» que nunca
> se desplegó en un segundo proveedor es una hipótesis. El [paso 18 del Laboratorio 03](../../unidad-3/semana-06/03-laboratorio-03-comunicacion.md#paso-18--sacar-el-sistema-de-su-portátil)
> hace exactamente esa prueba, en pequeño: desplegar los mismos manifiestos en un clúster que
> no es el propio. Si funciona sin tocar nada, la portabilidad es real.

### 3.6 Residencia de datos, con el marco colombiano

Las restricciones sobre **dónde pueden estar los datos** son, a menudo, la limitación más
dura del diseño: no se negocian con el proveedor y no se resuelven con arquitectura.

En Colombia el marco aplicable es la **Ley 1581 de 2012** de protección de datos personales,
reglamentada por el **Decreto 1074 de 2015** (que incorporó el Decreto 1377 de 2013), con la
**Superintendencia de Industria y Comercio (SIC)** como autoridad de vigilancia.

Lo que importa para el diseño:

| Punto | Consecuencia arquitectónica |
|---|---|
| La ley regula la **transferencia internacional** de datos personales | No se puede elegir una región de otro país sin verificar la condición habilitante |
| Se admite la transferencia a países con **nivel adecuado de protección**, según declaración de la SIC, o con **autorización expresa** del titular, entre otras causales | La elección de región pasa a ser un asunto jurídico, no solo de latencia |
| Hay **datos sensibles** con régimen reforzado: salud, biometría, origen étnico, orientación política | Pueden exigir separación de almacenamiento y controles adicionales |
| El responsable del tratamiento **sigue siendo responsable** aunque el tratamiento lo ejecute un tercero | Contratar un proveedor no transfiere la responsabilidad legal |
| Existen regímenes sectoriales adicionales | Salud e información financiera añaden exigencias propias |

> **Para la Actividad 4:** si el caso empresarial del equipo maneja datos personales —y casi
> todos lo hacen—, la región de despliegue y el modelo elegido deben justificarse también por
> esta vía. Un informe que elige una región por precio sin mencionar la residencia de datos
> tiene un hueco. **Esto no es un tema jurídico añadido al final: es una restricción de
> entrada del diseño**, y conviene consultar la fuente vigente, porque la lista de países y las
> circulares de la SIC cambian.

---

## 4. Las dos decisiones, combinadas

Los modelos de servicio y de despliegue son **ejes independientes**: se puede tener PaaS en
nube privada, IaaS en pública o SaaS en híbrida.

| | Pública | Privada | Híbrida | Multinube |
|---|---|---|---|---|
| **IaaS** | Lo más común para migrar sistemas existentes | Virtualización propia; es lo que muchas organizaciones ya tenían | Habitual: el sistema heredado se queda, lo nuevo sale | Posible, y el modo más barato de hacer multinube |
| **CaaS** | **Lo que este módulo practica** | Kubernetes instalado en el propio centro de datos | **La combinación con mejor portabilidad** | Viable: los manifiestos son portables |
| **PaaS** | Lo más productivo para servicios nuevos | Rara: hay que construir la plataforma | Difícil de mantener coherente | **Poco viable**: las plataformas no son compatibles |
| **SaaS** | Lo normal | No aplica | Normal junto a lo demás | Irrelevante: no se gestiona la infraestructura |

**Dos conclusiones que conviene llevarse de esta tabla:**

1. **CaaS en nube pública o híbrida es la combinación con mejor relación entre productividad y
   portabilidad.** No es casualidad que sea lo que el módulo practica: delega el plano de
   control, conserva artefactos portables.
2. **PaaS y multinube se llevan mal.** Si la multinube es un requisito, PaaS queda
   prácticamente descartado, y con él buena parte de la productividad que lo justificaba. Es
   un ejemplo de cómo una decisión en un eje restringe el otro, y el tipo de razonamiento que
   la matriz comparativa debe hacer visible.

---

## 5. Glosario del eje 1

| Término | Definición |
|---|---|
| **IaaS** | Modelo en que el proveedor ofrece cómputo, almacenamiento y red, y el cliente gestiona desde el sistema operativo hacia arriba (NIST SP 800-145). |
| **PaaS** | Modelo en que el proveedor gestiona también el sistema operativo y el entorno de ejecución; el cliente aporta la aplicación y su configuración. |
| **SaaS** | Modelo en que el cliente usa una aplicación operada íntegramente por el proveedor, con configuración limitada. |
| **CaaS** | Contenedores gestionados: el proveedor opera el plano de control y los nodos; el cliente aporta imágenes y manifiestos. No está en la taxonomía de NIST. |
| **FaaS** | Funciones como servicio: se despliega una función y su disparador; el proveedor gestiona todo lo demás, incluida la escala a cero. |
| **DBaaS** | Base de datos gestionada: el proveedor opera motor, respaldos y réplicas. |
| **Nube pública** | Infraestructura abierta al público general, propiedad y operación del proveedor. |
| **Nube privada** | Infraestructura de uso exclusivo de una organización, en sus instalaciones o alojada por un tercero. |
| **Nube comunitaria** | Infraestructura de uso exclusivo de una comunidad de organizaciones con intereses compartidos. Está en NIST y suele omitirse. |
| **Nube híbrida** | Composición de dos o más modelos de despliegue distintos, unidos por tecnología que permite portabilidad de datos y aplicaciones. |
| **Multinube** | Uso simultáneo de servicios de varios proveedores públicos. **No** es un modelo de NIST. |
| **Dependencia del proveedor** (*vendor lock-in*) | Magnitud del costo de migrar a otro proveedor. Crece con cada capa delegada. |
| **Mínimo común denominador** | Conjunto de capacidades disponibles en todos los proveedores usados; límite efectivo de una carga multinube. |
| **Portabilidad efectiva** | Capacidad real de mover una carga, medida en costo de salida, ventana de parada y código a reescribir. |
| **Residencia de datos** | Exigencia sobre la ubicación geográfica en que los datos pueden almacenarse y tratarse. |
| **Transferencia internacional de datos** | Envío de datos personales a un responsable situado en otro país; regulada por la Ley 1581 de 2012. |
| **Datos sensibles** | Categoría con régimen reforzado: salud, biometría, origen étnico, convicciones, orientación política y sexual. |
| **Costo de salida** (*egress*) | Cargo por los datos que salen de la nube del proveedor. Factor central de la portabilidad real. |
| **Escala a cero** | Propiedad de FaaS por la que, sin peticiones, no hay instancias ni cobro. |
| **Arranque en frío** (*cold start*) | Latencia añadida de la primera petición a una función que no tenía instancia activa. |

---

## 6. Ejercicio del eje 1 (trabajo independiente, 1 h)

**Parte A — Clasificación.** Para cada elemento, indique el modelo de servicio y justifique en
una línea:

1. Una máquina virtual donde el equipo instala PostgreSQL y lo administra.
2. Una base de datos PostgreSQL gestionada por el proveedor, con respaldos automáticos.
3. Un clúster de Kubernetes gestionado donde el equipo despliega sus manifiestos.
4. Un servicio de envío de correos transaccionales consumido por API.
5. Una función que se ejecuta cada noche para generar un informe.
6. El sistema de nómina que usa el área de talento humano.

**Parte B — La fila que no se mueve.** Tome los casos 2 y 6. En ambos, el proveedor gestiona
casi todo. **Enuncie qué sigue siendo responsabilidad del cliente en cada uno**, y qué pasaría
si la organización asumiera que no queda nada de su lado.

**Parte C — Despliegue.** Una cooperativa financiera colombiana con 40 000 asociados quiere
modernizar su sistema de cartera. Tiene un centro de datos con hardware comprado hace dos
años, exigencias regulatorias sobre el tratamiento de datos financieros y un equipo de seis
personas sin experiencia en nube.

Recomiende un **modelo de despliegue** y un **modelo de servicio**. Enuncie dos riesgos de su
recomendación y **a qué renuncia la cooperativa** al seguirla.

> La parte C es deliberadamente del mismo tipo que el caso 1 del ejercicio de la
> [Semana 1](../../unidad-1/semana-01/02-microservicios.md). Vale la pena comparar lo que
> respondió entonces con lo que responde ahora.

---

## 7. Referencias

### Obligatorias

Mell, P. y Grance, T. (2011). *The NIST Definition of Cloud Computing* (NIST Special
Publication 800-145), **secciones 2 y 3**. U.S. Department of Commerce.
<https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-145.pdf>

> En la Semana 1 se leyó la sección 2, de características esenciales. Esta semana toca la
> sección 3: modelos de servicio y de despliegue. Son dos páginas y son la fuente primaria.

Congreso de Colombia. (2012). *Ley 1581 de 2012*, por la cual se dictan disposiciones
generales para la protección de datos personales. **Título VIII**, sobre transferencia
internacional de datos.

### Complementarias

Peña-Robayo, M. y Moreno, A. (2024). Amenazas emergentes en la computación en la nube:
desafíos de seguridad y respuesta. *Revista Vínculos, 21*(1), 1–16.

Beltrán-López, C. E. (2025). Cloud computing as an Industry 5.0 enabling technology. *Revista
Ingeniería e Investigación, 45*(2), 1–10. Universidad Nacional de Colombia.

Superintendencia de Industria y Comercio. *Protección de datos personales* — normativa y
circulares vigentes. <https://www.sic.gov.co/proteccion-de-datos-personales>

> Consúltese la fuente vigente y no estos apuntes: la lista de países con nivel adecuado de
> protección y las circulares de la SIC se actualizan.

---

| ← | Semana 5 | → |
|---|---|---|
| [Guía de la semana](README.md) | **Eje 1 · Modelos** | [Eje 2 · Arquitecturas y criterios](02-arquitecturas-y-criterios-de-seleccion.md) |
