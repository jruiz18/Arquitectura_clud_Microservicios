# Unidad 1 — Fundamentos de computación en la nube y arquitecturas de microservicios

**RAE 1.** Concluir sobre los fundamentos de la computación en la nube, contenedores,
orquestación y principios de microservicios.

**Duración:** semanas 1 a 4 · 24 h HTD · 48 h HTI

## Contenidos previstos (PAC)

- Fundamentos y características de la computación en la nube.
- Principios de arquitectura de microservicios y aplicaciones distribuidas.
- Contenedores y virtualización de aplicaciones con Docker.
- Fundamentos de orquestación de contenedores con Kubernetes.

## Recorrido de la unidad

```mermaid
flowchart LR
    S1["<b>Semana 1</b> · teoría<br/>Fundamentos de la nube<br/>y principios de<br/>microservicios"]
    S2["<b>Semana 2</b> · laboratorio<br/>Contenerización<br/>con Docker"]
    S3["<b>Semana 3</b> · teoría<br/>Orquestación<br/>con Kubernetes"]
    S4["<b>Semana 4</b> · laboratorio<br/>Despliegue en<br/>un clúster"]
    S1 --> S2 --> S3 --> S4
    S2 -.-> A1["Actividad 1<br/>Cuestionario 1"]
    S4 -.-> A2["Actividad 2<br/>Tarea 1 · ABP Paso 1"]
```

La unidad alterna teoría y laboratorio. Cada semana par lleva a la práctica lo que la
anterior estableció, y el artefacto se conserva: el servicio que se contenedoriza en la
Semana 2 es el mismo que se orquesta en la Semana 4.

## Semanas

| Semana | Modalidad | Tema | Material |
|---|---|---|---|
| 1 | Teoría | Fundamentos de la nube y principios de arquitectura de microservicios | [Ir →](semana-01/README.md) |
| 2 | Laboratorio | Contenerización con Docker y estado bajo réplica | [Ir →](semana-02/README.md) |
| 3 | Teoría | Fundamentos de orquestación de contenedores con Kubernetes | [Ir →](semana-03/README.md) |
| 4 | Laboratorio | Despliegue y orquestación en Kubernetes | [Ir →](semana-04/README.md) |

## Actividades evaluadas en esta unidad

| Actividad | Modalidad | Semana | Ficha |
|---|---|---|---|
| 1 · Cuestionario 1 | Individual | 2 | [Ver](../actividades/actividad-1-cuestionario-1.md) |
| 2 · Tarea 1 (ABP Paso 1) | Colaborativa 2–3 | 4 | [Ver](../actividades/actividad-2-tarea-1.md) |

## Bibliografía de la unidad

Ver la sección [Unidad 1 de la bibliografía](../00-programa/05-bibliografia.md#unidad-1--fundamentos-cloud-y-microservicios).
