# Mapa de actividades y entregables

Relación entre resultados de aprendizaje, unidades, actividades, modalidad de trabajo y
productos exigidos. Fuente: PAC, numeral 7 (Sistema de evaluación pedagógica) y documento
*Actividades Arquitecturas cloud y microservicios*.

## Tabla maestra

| # | Actividad | Unidad | RAE | Semana | Modalidad | Instrumento | Paso ABP | Entregable |
|---|---|---|---|---|---|---|---|---|
| — | Reconociendo saberes previos | — | — | 1 | Individual | Diagnóstica | — | Respuesta a la actividad planteada |
| 1 | Identificando los fundamentos de la computación en la nube y principios de microservicios | 1 | RAE 1 | 2 | Individual | **Cuestionario 1** (autocalificable) | — | Respuesta al cuestionario |
| 2 | Analizando tecnologías de contenedores y orquestación en arquitecturas de microservicios | 1 | RAE 1 | 3 | Colaborativa (2–3) | **Tarea 1** | Paso 1 | Informe de análisis de Docker y Kubernetes aplicado a un caso empresarial |
| 3 | Reconociendo los modelos de servicio y despliegue en la nube para soluciones empresariales | 2 | RAE 2 | 4 | Individual | **Cuestionario 2** | — | Respuesta al cuestionario |
| 4 | Evaluando alternativas de arquitecturas cloud para responder a necesidades empresariales | 2 | RAE 2 | 5 | Colaborativa (2–3) | **Tarea 2** | Paso 2 | Informe de evaluación y selección de arquitectura cloud + matriz comparativa |
| 5 | Identificando las prácticas de desarrollo, integración y despliegue de aplicaciones basadas en microservicios | 3 | RAE 3 | 6 | Individual | **Cuestionario 3** | — | Respuesta al cuestionario |
| 6 | Implementando aplicación basada en microservicios y valorando el uso responsable de recursos cloud | 3 | RAE 3 y RAE 4 | 8 | Colaborativa (2–3) | **Tarea 3** | Pasos 3 y 4 | Aplicación distribuida funcional + informe técnico con evidencias + rúbrica |
| — | Autoevaluación (metacognición: ser, saber, hacer) | — | — | 8 | Individual | Autoevaluación | — | Desarrollo de la autoevaluación |

## Saberes evaluados por actividad

| Act. | Saber cognitivo | Saber procedimental | Saber actitudinal |
|---|---|---|---|
| 1 | Conoce los fundamentos de la computación en la nube, contenedores, orquestación y principios de microservicios. | Identifica las características de los entornos cloud y diferencia las arquitecturas monolíticas de las basadas en microservicios. | Interés por comprender las tecnologías cloud y reconocimiento de su importancia. |
| 2 | Reconoce los fundamentos de la computación en la nube, contenedores, orquestación y principios de microservicios. | Analiza el funcionamiento de los contenedores y las herramientas de orquestación. | Valora la importancia de seleccionar tecnologías adecuadas. |
| 3 | Reconoce modelos de servicio IaaS, PaaS y SaaS y su impacto en el diseño de arquitecturas basadas en microservicios. | Diferencia modelos de servicio y despliegue cloud y relaciona sus características con las necesidades tecnológicas organizacionales. | Valora la importancia del análisis de alternativas tecnológicas antes de seleccionar servicios de computación en la nube. |
| 4 | Conoce patrones de diseño y arquitecturas de referencia cloud. | Compara alternativas arquitectónicas y selecciona modelos de servicio y despliegue de acuerdo con los requerimientos de un caso empresarial. | Pensamiento crítico al justificar decisiones tecnológicas considerando beneficios, limitaciones e implicaciones. |
| 5 | Reconoce los principios de la innovación tecnológica y responsabilidad en el manejo de recursos de infraestructura en entornos empresariales. | Identifica esos principios en entornos empresariales. | Actitud responsable frente a la innovación tecnológica. |
| 6 | Conoce los fundamentos del desarrollo de aplicaciones distribuidas en plataformas cloud. | Configura, adapta y despliega aplicaciones distribuidas en plataformas cloud. | Apertura frente al desarrollo de aplicaciones distribuidas en plataformas cloud. |

## Trazabilidad RAE → contenido → evidencia

```mermaid
flowchart TD
    RAE1["RAE 1 · Fundamentos cloud,<br/>contenedores, orquestación<br/>y microservicios"]
    RAE2["RAE 2 · Modelos de servicio<br/>y despliegue"]
    RAE3["RAE 3 · Innovación y<br/>responsabilidad sobre<br/>la infraestructura"]
    RAE4["RAE 4 · Aplicaciones<br/>distribuidas en cloud"]

    RAE1 --> U1["Unidad 1<br/>Semanas 1–3"]
    RAE2 --> U2["Unidad 2<br/>Semanas 4–5"]
    RAE3 --> U3["Unidad 3<br/>Semanas 6–8"]
    RAE4 --> U3

    U1 --> E1["Cuestionario 1<br/>+ Informe Docker/Kubernetes"]
    U2 --> E2["Cuestionario 2<br/>+ Informe de selección<br/>de arquitectura"]
    U3 --> E3["Cuestionario 3<br/>+ Aplicación desplegada<br/>e informe técnico"]
```

## Fichas detalladas

- [Actividad 1 · Cuestionario 1](../actividades/actividad-1-cuestionario-1.md)
- [Actividad 2 · Tarea 1](../actividades/actividad-2-tarea-1.md)
- [Actividad 3 · Cuestionario 2](../actividades/actividad-3-cuestionario-2.md)
- [Actividad 4 · Tarea 2](../actividades/actividad-4-tarea-2.md)
- [Actividad 5 · Cuestionario 3](../actividades/actividad-5-cuestionario-3.md)
- [Actividad 6 · Tarea 3](../actividades/actividad-6-tarea-3.md)
