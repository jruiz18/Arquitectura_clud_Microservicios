# Plan analítico del módulo

> Síntesis operativa del Plan Analítico de Curso (PAC) *Arquitecturas cloud y microservicios*,
> Maestría en Ingeniería de Software, IBERO. Este documento traduce el PAC a la
> organización de trabajo del repositorio; en caso de discrepancia, prevalece el PAC oficial.

## 1. Información general

| Campo | Valor |
|---|---|
| Nombre del módulo | Arquitecturas cloud y microservicios |
| Facultad / Área | Ingeniería |
| Programa académico | Maestría en Ingeniería de Software |
| Nivel de formación | Posgrado |
| Componente | Obligatorio |
| Tipo de módulo | Teórico – práctico |
| Ámbito de formación | Formación para la transformación profesional |
| Créditos | 3 |
| Semanas | 8 |
| HTD / HTI / Total | 48 / 96 / 144 horas |
| Autora | Magda Paola Fernández Echeverri |

## 2. Relación con la ruta formativa

El módulo pertenece a la **Línea 1: Ruta en Soluciones Tecnológicas Corporativas**, que
integra cuatro espacios académicos en secuencia:

```mermaid
flowchart LR
    A["Arquitectura y Diseño<br/>de Software Moderno"] --> B["Arquitecturas Cloud<br/>y Microservicios"]
    B --> C["Seguridad y Ciberseguridad<br/>en Software"]
    C --> D["Integración de Sistemas<br/>y Arquitecturas Empresariales"]
    style B fill:#f5b32e,stroke:#333,color:#000
```

El módulo **complementa** los conocimientos de arquitectura y diseño de software moderno y
**prepara** el terreno para seguridad, ciberseguridad e integración de sistemas.

## 3. Propósito del módulo

Que el estudiante comprenda los fundamentos, principios y tecnologías que sustentan el
diseño y desarrollo de aplicaciones basadas en computación en la nube y arquitecturas de
microservicios, de modo que pueda:

- Analizar los modelos de servicio y despliegue cloud y sus implicaciones arquitectónicas.
- Reconocer las características de las arquitecturas distribuidas y los criterios técnicos
  que permiten construir soluciones escalables, disponibles y adaptables.
- Aplicar contenerización (Docker), orquestación (Kubernetes) y diseño de APIs para
  implementar y desplegar soluciones.
- Valorar críticamente las ventajas, limitaciones y desafíos de adoptar arquitecturas
  distribuidas frente a los modelos tradicionales de desarrollo.

## 4. Conocimientos previos recomendados

- Fundamentos de ingeniería de software y principios de arquitectura y diseño de aplicaciones.
- Programación orientada a objetos y desarrollo de aplicaciones.
- Fundamentos de redes de computadores, protocolos de comunicación y servicios web.
- Bases de datos y gestión de información.
- Sistemas operativos y entornos de desarrollo de software.
- Herramientas de programación, control de versiones y ejecución de aplicaciones.

> Si alguno de estos puntos está flojo, la [Semana 1](../unidad-1/semana-01/README.md)
> incluye una evaluación diagnóstica y referencias de nivelación.

## 5. Competencia y resultados de aprendizaje

**Competencia general del programa.** Gestionar soluciones de software modernas, seguras,
escalables y de alta calidad, aplicando principios de arquitectura, metodologías ágiles,
automatización y estrategias de mantenimiento que respondan a las necesidades de
transformación digital en distintos entornos organizacionales.

**Unidad de competencia del módulo.** Implementar aplicaciones basadas en arquitecturas
cloud y microservicios, optimizando escalabilidad, resiliencia y despliegue ágil.

| RAE | Enunciado |
|---|---|
| **RAE 1** | Concluir sobre los fundamentos de la computación en la nube, contenedores, orquestación y principios de microservicios. |
| **RAE 2** | Evaluar los modelos de servicio y despliegue en la nube (IaaS, PaaS, SaaS) y su impacto en el diseño de arquitecturas basadas en microservicios. |
| **RAE 3** | Compartir apertura a la innovación tecnológica y responsabilidad en el manejo de recursos de infraestructura en entornos empresariales. |
| **RAE 4** | Desarrollar aplicaciones distribuidas en plataformas cloud aplicando buenas prácticas de integración y despliegue. |

## 6. Unidades de aprendizaje y contenidos

### Unidad 1 — Fundamentos de computación en la nube y arquitecturas de microservicios
*(RAE 1 · Semanas 1 a 3)*

- Fundamentos y características de la computación en la nube.
- Principios de arquitectura de microservicios y aplicaciones distribuidas.
- Contenedores y virtualización de aplicaciones con Docker.
- Fundamentos de orquestación de contenedores con Kubernetes.

### Unidad 2 — Modelos de servicio, despliegue y diseño de arquitecturas cloud
*(RAE 2 · Semanas 4 y 5)*

- Modelos de servicio cloud: IaaS, PaaS y SaaS.
- Modelos de despliegue en la nube: pública, privada, híbrida y multinube.
- Arquitecturas de referencia y patrones de diseño para microservicios en la nube.
- Criterios de selección de servicios cloud según escalabilidad, disponibilidad,
  seguridad y costos.

### Unidad 3 — Desarrollo, integración y despliegue de microservicios en cloud
*(RAE 3 y RAE 4 · Semanas 6 a 8)*

- Diseño y desarrollo de microservicios mediante APIs REST.
- Comunicación e integración de servicios en aplicaciones distribuidas.
- Implementación y despliegue de microservicios mediante Docker y Kubernetes.
- Buenas prácticas de monitoreo, optimización de recursos y gestión responsable de
  infraestructura cloud.

## 7. Metodología: ABP en cuatro pasos

El módulo adopta un enfoque **constructivista** con **Aprendizaje Basado en Problemas (ABP)**
como estrategia central. Los cuatro pasos del ABP se distribuyen a lo largo del semestre y
se evalúan en las tres tareas colaborativas:

| Paso ABP | Descripción | Dónde se evalúa |
|---|---|---|
| **1. Identificación del problema** | Reconocer situaciones empresariales en las que las arquitecturas cloud y microservicios mejoran disponibilidad, escalabilidad y evolución. Identificar necesidades, limitaciones y requerimientos. | [Actividad 2](../actividades/actividad-2-tarea-1.md) |
| **2. Investigación y análisis** | Recopilar y examinar información conceptual y técnica; analizar plataformas, patrones y criterios de escalabilidad, resiliencia, seguridad y costos. | [Actividad 4](../actividades/actividad-4-tarea-2.md) |
| **3. Desarrollo de soluciones** | Aplicar los conocimientos en ejercicios de diseño, desarrollo e implementación con Docker, Kubernetes, servicios cloud y APIs. | [Actividad 6](../actividades/actividad-6-tarea-3.md) |
| **4. Evaluación y reflexión** | Analizar resultados frente al problema, valorar decisiones arquitectónicas y reflexionar sobre uso responsable de la infraestructura. | [Actividad 6](../actividades/actividad-6-tarea-3.md) + autoevaluación |

**Consecuencia práctica:** los equipos de 2 a 3 estudiantes eligen **un caso empresarial en
la Actividad 2 y lo conservan hasta la Actividad 6**. No se cambia de caso a mitad del curso.

## 8. Sistema de evaluación

Ver el detalle en [Sistema de evaluación y rúbricas](04-evaluacion-y-rubricas.md).

| Tipo | Instrumento |
|---|---|
| Diagnóstica | Reconocimiento de saberes previos sobre arquitectura de software y computación en la nube |
| Formativa | 6 actividades: 3 cuestionarios individuales + 3 tareas colaborativas |
| Autoevaluación | Metacognición sobre el ser, el saber y el hacer |

## 9. Referencias

Ver [Bibliografía del módulo](05-bibliografia.md).
