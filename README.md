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
| Duración | 8 semanas |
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
├── unidad-1/           Fundamentos cloud, microservicios, contenedores y orquestación
│   ├── semana-01/      Fundamentos y características de la computación en la nube
│   ├── semana-02/      Principios de arquitectura de microservicios
│   └── semana-03/      Contenedores con Docker y orquestación con Kubernetes
├── unidad-2/           Modelos de servicio, despliegue y diseño de arquitecturas cloud
│   ├── semana-04/      Modelos de servicio IaaS, PaaS y SaaS
│   └── semana-05/      Modelos de despliegue, arquitecturas de referencia y patrones
├── unidad-3/           Desarrollo, integración y despliegue de microservicios
│   ├── semana-06/      Diseño de microservicios con APIs REST y comunicación entre servicios
│   ├── semana-07/      Implementación y despliegue con Docker y Kubernetes
│   └── semana-08/      Monitoreo, optimización y gestión responsable de recursos
├── actividades/        Fichas de las 6 actividades calificables
└── recursos/           Plantillas, glosario y material transversal
```

## Puntos de entrada

| Si busca… | Vaya a |
|---|---|
| Qué se estudia y con qué propósito | [Plan analítico del módulo](docs/00-programa/01-plan-analitico.md) |
| Qué se hace cada semana | [Cronograma de 8 semanas](docs/00-programa/02-plan-8-semanas.md) |
| Qué se entrega y cuándo | [Mapa de actividades y entregables](docs/00-programa/03-mapa-actividades.md) |
| Cómo se califica | [Sistema de evaluación y rúbricas](docs/00-programa/04-evaluacion-y-rubricas.md) |
| Qué leer | [Bibliografía del módulo](docs/00-programa/05-bibliografia.md) |
| Cómo trabajar en el curso | [Guía del estudiante](docs/00-programa/06-guia-del-estudiante.md) |
| Empezar las clases | [Semana 1](docs/unidad-1/semana-01/README.md) |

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

| Semana | Contenido | Estado |
|---|---|---|
| 1 | Fundamentos y características de la computación en la nube | ✅ Completo |
| 2 | Principios de arquitectura de microservicios | 🔜 Pendiente |
| 3 | Contenedores con Docker y orquestación con Kubernetes | 🔜 Pendiente |
| 4 | Modelos de servicio cloud | 🔜 Pendiente |
| 5 | Modelos de despliegue, arquitecturas de referencia y patrones | 🔜 Pendiente |
| 6 | Diseño de microservicios con APIs REST | 🔜 Pendiente |
| 7 | Implementación y despliegue con Docker y Kubernetes | 🔜 Pendiente |
| 8 | Monitoreo, optimización y uso responsable de recursos | 🔜 Pendiente |
