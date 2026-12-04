# Cronograma — 8 semanas

El módulo dispone de **48 horas de trabajo directo (HTD)** y **96 horas de trabajo
independiente (HTI)** en 8 semanas: **6 h HTD + 12 h HTI por semana**.

> **Nota.** La distribución de contenidos por semana es una propuesta de planeación; el PAC
> define las unidades y los contenidos, no el calendario semanal. Ajuste las fechas de la
> columna *Fecha* al calendario académico vigente.

## Vista general

```mermaid
flowchart TB
    subgraph U1["Unidad 1 · RAE 1 · Semanas 1-4"]
        direction LR
        S1["S1 · teoría<br/>Fundamentos cloud<br/>+ microservicios"] --> S2["S2 · laboratorio<br/>Contenerización<br/>con Docker"] --> S3["S3 · teoría<br/>Orquestación<br/>con Kubernetes"]
    end
    subgraph U2["Unidad 2 · RAE 2 · Semanas 5-6"]
        direction LR
        S4["S4 · laboratorio<br/>Despliegue en<br/>Kubernetes"] --> S5["S5 · teoría<br/>Modelos de servicio<br/>y despliegue"]
    end
    subgraph U3["Unidad 3 · RAE 3 y 4 · Semanas 7-8"]
        direction LR
        S6["S6 · laboratorio<br/>Arquitecturas de<br/>referencia"] --> S7["S7 · teoría<br/>APIs REST y<br/>comunicacion"] --> S8["S8 · laboratorio<br/>Despliegue cloud<br/>y monitoreo"]
    end
    U1 --> U2 --> U3
```

## Detalle semanal

| Sem. | Fecha | Unidad | Modalidad | Tema | Actividad que cierra |
|---|---|---|---|---|---|
| **1** | _____ | 1 | Teoría | Fundamentos de la computación en la nube y principios de arquitectura de microservicios | Evaluación diagnóstica (no calificable) |
| **2** | _____ | 1 | **Laboratorio** | **Laboratorio 01** · Contenerización con Docker y estado bajo réplica | **Actividad 1** · Cuestionario 1 (individual) |
| **3** | _____ | 1 | Teoría | Fundamentos de orquestación de contenedores con Kubernetes | — |
| **4** | _____ | 1 | **Laboratorio** | **Laboratorio 02** · Despliegue y orquestación en Kubernetes | **Actividad 2** · Tarea 1 — ABP Paso 1 (colaborativa) |
| **5** | _____ | 2 | Teoría | Modelos de servicio IaaS, PaaS y SaaS, y modelos de despliegue | **Actividad 3** · Cuestionario 2 (individual) |
| **6** | _____ | 2 | **Laboratorio** | **Laboratorio 03** · Arquitecturas de referencia y criterios de selección | **Actividad 4** · Tarea 2 — ABP Paso 2 (colaborativa) |
| **7** | _____ | 3 | Teoría | Diseño de microservicios con APIs REST, comunicación e integración | **Actividad 5** · Cuestionario 3 (individual) |
| **8** | _____ | 3 | **Laboratorio** | **Laboratorio 04** · Despliegue cloud, monitoreo y uso responsable de recursos | **Actividad 6** · Tarea 3 — ABP Pasos 3 y 4 + autoevaluación |

> **Ritmo del curso.** Las semanas impares desarrollan la teoría y las pares la llevan al
> laboratorio. Cada laboratorio retoma el artefacto de la semana anterior, de modo que el
> servicio que se contenedoriza en la Semana 2 es el mismo que se orquesta en la Semana 4.

## Distribución del trabajo independiente (HTI)

Las 12 horas semanales de trabajo independiente se orientan, de forma indicativa, así:

| Dedicación | Horas/semana |
|---|---|
| Lectura de los recursos bibliográficos de la unidad | 4 h |
| Laboratorio / ejercicio práctico de la semana | 5 h |
| Elaboración de la actividad calificable en curso | 3 h |

## Continuidad del caso empresarial (ABP)

```mermaid
flowchart LR
    S3["Semana 3<br/><b>Actividad 2</b><br/>Se elige el caso<br/>y se identifica el problema"]
    S5["Semana 5<br/><b>Actividad 4</b><br/>Se investiga, se comparan<br/>alternativas y se decide<br/>la arquitectura"]
    S8["Semana 8<br/><b>Actividad 6</b><br/>Se implementa, despliega<br/>y se evalúa el uso<br/>responsable de recursos"]
    S3 --> S5 --> S8
```

Los equipos de 2 a 3 estudiantes se conforman en la Semana 3 y se mantienen hasta el final
del módulo.

## Hitos de conformación y entrega

| Momento | Hito |
|---|---|
| Semana 1 | Evaluación diagnóstica · preparación del entorno de trabajo (Docker, Git, editor) |
| Semana 2 | Entrega Actividad 1 |
| Semana 3 | Conformación de equipos · elección del caso empresarial · entrega Actividad 2 |
| Semana 4 | Entrega Actividad 3 |
| Semana 5 | Entrega Actividad 4 (matriz comparativa y arquitectura seleccionada) |
| Semana 6 | Entrega Actividad 5 |
| Semana 7 | Revisión de avance del proyecto base en clase |
| Semana 8 | Entrega Actividad 6 (aplicación funcional + informe técnico) y autoevaluación |
