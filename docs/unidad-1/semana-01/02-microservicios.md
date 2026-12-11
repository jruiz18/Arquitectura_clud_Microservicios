# Principios de arquitectura de microservicios y aplicaciones distribuidas

**Semana 1 · Unidad 1 · RAE 1**

> Este documento cubre el **segundo contenido de la Unidad 1** y continúa el razonamiento de
> [`01-fundamentos-cloud.md`](01-fundamentos-cloud.md). Allí se estableció qué exige el entorno
> cloud al software; aquí se examina la respuesta arquitectónica más extendida a esas
> exigencias, con sus condiciones de aplicabilidad y su costo.

---

## 1. El punto de partida: el monolito, y por qué funciona

Un **monolito** es una aplicación desplegada como una sola unidad: un artefacto, un proceso,
una base de datos. Conviene empezar por lo que suele omitirse en la literatura promocional:
**el monolito es, para la mayoría de los sistemas, la decisión correcta.**

Sus ventajas son reales y difíciles de recuperar una vez abandonadas:

| Ventaja | Por qué importa |
|---|---|
| Una llamada a función no falla por la red | No hay tiempos de espera, reintentos ni fallos parciales que gestionar |
| Las transacciones son locales | La base de datos garantiza atomicidad y consistencia sin esfuerzo adicional |
| La refactorización es segura | El compilador o el analizador estático verifican todo el sistema a la vez |
| Depurar es seguir una pila de llamadas | No hace falta correlacionar registros de varios procesos |
| Un despliegue, un artefacto, una versión | No existe el problema de la compatibilidad entre versiones |
| Las pruebas de integración son factibles | Todo el sistema cabe en un proceso |

### 1.1 Qué se rompe de verdad

El monolito no falla por ser monolito. Falla por razones concretas, y conviene nombrarlas con
precisión, porque de ellas se deduce qué tendría que resolver la alternativa.

| Problema | Manifestación observable |
|---|---|
| **Cadencia de despliegue acoplada** | Un cambio de una línea en el módulo de facturación obliga a desplegar el catálogo, los pedidos y los informes. Si algo falla, todo revierte |
| **Granularidad de escalamiento acoplada** | El módulo de búsqueda necesita diez veces más CPU que el resto, pero solo se puede replicar la aplicación completa, con todo lo que no la necesita |
| **Pila tecnológica única** | El módulo de analítica se beneficiaría de otro lenguaje o de otro motor de datos, pero toda la aplicación comparte una sola |
| **Radio de impacto total** | Una fuga de memoria en un informe mensual puede tumbar el proceso de pagos, porque comparten proceso |
| **Costo de coordinación entre equipos** | Ocho equipos tocando el mismo repositorio pasan más tiempo integrando que construyendo |
| **Erosión de las fronteras internas** | Sin una frontera ejecutable, nada impide que un módulo consulte directamente las tablas de otro. Con el tiempo, el diseño modular existe solo en el diagrama |

> **La última es la más insidiosa.** Un monolito bien modularizado tiene casi todas las
> ventajas de los microservicios sin casi ninguno de sus costos. El problema es que su
> modularidad es **una convención, no una restricción**: depende de que nadie la viole, y con
> suficientes manos y suficiente prisa, alguien la viola. La frontera de proceso de un
> microservicio, en cambio, **no se puede violar por descuido**.

### 1.2 Ley de Conway

> «Las organizaciones que diseñan sistemas están obligadas a producir diseños que son copias
> de las estructuras de comunicación de esas organizaciones.»
> — Melvin Conway, 1968

No es una metáfora: es una observación empírica repetidamente confirmada. Si cuatro equipos
construyen un sistema, el sistema tendrá cuatro partes y sus interfaces reflejarán cómo se
hablan esos equipos.

La consecuencia práctica es incómoda: **una arquitectura que contradice la estructura de la
organización no sobrevive.** Intentar imponer una descomposición en seis servicios a un único
equipo de tres personas produce seis servicios que en realidad se despliegan juntos; es decir,
un monolito con sobrecosto de red.

Esta ley reaparecerá en la sección 9, porque invierte el orden en que se suele pensar la
decisión.

---

## 2. Definición y delimitación

### 2.1 Definición

No existe una definición normativa de microservicios comparable a la NIST SP 800-145 para
cloud. La referencia más citada es la caracterización de Lewis y Fowler (2014):

> «El estilo arquitectónico de microservicios es un enfoque para desarrollar una aplicación
> como un conjunto de **servicios pequeños**, cada uno ejecutándose en **su propio proceso** y
> comunicándose mediante **mecanismos ligeros**, habitualmente una API sobre HTTP. Estos
> servicios se construyen alrededor de **capacidades de negocio** y se **despliegan de forma
> independiente** mediante maquinaria de despliegue completamente automatizada.»
> — James Lewis y Martin Fowler, *Microservices*, 2014

Newman (2021) propone una formulación más corta y más útil como criterio:

> «Los microservicios son servicios **desplegables de forma independiente**, modelados
> alrededor de un **dominio de negocio**. Se comunican entre sí por red y, como variante de
> una arquitectura orientada a servicios, ponen un énfasis fuerte en que los servicios sean
> independientemente desplegables.»
> — Sam Newman, *Building Microservices*, 2.ª ed., 2021

De las dos definiciones conviene retener los dos elementos que hacen de criterio operativo:
**despliegue independiente** y **frontera de dominio**. Todo lo demás es consecuencia.

### 2.2 Lo que «pequeño» no significa

El adjetivo *micro* es la mayor fuente de confusión del estilo. No se refiere a:

| «Pequeño» **no** es | Por qué |
|---|---|
| Un número de líneas de código | Un servicio de 200 líneas que necesita cuatro llamadas sincrónicas para responder está mal delimitado, aunque sea pequeño |
| Una sola tabla o entidad | Descomponer por entidad produce servicios anémicos que no hacen nada por sí solos |
| Un repositorio por servicio | El número de repositorios es una decisión de herramienta, no de arquitectura |
| Un contenedor | El empaquetado no determina la frontera |
| Una función | Eso es otro modelo (*serverless*), con otras propiedades |

La formulación más útil es: **un servicio es del tamaño correcto cuando tiene una sola razón
para cambiar.** Si dos cambios de negocio independientes obligan siempre a tocar el mismo
servicio, es demasiado grande. Si un solo cambio de negocio obliga a tocar tres servicios a la
vez, son demasiado pequeños —o la frontera está en el sitio equivocado, que es lo más
frecuente.

### 2.3 Lo que no es un microservicio

| Confusión habitual | Aclaración |
|---|---|
| «Tenemos microservicios porque usamos REST» | El protocolo no determina la arquitectura. Un monolito puede exponer REST; dos servicios pueden comunicarse por mensajes |
| «Tenemos microservicios porque usamos contenedores» | Los contenedores empaquetan; no delimitan dominios |
| «Tenemos microservicios porque usamos Kubernetes» | La plataforma orquesta lo que se le dé, monolito incluido |
| «Es SOA con otro nombre» | Comparten raíz, pero SOA admitía un bus de integración central y bases de datos compartidas; los microservicios rechazan ambos |
| «Son servicios pequeños» | Si se despliegan juntos, son un monolito repartido en varios procesos (sección 5) |

---

## 3. Los principios

Ocho principios, ordenados de más a menos citado. Los tres primeros son constitutivos: sin
ellos no hay microservicios. Los cinco siguientes son condiciones de viabilidad: sin ellos hay
microservicios, pero no funcionan.

### 3.1 Una capacidad de negocio por servicio

Cada servicio corresponde a algo que **el negocio reconoce como una actividad**: facturar,
gestionar el inventario, calcular envíos, autenticar. No a una capa técnica.

```mermaid
flowchart TB
    subgraph MAL["Descomposición por capa técnica — incorrecta"]
        direction LR
        W["Servicio de<br/>interfaz web"] --> L["Servicio de<br/>lógica"] --> D["Servicio de<br/>datos"]
    end
    subgraph BIEN["Descomposición por capacidad de negocio — correcta"]
        direction LR
        C["<b>Catálogo</b><br/>interfaz + lógica<br/>+ datos"]
        P["<b>Pedidos</b><br/>interfaz + lógica<br/>+ datos"]
        F["<b>Facturación</b><br/>interfaz + lógica<br/>+ datos"]
    end

    style W fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style L fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style D fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style C fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style P fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style F fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
```

La descomposición por capa técnica es un error frecuente porque parece ordenada. Su defecto se
revela al primer cambio funcional: **añadir un campo a un producto obliga a modificar y
desplegar los tres servicios en el orden correcto.** Se pagó el costo de distribuir y no se
obtuvo el beneficio: el despliegue sigue acoplado.

### 3.2 Autonomía de despliegue

**Es el criterio decisivo.** Un servicio debe poder desplegarse a producción sin coordinar con
ningún otro equipo y sin desplegar ningún otro servicio.

La prueba es simple y no admite matices: *¿puedo poner en producción una versión nueva de este
servicio, ahora mismo, sin tocar nada más?* Si la respuesta es no, no es un microservicio, por
muchos contenedores que tenga detrás.

De este principio se derivan exigencias concretas:

- **Compatibilidad hacia atrás obligatoria.** Si un servicio se despliega antes que sus
  consumidores, su versión nueva debe seguir atendiendo a la vieja.
- **Ninguna base de datos compartida.** Un cambio de esquema que obligue a desplegar dos
  servicios a la vez destruye la autonomía (3.3).
- **Pruebas que no requieran el sistema completo.** Si validar un cambio exige levantar los
  doce servicios, el despliegue vuelve a estar acoplado de hecho.

### 3.3 Propiedad exclusiva de los datos

Cada servicio es **el único** que accede a su almacén de datos. Nadie más lee sus tablas, y
mucho menos las escribe. Quien necesite esos datos los pide por la API.

```mermaid
flowchart LR
    subgraph MAL2["Base de datos compartida — antipatrón"]
        direction TB
        A1["Catálogo"] --> BD[("Base de datos<br/>única")]
        A2["Pedidos"] --> BD
        A3["Facturación"] --> BD
    end
    subgraph BIEN2["Un almacén por servicio"]
        direction TB
        B1["Catálogo"] --> D1[("datos del<br/>catálogo")]
        B2["Pedidos"] --> D2[("datos de<br/>pedidos")]
        B2 -.->|"API"| B1
    end

    style A1 fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style A2 fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style A3 fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style BD fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style B1 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style B2 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style D1 fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
    style D2 fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

La razón no es purismo. Una base de datos compartida es **un contrato implícito que nadie
versiona**: su esquema queda acoplado a todos los servicios que lo leen, y cualquier cambio se
convierte en una negociación con todos ellos. Es la vía más rápida al monolito distribuido.

El precio de este principio es alto y hay que enunciarlo: **se renuncia a las uniones (*joins*)
entre dominios y a las transacciones que los abarcan.** La sección 7 trata ese precio.

### 3.4 Comunicación solo por contratos explícitos

Toda interacción pasa por una interfaz publicada, versionada y documentada. Nada de archivos
compartidos, tablas comunes ni memoria compartida.

El contrato es la **única** cosa de un servicio que sus consumidores pueden conocer. Todo lo
demás —lenguaje, esquema interno, bibliotecas, estructura del código— es libre precisamente
porque es invisible.

> Esta es la contrapartida de 3.3: si no se puede mirar dentro, la frontera se vuelve real.
> El contrato se trabaja en detalle en la **Semana 6**, con OpenAPI.

### 3.5 Descentralización del gobierno técnico y de los datos

Cada equipo elige las herramientas de su servicio. Un servicio de informes puede usar un motor
analítico; uno de catálogo, un índice de búsqueda; uno de pedidos, una base relacional.

Hay que ser honestos sobre el límite de este principio. La heterogeneidad **tiene un costo
que crece rápido**: cada tecnología añadida implica operarla, actualizarla, parchearla,
monitorizarla y encontrar quien la conozca. En la práctica, las organizaciones maduras no
maximizan la libertad: definen un conjunto pequeño de opciones recomendadas y exigen
justificación para salirse de él. La libertad **técnicamente posible** rara vez es la
**organizativamente sensata**.

### 3.6 Diseño para el fallo

En un monolito, una llamada entre módulos no falla. En un sistema distribuido, toda llamada
remota puede fallar, tardar indefinidamente o responder a medias. Eso **no es una situación
excepcional: es el régimen normal de operación.**

Lo que exige:

| Mecanismo | Qué resuelve |
|---|---|
| Tiempos de espera | Una llamada sin límite de espera bloquea un hilo indefinidamente |
| Reintentos con retroceso | Un fallo transitorio no debe propagarse al usuario |
| Idempotencia | Un reintento no debe duplicar el efecto (sección 7.5) |
| Interruptor de circuito | Deja de llamar a lo que está caído, en lugar de agravar su situación |
| Degradación parcial | Que falle una función, no el sistema |
| Aislamiento de recursos | Que un servicio lento no agote los hilos de quien lo llama |

Todos estos mecanismos se construyen y se miden en el **Laboratorio 03** (Semana 6).

### 3.7 Automatización como condición previa

Operar a mano tres servicios es incómodo; operar a mano treinta es imposible. La aritmética lo
explica sin más: si desplegar un servicio requiere veinte minutos de trabajo manual, treinta
servicios desplegados dos veces por semana consumen una jornada completa por semana, solo en
despliegues.

Por eso la integración y la entrega continuas, la infraestructura declarativa y el despliegue
automatizado **no son prácticas complementarias de los microservicios: son requisitos previos**.
Una organización que no los tiene no se vuelve ágil adoptando microservicios; se vuelve más
lenta.

### 3.8 Observabilidad desde el diseño

En un monolito, diagnosticar un problema es leer un registro y una pila de llamadas. En un
sistema distribuido, una petición atraviesa seis procesos y la información está repartida en
seis sitios.

De ahí que la instrumentación —registro estructurado, métricas, identificador de correlación,
rastreo— sea parte del diseño del servicio y no una tarea posterior. Es el objeto de la
**Semana 7**.

### 3.9 Lista de verificación

Para juzgar si un sistema concreto sigue el estilo:

| # | Pregunta | Sí / No |
|---|---|---|
| 1 | ¿Cada servicio corresponde a una capacidad que el negocio reconoce? | |
| 2 | ¿Puede desplegarse cualquier servicio sin desplegar otro? | |
| 3 | ¿Tiene cada servicio su propio almacén, al que nadie más accede? | |
| 4 | ¿Toda comunicación pasa por un contrato publicado y versionado? | |
| 5 | ¿Puede un servicio cambiar su tecnología interna sin avisar a nadie? | |
| 6 | ¿Está previsto el comportamiento de cada servicio cuando su dependencia falla? | |
| 7 | ¿Está automatizado el despliegue de punta a punta? | |
| 8 | ¿Se puede seguir una petición concreta a través de todos los servicios? | |

**Un «no» en la 2 o en la 3 invalida la arquitectura**, no la degrada: lo que hay es un
monolito distribuido. Un «no» en la 7 o la 8 significa que la arquitectura es correcta pero no
es operable.

---

## 4. Dónde va la frontera: contexto acotado

La pregunta difícil de los microservicios no es cómo construirlos, sino **dónde cortar**. Una
frontera mal puesta es muy costosa de mover, porque mover una frontera implica migrar datos,
cambiar contratos y coordinar equipos.

### 4.1 Contexto acotado

El instrumento conceptual viene del **diseño guiado por el dominio** (Evans, 2003). Un
**contexto acotado** (*bounded context*) es una región del dominio dentro de la cual un
conjunto de términos tiene **un significado único y coherente**.

La clave está en que el mismo término significa cosas distintas en contextos distintos, y eso
no es un defecto del vocabulario: es la señal de que hay dos contextos.

| Término | En Ventas significa | En Logística significa | En Facturación significa |
|---|---|---|---|
| **Cliente** | Un contacto con historial de compras y potencial | Una dirección de entrega con restricciones horarias | Un NIT con condiciones de pago y cupo de crédito |
| **Producto** | Nombre, foto, precio, descripción | Peso, volumen, fragilidad, ubicación en bodega | Código fiscal, tasa de IVA, centro de costo |
| **Pedido** | Una intención de compra | Una orden de picking y despacho | Un documento con consecuencias tributarias |

> **Esta tabla es la herramienta de descomposición más útil de la sección.** Cuando un equipo
> discute durante una hora «qué es exactamente un cliente» y no llega a un acuerdo, la
> conclusión correcta no es seguir discutiendo hasta imponer una definición única: es que hay
> **tres contextos** y cada uno necesita la suya. Forzar un modelo canónico de «cliente» que
> sirva a los tres produce una entidad con cuarenta campos de los que cada consumidor usa seis,
> acoplada a todos ellos.

### 4.2 Estrategias de descomposición

| Estrategia | Cómo | Valoración |
|---|---|---|
| Por **capacidad de negocio** | Cada servicio hace algo que el negocio nombra | **Recomendada.** Alinea el sistema con la organización |
| Por **subdominio** (DDD) | Identificar contextos acotados y hacer uno por contexto | **Recomendada.** Más rigurosa, requiere acceso a expertos del dominio |
| Por **volatilidad** | Aislar lo que cambia muy a menudo de lo que casi nunca cambia | Útil como criterio secundario |
| Por **requisito no funcional** | Separar lo que necesita escalar o aislarse distinto | Útil como criterio secundario, y a veces decisivo |
| Por **capa técnica** | Interfaz, lógica, datos | **Antipatrón.** Acopla el despliegue (3.1) |
| Por **entidad de datos** | Un servicio por tabla | **Antipatrón.** Produce servicios anémicos y mucha conversación de red |
| Por **estructura del organigrama** | Un servicio por equipo existente | **Peligroso.** Puede coincidir con 4.1 o fosilizar una organización mal diseñada |

### 4.3 Dos heurísticas prácticas

**Primera: ¿qué cambia junto?** Revisar el historial del repositorio. Los archivos que
aparecen modificados en los mismos *commits*, una y otra vez, pertenecen al mismo servicio.
Separarlos convierte un cambio local en un cambio coordinado. Es una medida objetiva y
disponible: no requiere opinar, requiere mirar.

**Segunda: ¿dónde está la frontera transaccional?** Si dos operaciones deben ocurrir
atómicamente —o las dos, o ninguna— ponerlas en servicios distintos obliga a construir
consistencia eventual y compensaciones (sección 7). A veces es inevitable; pero si se puede
evitar, se evita. **La frontera de servicio ideal coincide con la frontera transaccional.**

### 4.4 El acoplamiento no desaparece: se traslada

Es el malentendido más costoso del estilo. Partir un sistema no elimina las dependencias entre
sus partes; cambia **la forma** que toman. Newman (2021) distingue cuatro tipos, de más a menos
dañino:

| Tipo | Qué es | Gravedad |
|---|---|---|
| **De implementación** | Un servicio depende de cómo otro está hecho por dentro: su esquema, sus tablas | **El peor.** Es lo que produce una base de datos compartida |
| **Temporal** | A debe esperar la respuesta de B para poder responder | Alto. Propaga latencia y fallos. Se reduce con mensajería asíncrona |
| **De despliegue** | A y B deben desplegarse juntos | Alto. Niega el principio 3.2 |
| **De dominio** | A necesita conceptos del dominio de B | **Inevitable y aceptable.** Es el único acoplamiento que debería quedar |

**El objetivo del diseño no es cero acoplamiento: es dejar solo el de dominio.** Un sistema sin
ningún acoplamiento es un sistema cuyas partes no colaboran, es decir, varios sistemas.

---

## 5. El monolito distribuido

Es el resultado más común de aplicar el estilo sin cumplir sus principios, y merece nombre
propio porque **es peor que el monolito del que se partió**: tiene todas sus desventajas más
las de la distribución.

### 5.1 Síntomas

| Síntoma observable | Principio incumplido |
|---|---|
| Los despliegues se coordinan en una ventana común, con un orden establecido | 3.2 |
| Varios servicios leen o escriben las mismas tablas | 3.3 |
| Un cambio funcional obliga a modificar cuatro servicios | 4.1 — la frontera está mal puesta |
| Hay un documento con el orden en que hay que arrancar los servicios | 3.6 — nadie tolera la ausencia del otro |
| Atender una petición requiere seis llamadas sincrónicas encadenadas | 4.4 — acoplamiento temporal |
| Probar un cambio exige levantar todo el sistema | 3.2 |
| Existe una biblioteca compartida que, al cambiar, obliga a desplegar todos los servicios | 3.2 y 3.5 |

> **La última fila es sutil y muy frecuente.** Una biblioteca común con los modelos de datos
> del dominio parece buena ingeniería —evita duplicar código— y en realidad reintroduce el
> acoplamiento de despliegue por la puerta de atrás. Compartir código **técnico** (un cliente
> HTTP, una utilidad de registro) suele ser aceptable; compartir código **de dominio** convierte
> la biblioteca en una base de datos compartida en forma de paquete.

### 5.2 Por qué es peor

| | Monolito | Monolito distribuido | Microservicios |
|---|---|---|---|
| Despliegue coordinado | Sí, pero es **uno** | Sí, y son **muchos** | No |
| Las llamadas fallan por red | No | **Sí** | Sí |
| Transacciones locales | Sí | **No** | No |
| Depuración | Una pila de llamadas | **Correlacionar N registros** | Correlacionar N registros |
| Escalamiento selectivo | No | **No** | Sí |
| Autonomía de los equipos | Baja | **Baja** | Alta |

Las columnas segunda y tercera muestran el problema: el monolito distribuido **paga todos los
costos de la distribución sin obtener ninguno de sus beneficios**.

---

## 6. El costo de distribuir

### 6.1 Las ocho falacias de la computación distribuida

Formuladas por Peter Deutsch en Sun Microsystems (1994) y ampliadas por James Gosling, son
ocho supuestos que todo programador sin experiencia en sistemas distribuidos da por ciertos, y
que son falsos. No son una curiosidad histórica: cada una corresponde a un fallo concreto en
producción.

| # | Falacia | Consecuencia práctica |
|---|---|---|
| 1 | **La red es confiable** | Toda llamada necesita plan para el fallo: tiempo de espera, reintento, respuesta degradada |
| 2 | **La latencia es cero** | Una llamada local tarda nanosegundos; una remota, milisegundos. Seis órdenes de magnitud |
| 3 | **El ancho de banda es infinito** | Mover objetos grandes por red tiene un costo que una llamada local no tiene |
| 4 | **La red es segura** | El tráfico interno también requiere cifrado y autenticación entre servicios |
| 5 | **La topología no cambia** | Las direcciones cambian: los pods se recrean. Hay que descubrir servicios, no fijar direcciones |
| 6 | **Hay un solo administrador** | Cada servicio puede tener dueño distinto, con sus propias ventanas de mantenimiento |
| 7 | **El costo de transporte es cero** | Serializar, enviar y deserializar consume CPU y dinero |
| 8 | **La red es homogénea** | Protocolos, versiones y codificaciones distintas coexisten |

### 6.2 La aritmética de la latencia

Una operación que en un monolito era una llamada a función puede convertirse en diez llamadas
de red. Con 2 ms por llamada en la misma red local, son 20 ms añadidos. Entre zonas de
disponibilidad distintas, 10 ms por llamada: 100 ms.

El problema aparece al encadenarlas: si A llama a B, que llama a C, que llama a D, la latencia
se **suma**, y el usuario espera el total.

### 6.3 La aritmética de la disponibilidad

Es la cuenta que más sorprende. Si un servicio tiene disponibilidad del 99,9 % y debe llamar
sincrónicamente a otros nueve con la misma disponibilidad, y **todos** deben responder para que
la operación tenga éxito:

```
0,999 ^ 10 = 0,990  →  99,0 %
```

La disponibilidad cayó del 99,9 % (unas 9 horas de indisponibilidad al año) al 99,0 % (unas
88 horas). **Multiplicar dependencias sincrónicas divide la disponibilidad.**

De aquí salen dos de las decisiones de diseño más importantes del estilo:

1. **Reducir las dependencias sincrónicas**: si la operación puede completarse enviando un
   mensaje y respondiendo después, la disponibilidad deja de multiplicarse.
2. **Degradación parcial**: si de los diez servicios solo tres son imprescindibles, el sistema
   puede responder sin los otros siete, con menos información. Es lo que se construye en el
   Laboratorio 03.

### 6.4 Los costos que no se ven en el diagrama

| Costo | Detalle |
|---|---|
| **Operativo** | Observabilidad, canalizaciones de despliegue, gestión de secretos, descubrimiento, orquestación. Infraestructura que un monolito no necesita |
| **Cognitivo** | Nadie entiende el sistema completo. Diagnosticar exige coordinar a varias personas |
| **De pruebas** | Las pruebas de integración de punta a punta se vuelven lentas y frágiles; hay que sustituirlas por pruebas de contrato |
| **De consistencia** | Lo que la base de datos hacía gratis ahora es código de aplicación (sección 7) |
| **De versionado** | N servicios en M versiones compatibles entre sí es una matriz que hay que gestionar |
| **De red** | En la nube, el tráfico entre zonas se factura |

---

## 7. Consistencia: el precio de partir la base de datos

El principio 3.3 tiene una consecuencia que suele descubrirse tarde y duele.

### 7.1 Lo que se pierde

En un monolito, esto es trivial:

```
BEGIN TRANSACTION
  descontar inventario
  crear pedido
  registrar cobro
COMMIT        -- o las tres, o ninguna
```

Con inventario, pedidos y cobros en tres servicios con tres almacenes, **esa transacción no
existe**. Las tres operaciones pueden tener éxito, fallar, o —el caso interesante— tener éxito
las dos primeras y fallar la tercera.

### 7.2 Por qué no se usa una transacción distribuida

Existe un mecanismo, el **compromiso en dos fases** (*two-phase commit*, 2PC), y en la práctica
se evita por tres razones:

- **Bloquea recursos** en todos los participantes hasta que el más lento responda.
- **El coordinador es un punto único de fallo**: si cae entre las dos fases, los participantes
  quedan bloqueados sin saber qué hacer.
- **No escala**, y muchos almacenes modernos simplemente no lo soportan.

### 7.3 El teorema CAP, enunciado correctamente

El teorema de Brewer (2000), formalizado por Gilbert y Lynch (2002), se cita mal con mucha
frecuencia. **No** dice «elija dos de tres» entre consistencia, disponibilidad y tolerancia a
particiones.

Lo que dice es más preciso y más útil: en un sistema distribuido, **las particiones de red
ocurren** —no son opcionales—, y cuando ocurren hay que elegir entre:

- **Consistencia**: rechazar las operaciones que no se puedan confirmar en todas las réplicas.
- **Disponibilidad**: seguir respondiendo, aceptando que las réplicas difieran un tiempo.

Fuera de la partición, no hay nada que elegir: se puede tener ambas. La elección es **sobre el
comportamiento durante el fallo**, y es una decisión de negocio antes que técnica. Un carrito
de compras puede preferir disponibilidad; un asiento de diario contable, consistencia.

### 7.4 Consistencia eventual

La alternativa practicable es aceptar que los datos de distintos servicios estarán
**temporalmente desalineados** y converjan después.

Esto **no es un defecto que se tolera: es un requisito que se diseña**, y tiene consecuencias
que salen del ámbito técnico:

| Ámbito | Qué hay que decidir |
|---|---|
| Negocio | ¿Es aceptable vender una unidad que ya no está en inventario? ¿Qué se hace entonces? |
| Interfaz | Mostrar «procesando» en lugar de un estado definitivo que todavía no existe |
| Operación | ¿Cómo se detecta y resuelve una divergencia que no convergió? |

> **Y aquí hay un punto que conviene decir en voz alta:** la mayoría de los negocios ya
> funcionaban con consistencia eventual antes de la informática. Un pedido telefónico, un
> inventario que se reconcilia cada noche, una transferencia que tarda un día: todos son
> consistencia eventual con otro nombre. La consistencia inmediata es una comodidad que
> introdujo la base de datos relacional, no un requisito natural del mundo.

### 7.5 Sagas y compensación

El patrón habitual para operaciones que abarcan varios servicios es la **saga**: una secuencia
de transacciones locales, cada una con su **transacción compensatoria** por si hay que
deshacerla.

```mermaid
flowchart LR
    T1["Reservar<br/>inventario"] --> T2["Crear<br/>pedido"] --> T3["Cobrar"]
    T3 -.->|"si falla"| C2["Anular<br/>pedido"] -.-> C1["Liberar<br/>inventario"]

    style T1 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style T2 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style T3 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C1 fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
    style C2 fill:#FFFFFF,stroke:#8A8F9A,color:#15171C
```

Hay que notar la diferencia con una reversión de base de datos: **compensar no es deshacer.**
Si ya se envió un correo de confirmación, no se puede «desenviar»; hay que enviar otro de
anulación. Si ya se cobró, no se borra el cobro: se emite una devolución, que queda registrada.
**La compensación deja huella, y esa huella es visible para el negocio.**

### 7.6 Idempotencia

Al reintentar una llamada cuya respuesta no llegó, no se sabe si la operación se ejecutó. Las
dos opciones son reintentar —y arriesgar duplicar— o no reintentar —y arriesgar perder.

La entrega **exactamente una vez** no es alcanzable en un sistema distribuido. Lo que se hace
es entregar **al menos una vez** y hacer que la operación sea **idempotente**: que repetirla
produzca el mismo resultado que ejecutarla una sola vez.

El mecanismo habitual es que el cliente genere un identificador único de la operación y el
servidor recuerde los que ya procesó. Se implementa y se mide en el **Laboratorio 03**.

---

## 8. Cuándo no hacer microservicios

Esta sección es parte del contenido, no un descargo de responsabilidad. El criterio para
**no** adoptar el estilo es tan evaluable como el criterio para adoptarlo, y la Actividad 4 lo
exige explícitamente.

### 8.1 Requisitos previos

Fowler lo formula como el principio de «hay que medir esta altura» (*you must be this tall*):
hay capacidades sin las cuales los microservicios empeoran la situación.

| Requisito | Si falta |
|---|---|
| Despliegue automatizado de punta a punta | Cada despliegue es un evento manual; con N servicios, es inviable |
| Observabilidad: registros centralizados, métricas, rastreo | Los fallos son indiagnosticables |
| Aprovisionamiento rápido de infraestructura | Crear un servicio nuevo tarda semanas y nadie lo crea |
| Equipos con autonomía real de decisión y despliegue | La arquitectura promete independencia que la organización no concede |
| Conocimiento del dominio suficiente para trazar fronteras | Las fronteras quedan mal y moverlas es carísimo |
| Capacidad de operar lo que se construye | Nadie responde cuando un servicio falla de noche |

### 8.2 Cuándo un monolito modular es la respuesta correcta

| Situación | Razón |
|---|---|
| **Producto nuevo, dominio no comprendido** | Las fronteras se descubren construyendo. Fijarlas pronto, en código distribuido, es apostar antes de ver las cartas |
| **Equipo pequeño** (menos de 8–10 personas) | El costo de coordinación que los microservicios resuelven no existe todavía |
| **Carga uniforme y predecible** | Sin necesidad de escalamiento selectivo, se paga el costo sin el beneficio |
| **Dominio intrínsecamente transaccional** | Si casi todas las operaciones deben ser atómicas, distribuir multiplica la complejidad |
| **Sin madurez operativa** | Sección 8.1 |

### 8.3 Monolito primero

La recomendación de Fowler (2015), coherente con la de Newman:

> **Empezar con un monolito bien modularizado y extraer servicios cuando el dolor concreto lo
> justifique.**

El argumento es que la información necesaria para trazar fronteras correctas **se obtiene
operando el sistema**, no diseñándolo. Un monolito modular permite mover una frontera con una
refactorización; un sistema distribuido exige migrar datos, versionar contratos y coordinar
despliegues.

El patrón de migración se llama **higuera estranguladora** (*strangler fig*): se intercepta el
tráfico, se extrae una capacidad a un servicio nuevo, se redirige su tráfico, se verifica, y se
repite. El monolito se va vaciando en lugar de reescribirse de golpe.

> **La reescritura completa —el «gran rediseño»— es el modo de fallo más documentado de la
> industria.** Se sustituye un sistema que funciona y nadie entiende por uno que nadie ha
> probado, mientras el primero sigue teniendo que evolucionar.

### 8.4 Y una observación sobre el sentido inverso

También existe el caso contrario, y está documentado: organizaciones que adoptaron
microservicios sin necesitarlos y **consolidaron** después parte de sus servicios, con mejoras
medibles en latencia y costo. Que el estilo esté de moda no lo convierte en el destino
obligatorio de toda arquitectura. **La decisión correcta depende del contexto, y argumentarla
es el trabajo del arquitecto.**

---

## 9. La condición organizativa

La Ley de Conway (1.2) tiene una consecuencia que invierte el orden habitual del razonamiento.

Si la estructura del sistema reproduce la estructura de comunicación de la organización,
entonces **no se puede imponer una arquitectura que la organización no puede sostener**. De ahí
la *maniobra inversa de Conway*: cuando se quiere una arquitectura determinada, se organiza a
los equipos de la forma que la produciría.

| Modelo organizativo | Arquitectura que tiende a producir |
|---|---|
| Equipos por capa técnica (frontend, backend, DBA) | Arquitectura por capas; cada funcionalidad cruza tres equipos |
| Equipos por capacidad de negocio, con autonomía de despliegue | Servicios por capacidad de negocio |
| Un equipo central de operaciones que despliega todo | Despliegue acoplado, por mucho que los servicios estén separados |

Dos consecuencias prácticas:

- **«Tú lo construyes, tú lo operas.»** Si el equipo que escribe el servicio no responde
  cuando falla, la retroalimentación que mejora la fiabilidad no llega a quien puede actuar.
- **Carga cognitiva como límite de tamaño.** Un equipo solo puede tener en la cabeza un número
  limitado de servicios. Ese límite, y no un criterio técnico, es lo que suele fijar cuántos
  servicios tiene sentido tener.

---

## 10. Síntesis: la cadena argumental de la semana

```mermaid
flowchart TB
    E["<b>Elasticidad</b><br/>el entorno crea y destruye<br/>instancias continuamente"]
    H["<b>Escalamiento horizontal</b><br/>N copias idénticas"]
    S["<b>Instancias intercambiables</b><br/>sin estado local"]
    X["<b>Estado externalizado</b><br/>¿quién es dueño de qué dato?"]
    F["<b>Fronteras de propiedad</b><br/>contexto acotado"]
    M["<b>Descomposición en servicios</b><br/>desplegables de forma independiente"]
    C["<b>Y su costo</b><br/>latencia, disponibilidad multiplicada,<br/>consistencia eventual,<br/>carga operativa"]

    E --> H --> S --> X --> F --> M --> C

    style E fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
    style H fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style S fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style X fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style F fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style M fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

La conclusión de la semana no es «los microservicios son mejores». Es que **la elasticidad del
entorno cloud impone condiciones al software, los microservicios son una respuesta coherente a
esas condiciones, y esa respuesta tiene un precio que hay que saber calcular antes de
pagarlo.**

El [Laboratorio 01](03-laboratorio-01-entorno.md) hace visible el eslabón más importante de esa
cadena: por qué una aplicación con estado en memoria **no puede** replicarse. Es el paso de
«instancias intercambiables» a «estado externalizado», comprobado empíricamente en diez
minutos.

---

## 11. Glosario de la semana

| Término | Definición |
|---|---|
| **Monolito** | Aplicación desplegada como una sola unidad: un artefacto, un proceso, un almacén de datos. |
| **Monolito modular** | Monolito con fronteras internas explícitas entre módulos, mantenidas por convención y no por el despliegue. |
| **Monolito distribuido** | Conjunto de servicios separados que deben desplegarse juntos o comparten almacén; acumula los costos de ambos estilos. |
| **Microservicio** | Servicio desplegable de forma independiente, modelado alrededor de un dominio de negocio, que se comunica por red mediante contratos explícitos. |
| **Autonomía de despliegue** | Capacidad de poner en producción una versión nueva de un servicio sin desplegar ningún otro ni coordinar con otro equipo. |
| **Base de datos por servicio** | Principio según el cual cada servicio es el único que accede a su almacén de datos. |
| **Contexto acotado** (*bounded context*) | Región del dominio en la que un conjunto de términos tiene un significado único y coherente. |
| **Lenguaje ubicuo** | Vocabulario compartido entre expertos del dominio y desarrolladores dentro de un contexto acotado. |
| **Capacidad de negocio** | Actividad que la organización reconoce y nombra: facturar, despachar, autenticar. |
| **Acoplamiento de implementación** | Dependencia de un servicio respecto de la estructura interna de otro. El más dañino. |
| **Acoplamiento temporal** | Dependencia que obliga a un servicio a esperar la respuesta de otro para poder responder. |
| **Acoplamiento de despliegue** | Necesidad de desplegar dos o más servicios al mismo tiempo. |
| **Acoplamiento de dominio** | Dependencia respecto de los conceptos de negocio de otro servicio. Inevitable y aceptable. |
| **Ley de Conway** | La estructura de un sistema reproduce la estructura de comunicación de la organización que lo construye. |
| **Maniobra inversa de Conway** | Reorganizar los equipos para inducir la arquitectura deseada. |
| **Falacias de la computación distribuida** | Ocho supuestos falsos sobre la red (Deutsch, 1994) que originan fallos recurrentes en sistemas distribuidos. |
| **Teorema CAP** | Ante una partición de red, un sistema distribuido debe elegir entre consistencia y disponibilidad. |
| **Consistencia eventual** | Garantía de que, sin nuevas escrituras, las réplicas converjan al mismo estado tras un intervalo no acotado. |
| **Compromiso en dos fases** (2PC) | Protocolo de transacción distribuida; se evita por bloqueo, punto único de fallo y falta de escalabilidad. |
| **Saga** | Secuencia de transacciones locales, cada una con su transacción compensatoria, que sustituye a una transacción distribuida. |
| **Transacción compensatoria** | Operación que contrarresta el efecto de otra ya confirmada. No la deshace: deja huella. |
| **Idempotencia** | Propiedad de una operación cuya repetición produce el mismo resultado que una sola ejecución. |
| **Entrega al menos una vez** | Garantía de mensajería que admite duplicados y exige idempotencia en el receptor. |
| **Higuera estranguladora** (*strangler fig*) | Patrón de migración incremental: extraer capacidades de un monolito y redirigir su tráfico, en lugar de reescribir. |
| **Monolito primero** | Recomendación de iniciar con un monolito modular y extraer servicios cuando un dolor concreto lo justifique. |
| **Tú lo construyes, tú lo operas** | Principio por el cual el equipo que desarrolla un servicio responde por su operación. |
| **Carga cognitiva** | Cantidad de sistema que un equipo puede sostener mentalmente; límite práctico al número de servicios por equipo. |

---

## 12. Ejercicio de decisión arquitectónica (trabajo independiente, 1 h)

Para cada caso, decida entre **(a)** monolito modular, **(b)** monolito con una o dos
capacidades extraídas, o **(c)** microservicios. Justifique en cinco líneas, citando al menos
un principio de la sección 3 o un requisito de la 8.1. **No hay una única respuesta correcta;
se evalúa el argumento.**

1. Una cooperativa financiera de 40 000 asociados reemplaza su sistema de cartera. El equipo
   son 5 desarrolladores. Casi toda operación debe ser atómica y auditable. La carga es
   estable, con pico el día de pago.

2. Un comercio electrónico con 7 años de monolito. Cuatro equipos, 25 desarrolladores. El
   módulo de búsqueda consume el 60 % de la CPU y se despliega tres veces al día; el de
   facturación, una vez por trimestre. Los despliegues duran dos horas y se hacen de noche.

3. Una empresa emergente de dos personas construye un producto que todavía no tiene usuarios.
   El fundador técnico quiere «empezar bien, con microservicios desde el principio, para no
   tener que migrar después».

4. Un hospital integra su historia clínica con laboratorio, farmacia e imágenes. Tres
   proveedores distintos, tres sistemas existentes. Un equipo interno de 6 personas sin
   experiencia en Kubernetes y sin despliegue automatizado.

5. Una plataforma de transporte: 200 desarrolladores, 15 equipos, carga con picos de 20× en
   horas punta, y necesidad de desplegar varias veces al día sin detener el servicio.

**Pregunta transversal.** Para el caso 2, enuncie **qué extraería primero** y **qué dato
observable** usaría para defender esa elección ante el comité de arquitectura.

---

## 13. Referencias

### Fuentes primarias

Conway, M. E. (1968). How do committees invent? *Datamation, 14*(4), 28–31.

Deutsch, L. P. (1994). *The eight fallacies of distributed computing*. Sun Microsystems.
Recogidas y comentadas en Rotem-Gal-Oz, A. (2006), *Fallacies of Distributed Computing
Explained*. <https://www.rgoarchitects.com/Files/fallacies.pdf>

Evans, E. (2003). *Domain-Driven Design: Tackling Complexity in the Heart of Software*.
Addison-Wesley. — Origen del concepto de contexto acotado.

Gilbert, S. y Lynch, N. (2002). Brewer's conjecture and the feasibility of consistent,
available, partition-tolerant web services. *ACM SIGACT News, 33*(2), 51–59. — Formalización
del teorema CAP.

Lewis, J. y Fowler, M. (2014). *Microservices: a definition of this new architectural term*.
<https://martinfowler.com/articles/microservices.html>

### Obligatorias de la semana

Newman, S. (2021). *Building Microservices: Designing Fine-Grained Systems* (2.ª ed.).
O'Reilly. — Capítulos 1 y 2.

Fowler, M. (2015). *MonolithFirst*. <https://martinfowler.com/bliki/MonolithFirst.html>

Fowler, M. (2014). *Microservice Prerequisites*.
<https://martinfowler.com/bliki/MicroservicePrerequisites.html>

### Complementarias

Richardson, C. (2018). *Microservices Patterns*. Manning. — Catálogo de patrones de
descomposición, saga y consistencia.

Skelton, M. y Pais, M. (2019). *Team Topologies*. IT Revolution. — La condición organizativa
de la sección 9, desarrollada.

Fowler, M. *StranglerFigApplication*.
<https://martinfowler.com/bliki/StranglerFigApplication.html>

Kleppmann, M. (2017). *Designing Data-Intensive Applications*. O'Reilly. — Capítulos 5, 7 y 9,
para consistencia y transacciones distribuidas.

Brewer, E. (2012). CAP twelve years later: how the «rules» have changed. *IEEE Computer,
45*(2), 23–29. — El propio autor corrige las lecturas simplificadas de su teorema.

---

| ← | Semana 1 | → |
|---|---|---|
| [Fundamentos cloud](01-fundamentos-cloud.md) | **Microservicios** | [Laboratorio 01](03-laboratorio-01-entorno.md) |
