# Unidad 3 — Desarrollo, integración y despliegue de microservicios en cloud

**RAE 3.** Compartir apertura a la innovación tecnológica y responsabilidad en el manejo de
recursos de infraestructura en entornos empresariales.

**RAE 4.** Desarrollar aplicaciones distribuidas en plataformas cloud aplicando buenas
prácticas de integración y despliegue.

**Duración:** semanas 6 y 7 · 12 h HTD · 24 h HTI

> **Las dos semanas son prácticas.** El módulo cierra construyendo, no explicando. Cada una
> de estas semanas abre con un bloque conceptual de unas **2 h** y dedica las **4 h**
> restantes al laboratorio. La teoría de la unidad no se dicta aparte: se dicta como apertura
> del laboratorio que la aplica inmediatamente.

## Contenidos previstos (PAC)

- Diseño y desarrollo de microservicios mediante APIs REST.
- Comunicación e integración de servicios en aplicaciones distribuidas.
- Implementación y despliegue de microservicios mediante Docker y Kubernetes.
- Buenas prácticas de monitoreo, optimización de recursos y gestión responsable de
  infraestructura cloud.

## Recorrido de la unidad

```mermaid
flowchart LR
    S6["<b>Semana 6</b> · laboratorio<br/>Comunicación entre<br/>microservicios: APIs REST,<br/>puerta de entrada<br/>y resiliencia"]
    S7["<b>Semana 7</b> · laboratorio<br/>Despliegue en la nube,<br/>observabilidad y uso<br/>responsable de recursos"]
    S6 --> S7
    S6 -.-> A45["Actividad 4 · Tarea 2<br/>Actividad 5 · Cuestionario 3"]
    S7 -.-> A6["Actividad 6 · Tarea 3<br/>ABP Pasos 3 y 4"]
```

## Semanas

| Semana | Modalidad | Tema | Material |
|---|---|---|---|
| 6 | Laboratorio | **Laboratorio 03** · Comunicación entre microservicios: APIs REST, puerta de entrada y resiliencia | [Ir →](semana-06/README.md) |
| 7 | Laboratorio | **Laboratorio 03, segunda parte** (pasos 13–20) · Recursos medidos, autoescalado, seguridad, costos y despliegue reproducible | [Ir →](semana-07/README.md) |

## Actividades evaluadas

| Actividad | Modalidad | Semana de entrega | Ficha |
|---|---|---|---|
| 5 · Cuestionario 3 | Individual | 6 | [Ver](../actividades/actividad-5-cuestionario-3.md) |
| 6 · Tarea 3 (ABP Pasos 3 y 4) | Colaborativa 2–3 | 7 | [Ver](../actividades/actividad-6-tarea-3.md) |

> La **Actividad 4** (Unidad 2) también cierra en la Semana 6, aunque evalúa el contenido de
> la Semana 5. Ver [Unidad 2](../unidad-2/README.md).

## Proyecto base

La Actividad 6 parte de un **proyecto base proporcionado por el docente**: una aplicación
distribuida que los equipos deben examinar, configurar, contenerizar, integrar y desplegar
en un entorno cloud de práctica.

El servicio construido en los Laboratorios 01 y 02 —el catálogo que no sabe guardar su
propio estado— es el punto de partida: en la Semana 6 deja de estar solo y en la Semana 7 se
despliega y se mide.

## Bibliografía

[Unidad 3 de la bibliografía](../00-programa/05-bibliografia.md#unidad-3--desarrollo-integración-y-despliegue).
