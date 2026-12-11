# Arquitecturas Cloud y Microservicios

Repositorio de documentación, material de clase y recursos prácticos del módulo
**Arquitecturas cloud y microservicios** de la **Maestría en Ingeniería de Software**
(Facultad de Ingeniería, IBERO).

| Dato | Valor |
|---|---|
| Nombre del módulo | Arquitecturas cloud y microservicios |
| Programa | Maestría en Ingeniería de Software |
| Nivel | Posgrado |
| Componente | Obligatorio |
| Tipo de módulo | Teórico – práctico |
| Ámbito | Formación para la transformación profesional |
| Créditos | 3 |
| Duración | 8 semanas · 7 de contenido + 1 de cierre |
| Horas de trabajo directo (HTD) | 48 |
| Horas de trabajo independiente (HTI) | 96 |
| Total | 144 horas |
| Autora del PAC | Magda Paola Fernández Echeverri |
| Ruta formativa | Línea 1 – Soluciones Tecnológicas Corporativas |

---

## Mapa del repositorio

```
docs/
├── 00-programa/        Plan analítico, cronograma, evaluación, bibliografía
├── unidad-1/           Fundamentos, microservicios, contenedores y orquestación
│   ├── semana-01/      Teoría · Fundamentos de la nube y microservicios
│   ├── semana-02/      Laboratorio 01 · Contenerización con Docker
│   ├── semana-03/      Teoría · Orquestación con Kubernetes
│   └── semana-04/      Laboratorio 02 · Despliegue en un clúster
├── unidad-2/           Modelos de servicio, despliegue y diseño de arquitecturas
│   └── semana-05/      Teoría · Modelos de servicio, despliegue y arquitecturas
├── unidad-3/           Desarrollo, integración y despliegue
│   ├── semana-06/      Laboratorio 03 · Comunicación entre microservicios
│   └── semana-07/      Laboratorio 04 · Despliegue cloud y observabilidad
├── cierre/
│   └── semana-08/      Socialización de notas, retroalimentación y autoevaluación
├── actividades/        Fichas de las 6 actividades calificables
└── recursos/           Plantillas, glosario y material transversal
```

## Puntos de entrada

| Si busca… | Vaya a |
|---|---|
| Qué se estudia y con qué propósito | [Plan analítico del módulo](docs/00-programa/01-plan-analitico.md) |
| Qué se hace cada semana | [Cronograma: 7 semanas de contenido + 1 de cierre](docs/00-programa/02-plan-8-semanas.md) |
| Qué se entrega y cuándo | [Mapa de actividades y entregables](docs/00-programa/03-mapa-actividades.md) |
| Cómo se califica | [Sistema de evaluación y rúbricas](docs/00-programa/04-evaluacion-y-rubricas.md) |
| Qué leer | [Bibliografía del módulo](docs/00-programa/05-bibliografia.md) |
| Cómo trabajar en el curso | [Guía del estudiante](docs/00-programa/06-guia-del-estudiante.md) |
| Empezar las clases | [Semana 1](docs/unidad-1/semana-01/README.md) |
| Los cuatro laboratorios | [01 · Docker](docs/unidad-1/semana-01/03-laboratorio-01-entorno.md) · [02 · Kubernetes](docs/unidad-1/semana-04/03-laboratorio-02-kubernetes.md) · [03 · Comunicación](docs/unidad-3/semana-06/03-laboratorio-03-comunicacion.md) · [04 · Observabilidad](docs/unidad-3/semana-07/03-laboratorio-04-despliegue-cloud.md) |

## Estructura pedagógica

El módulo se organiza en **3 unidades de aprendizaje**, **4 resultados de aprendizaje
esperados (RAE)** y **6 actividades calificables** (dos por unidad: un cuestionario
individual y una tarea colaborativa), articuladas mediante la estrategia de
**Aprendizaje Basado en Problemas (ABP)** en sus cuatro pasos.

```mermaid
flowchart LR
    U1["Unidad 1<br/>Fundamentos cloud<br/>y microservicios"] --> U2["Unidad 2<br/>Modelos de servicio<br/>y despliegue"] --> U3["Unidad 3<br/>Desarrollo, integración<br/>y despliegue"]
    U1 -.-> A1["Act. 1 · Cuestionario 1<br/>Act. 2 · Tarea 1<br/>ABP Paso 1"]
    U2 -.-> A2["Act. 3 · Cuestionario 2<br/>Act. 4 · Tarea 2<br/>ABP Paso 2"]
    U3 -.-> A3["Act. 5 · Cuestionario 3<br/>Act. 6 · Tarea 3<br/>ABP Pasos 3 y 4"]
```

El hilo conductor es **un mismo caso empresarial**: se identifica en la Actividad 2,
se analiza y se decide su arquitectura en la Actividad 4, y se implementa y despliega
en la Actividad 6.

## Estado del material

| Semana | Modalidad | Contenido | Estado |
|---|---|---|---|
| 1 | Teoría | Fundamentos de la nube y principios de microservicios | ✅ Completo |
| 2 | Laboratorio | Laboratorio 01 · Contenerización con Docker | ✅ Completo |
| 3 | Teoría | Fundamentos de orquestación con Kubernetes | ✅ Completo |
| 4 | Laboratorio | Laboratorio 02 · Despliegue y orquestación | ✅ Completo |
| 5 | Teoría | Modelos de servicio, despliegue, arquitecturas de referencia y criterios de selección | 🔜 Pendiente |
| 6 | Laboratorio | Laboratorio 03 · Comunicación entre microservicios | ✅ Completo |
| 7 | Laboratorio | Laboratorio 04 · Despliegue cloud, observabilidad y uso responsable | ✅ Completo |
| 8 | Cierre | Socialización de notas, retroalimentación y autoevaluación | 🔜 Pendiente |

> **Sobre el reparto.** Todo el contenido del módulo —las tres unidades, los cuatro
> laboratorios y las seis actividades calificables— se desarrolla en las **semanas 1 a 7**.
> La **semana 8** se reserva para la socialización de notas, la retroalimentación de la
> Actividad 6 y la autoevaluación. Ver el
> [cronograma](docs/00-programa/02-plan-8-semanas.md).
