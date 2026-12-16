# Recursos y lecturas — Semana 5

**Modelos de servicio y despliegue · arquitecturas de referencia y criterios de selección**

---

## Lectura central del eje 1

**Mell, P., y Grance, T. (2011).** *The NIST Definition of Cloud Computing* (NIST Special
Publication 800-145). U.S. Department of Commerce.
<https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-145.pdf>

En la Semana 1 se leyó la **sección 2**, de características esenciales. Esta semana toca la
**sección 3**: los tres modelos de servicio y los cuatro de despliegue. Son dos páginas, es la
fuente primaria y es la referencia que se espera ver citada en el informe de la Actividad 4.

**Qué leer con atención:** la fórmula con que están redactadas las tres definiciones de
servicio. Cada una se construye enunciando **lo que el consumidor no controla**, y ese es
justamente el criterio que distingue un modelo de otro.

**Preguntas que debe poder responder al terminar:**

1. ¿Cuántos modelos de despliegue define NIST, y cuál de ellos suele omitirse en los apuntes
   comerciales?
2. ¿Aparece la multinube en el documento? ¿Por qué?
3. Según la definición de PaaS, ¿qué control conserva el consumidor sobre el entorno de
   alojamiento?

---

## Lecturas centrales del eje 2

**Richardson, C.** *Microservices Patterns* — catálogo en línea.
<https://microservices.io/patterns/>

Referencia de consulta, no de lectura lineal. Para esta semana: los patrones de
descomposición, los de datos y los de comunicación externa.

**Qué leer con atención:** el apartado *resulting context* de cada ficha, que enuncia las
consecuencias. Es la parte que se pierde cuando los patrones se transmiten de oído, y la que
el informe de la Actividad 4 debe recoger.

**Amazon Web Services.** *AWS Well-Architected Framework* — introducción y los seis pilares.
<https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html>

No hace falta leerlo entero: con la introducción y el listado de preguntas de cada pilar es
suficiente. Sirve como andamio del análisis, porque sus pilares se corresponden casi uno a uno
con los cuatro criterios que el PAC pide comparar.

**Nygard, M. (2011).** *Documenting Architecture Decisions*.
<https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions>

Tres páginas. Propone el formato de registro de decisión arquitectónica (ADR). Se lee en diez
minutos y cambia cómo se redacta un informe de selección: el apartado de consecuencias
—positivas **y** negativas— es exactamente lo que la Actividad 4 evalúa como pensamiento
crítico.

---

## Normativa aplicable

**Congreso de Colombia. (2012).** *Ley 1581 de 2012*, por la cual se dictan disposiciones
generales para la protección de datos personales. **Título VIII**, transferencia internacional
de datos.

**Superintendencia de Industria y Comercio.** *Protección de datos personales* — normativa y
circulares vigentes. <https://www.sic.gov.co/proteccion-de-datos-personales>

> **Consúltese la fuente vigente y no estos apuntes.** La lista de países con nivel adecuado
> de protección y las circulares de la SIC se actualizan, y citar una versión antigua es un
> error de método, no un detalle. Si el caso del equipo maneja datos personales —y casi todos
> lo hacen—, esta consulta forma parte del informe.

---

## Lecturas de la unidad (PAC)

**Peña-Robayo, M., y Moreno, A. (2024).** Amenazas emergentes en la computación en la nube:
desafíos de seguridad y respuesta. *Revista Vínculos, 21*(1), 1–16.

Útil para el criterio de seguridad de la matriz comparativa: aporta vocabulario de amenazas
concretas en lugar de afirmaciones genéricas.

**Giraldo-Mejia, J. C., *et al.* (2025).** Arquitectura de microservicios en Azure para la
recuperación automatizada de incidentes. *Salud, Ciencia y Tecnología, 5*, 1–8.

Caso aplicado en un proveedor concreto. **Vale sobre todo como modelo de redacción** para la
Actividad 4: obsérvese cómo justifica las decisiones y qué nivel de detalle da en las
evidencias.

**Beltrán-López, C. E. (2025).** Cloud computing as an Industry 5.0 enabling technology.
*Revista Ingeniería e Investigación, 45*(2), 1–10. Universidad Nacional de Colombia.

Marco de contexto que el PAC invoca en su justificación.

### Complementarias que el PAC designa para la Unidad 2

**Mamani-Rodríguez, Z. E., *et al.* (2020).** Arquitectura de microservicios para el
desarrollo de aplicaciones web. *Industrial Data, 23*(2), 141–149.
<https://doi.org/10.15381/idata.v23i2.17278>

Artículo en español y de acceso abierto. Para la Actividad 4 sirve como **fuente citable en
español** cuando la matriz comparativa necesita respaldar las ventajas y los costos de
descomponer en microservicios sin remitir a bibliografía solo en inglés.

**Kim, G. (2009).** *Cómo manejar la tecnología de la información: Estudio de caso.* Pearson
Educación.

Referencia de gestión, no técnica. Aporta el ángulo que las fuentes de arquitectura no cubren:
qué significa para una organización asumir la operación de lo que decide desplegar. Útil para
la columna de costos operativos de la matriz, que es donde la mayoría de los informes falla.

> **Las seis referencias anteriores son las que el PAC designa para la Unidad 2**, tres
> obligatorias y tres complementarias (con NIST SP 800-145 entre estas últimas). El informe de
> la Actividad 4 se evalúa, entre otras cosas, por citarlas en APA 7.ª: **úselas, no las
> sustituya** por las del siguiente apartado, que están para ampliar.

---

## Lecturas complementarias

| Referencia | Para quién |
|---|---|
| Nygard, M. (2018). *Release It!* (2.ª ed.). Pragmatic Bookshelf | Quien quiera el origen del interruptor de circuito y del mamparo, con casos reales de producción |
| Richardson, C. (2018). *Microservices Patterns*. Manning | Quien quiera el catálogo extenso, con código |
| Microsoft. *Cloud Design Patterns*. <https://learn.microsoft.com/azure/architecture/patterns/> | Quien prefiera un catálogo organizado por problema en lugar de por categoría |
| Microsoft. *Azure Well-Architected Framework*. <https://learn.microsoft.com/azure/well-architected/> | Quien vaya a trabajar sobre Azure |
| Google Cloud. *Architecture Framework*. <https://cloud.google.com/architecture/framework> | Quien vaya a trabajar sobre Google Cloud |
| Kleppmann, M. (2017). *Designing Data-Intensive Applications*. O'Reilly | Quien quiera fundamentar los patrones de datos: capítulos 5, 7 y 11 |
| Fowler, M. *CQRS* y *Event Sourcing*. <https://martinfowler.com/bliki/CQRS.html> | Quien esté considerando esos dos patrones. Ambas entradas advierten de su costo |

---

## Herramientas de consulta

| Recurso | Para qué |
|---|---|
| Calculadora de precios de AWS · <https://calculator.aws/> | Estimar el costo de una alternativa con números, no con impresiones |
| Calculadora de precios de Azure · <https://azure.microsoft.com/pricing/calculator/> | Lo mismo, en Azure |
| Calculadora de Google Cloud · <https://cloud.google.com/products/calculator> | Lo mismo, en Google Cloud |
| Niveles de servicio publicados por cada proveedor | El número de disponibilidad comprometida que va en la matriz. **Anote la fecha de consulta** |

> **Para la matriz comparativa, use las calculadoras.** Un criterio de costos puntuado sin
> haber estimado nada es una impresión con forma de número. Y anote siempre la fecha de
> consulta: los precios cambian, y un precio sin fecha no se puede verificar.

---

## Material propio del módulo

| Recurso | Dónde |
|---|---|
| Eje 1 · Modelos de servicio y despliegue | [`01-modelos-de-servicio-y-despliegue.md`](01-modelos-de-servicio-y-despliegue.md) |
| Eje 2 · Arquitecturas, patrones y criterios | [`02-arquitecturas-y-criterios-de-seleccion.md`](02-arquitecturas-y-criterios-de-seleccion.md) |
| Guion de clase | [`06-guion-de-clase.md`](06-guion-de-clase.md) |
| Plantilla de matriz comparativa | [`../../recursos/plantillas/plantilla-matriz-comparativa.md`](../../recursos/plantillas/plantilla-matriz-comparativa.md) |
| Plantilla de informe APA | [`../../recursos/plantillas/plantilla-informe-apa.md`](../../recursos/plantillas/plantilla-informe-apa.md) |
| Plantilla de bitácora de IA | [`../../recursos/plantillas/plantilla-bitacora-ia.md`](../../recursos/plantillas/plantilla-bitacora-ia.md) |
| Glosario del módulo | [`../../recursos/glosario.md`](../../recursos/glosario.md) |
| Ficha de la Actividad 3 · Cuestionario 2 | [`../../actividades/actividad-3-cuestionario-2.md`](../../actividades/actividad-3-cuestionario-2.md) |
| Ficha de la Actividad 4 · Tarea 2 | [`../../actividades/actividad-4-tarea-2.md`](../../actividades/actividad-4-tarea-2.md) |

---

## Lo que esta semana deja fuera, a propósito

| Tema | Por qué queda fuera |
|---|---|
| **Precios concretos de los proveedores** | Cambian, y citarlos aquí garantizaría que estos apuntes queden desactualizados. Las calculadoras están arriba; la fecha de consulta se anota en el informe |
| **Certificaciones y normas** (ISO 27001, SOC 2, PCI DSS) | Se nombran como criterio de seguridad, pero auditar su contenido es materia de otro módulo |
| **Implementar los patrones** | La Semana 6 implementa API Gateway, descubrimiento, tiempos de espera, reintentos e idempotencia. Los de datos —saga, CQRS, event sourcing— se analizan pero no se implementan: cada uno es un proyecto |
| **Infraestructura como código** (Terraform, Pulumi) | Es la herramienta con la que se materializa la decisión de esta semana, y merece más de las 6 h disponibles |
| **FinOps** | La disciplina de gestión financiera del cloud. Esta semana da el criterio de costos; la Semana 7 lo mide; una práctica de FinOps completa excede el módulo |

---

## Checklist de la semana

- [ ] Leer NIST SP 800-145, **sección 3**.
- [ ] Revisar el catálogo de <https://microservices.io/patterns/>, al menos los patrones de
      datos y de comunicación externa, con sus consecuencias.
- [ ] Leer la introducción y los pilares del AWS Well-Architected Framework.
- [ ] Leer la entrada de Nygard sobre ADR.
- [ ] Consultar la normativa vigente de la SIC si el caso maneja datos personales.
- [ ] Resolver el [ejercicio del eje 1](01-modelos-de-servicio-y-despliegue.md) (1 h).
- [ ] Resolver el [ejercicio del eje 2](02-arquitecturas-y-criterios-de-seleccion.md) (2 h).
- [ ] Presentar la **Actividad 3 · Cuestionario 2**, que cierra esta semana.
- [ ] Empezar la matriz comparativa de la **Actividad 4** con el caso del equipo. Estimar al
      menos una alternativa con la calculadora del proveedor.

---

| ← | Semana 5 | → |
|---|---|---|
| [Eje 2 · Arquitecturas y criterios](02-arquitecturas-y-criterios-de-seleccion.md) | **Recursos** | [Guion de clase](06-guion-de-clase.md) |
