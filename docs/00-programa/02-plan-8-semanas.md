# Cronograma — 7 semanas de contenido + 1 de cierre

El módulo dispone de **48 horas de trabajo directo (HTD)** y **96 horas de trabajo
independiente (HTI)**: **6 h HTD + 12 h HTI por semana**.

> **Cómo se reparten las 8 semanas.** Todo el contenido del módulo —las tres unidades, los
> cuatro laboratorios y las seis actividades calificables— se desarrolla en las **semanas 1
> a 7**. La **semana 8** se reserva para la socialización de notas, la retroalimentación de
> la Actividad 6 y la autoevaluación. En horas: **42 h HTD de contenido + 6 h HTD de
> cierre**.

> **Nota.** El PAC define las unidades y los contenidos, no el calendario semanal. Ajuste
> las fechas de la columna *Fecha* al calendario académico vigente.

## Vista general

```mermaid
flowchart TB
    subgraph U1["Unidad 1 · RAE 1 · Semanas 1-4"]
        direction LR
        S1["S1 · teoría<br/>Fundamentos cloud<br/>+ microservicios"] --> S2["S2 · laboratorio<br/>Contenerización<br/>con Docker"] --> S3["S3 · teoría<br/>Orquestación<br/>con Kubernetes"] --> S4["S4 · laboratorio<br/>Despliegue en<br/>Kubernetes"]
    end
    subgraph U2["Unidad 2 · RAE 2 · Semana 5"]
        S5["S5 · teoría<br/>Modelos de servicio y despliegue ·<br/>arquitecturas de referencia<br/>y criterios de selección"]
    end
    subgraph U3["Unidad 3 · RAE 3 y 4 · Semanas 6-7"]
        direction LR
        S6["S6 · laboratorio<br/>Comunicación entre<br/>microservicios"] --> S7["S7 · laboratorio<br/>Despliegue cloud<br/>y observabilidad"]
    end
    subgraph CI["Cierre · Semana 8"]
        S8["S8 · socialización de notas,<br/>retroalimentación<br/>y autoevaluación"]
    end
    U1 --> U2 --> U3 --> CI
```

## Detalle semanal

| Sem. | Fecha | Unidad | Modalidad | Tema | Actividad que cierra |
|---|---|---|---|---|---|
| **1** | _____ | 1 | Teoría | Fundamentos de la computación en la nube y principios de arquitectura de microservicios | Evaluación diagnóstica (no calificable) |
| **2** | _____ | 1 | **Laboratorio** | **Laboratorio 01** · Contenerización con Docker y estado bajo réplica | **Actividad 1** · Cuestionario 1 (individual) |
| **3** | _____ | 1 | Teoría | Fundamentos de orquestación de contenedores con Kubernetes | — |
| **4** | _____ | 1 | **Laboratorio** | **Laboratorio 02** · Despliegue y orquestación en Kubernetes | **Actividad 2** · Tarea 1 — ABP Paso 1 (colaborativa) |
| **5** | _____ | 2 | Teoría | Modelos de servicio IaaS, PaaS y SaaS · modelos de despliegue · arquitecturas de referencia y criterios de selección | **Actividad 3** · Cuestionario 2 (individual) |
| **6** | _____ | 3 | **Laboratorio** | **Laboratorio 03** · Comunicación entre microservicios: APIs REST, puerta de entrada y resiliencia | **Actividad 4** · Tarea 2 — ABP Paso 2 (colaborativa)<br/>**Actividad 5** · Cuestionario 3 (individual) |
| **7** | _____ | 3 | **Laboratorio** | **Laboratorio 03, segunda parte** (pasos 13–20) · Recursos medidos, autoescalado, seguridad, costos y despliegue reproducible | **Actividad 6** · Tarea 3 — ABP Pasos 3 y 4 (colaborativa) |
| **8** | _____ | — | Cierre | Socialización de notas · retroalimentación de la Actividad 6 · cierre del módulo | **Autoevaluación** (individual) |

### Tres notas sobre este reparto

> **El ritmo cambia a partir de la Semana 6.** Las semanas 1 a 5 alternan teoría y
> laboratorio: la teoría abre el tema y el laboratorio de la semana siguiente lo lleva a la
> máquina. Las semanas 6 y 7 son ambas prácticas, porque el módulo cierra construyendo.
> Cada una abre con un bloque conceptual de unas **2 h** y dedica las **4 h** restantes al
> laboratorio.

> **Por qué la Semana 6 concentra dos entregas.** La Actividad 5 es un cuestionario
> autocalificable y la Actividad 4 es el informe de la Tarea 2, que el equipo redacta con el
> contenido de la Semana 5. No compiten por el mismo tipo de trabajo ni por las mismas
> horas.

> **La Semana 7 es la última con entrega.** La Actividad 6 cierra al final de esa semana
> precisamente para que exista una semana completa de calificación y retroalimentación antes
> de la socialización de notas.

## Continuidad del artefacto técnico

Los cuatro laboratorios trabajan sobre **el mismo servicio**. No se empieza de cero
ninguna semana:

```mermaid
flowchart LR
    L1["<b>Lab 01</b> · S2<br/>Se contenedoriza<br/>y se replica"]
    L2["<b>Lab 02</b> · S4<br/>Se orquesta<br/>en un clúster"]
    L3["<b>Lab 03</b> · S6<br/>Se le dan servicios<br/>con los que hablar"]
    L4["<b>Lab 04</b> · S7<br/>Se despliega,<br/>se observa y se mide"]
    L1 --> L2 --> L3 --> L4
```

El problema del estado en memoria que aparece en el Laboratorio 01 —y que reaparece bajo
réplica en el Laboratorio 02— es el hilo que justifica las decisiones de los dos últimos.

## Distribución del trabajo independiente (HTI)

Las 12 horas semanales de trabajo independiente se orientan, de forma indicativa, así:

| Dedicación | Semanas 1-7 | Semana 8 |
|---|---|---|
| Lectura de los recursos bibliográficos de la unidad | 4 h | — |
| Laboratorio / ejercicio práctico de la semana | 5 h | — |
| Elaboración de la actividad calificable en curso | 3 h | — |
| Revisión de la retroalimentación y autoevaluación | — | 12 h |

## Continuidad del caso empresarial (ABP)

```mermaid
flowchart LR
    S4["Semana 4<br/><b>Actividad 2</b><br/>Se elige el caso<br/>y se identifica el problema"]
    S6["Semana 6<br/><b>Actividad 4</b><br/>Se investiga, se comparan<br/>alternativas y se decide<br/>la arquitectura"]
    S7["Semana 7<br/><b>Actividad 6</b><br/>Se implementa, despliega<br/>y se evalúa el uso<br/>responsable de recursos"]
    S4 --> S6 --> S7
```

Los equipos de 2 a 3 estudiantes se conforman en la **Semana 3** y se mantienen hasta el
final del módulo.

## Hitos de conformación y entrega

| Momento | Hito |
|---|---|
| Semana 1 | Evaluación diagnóstica · preparación del entorno de trabajo (Docker, Git, editor) |
| Semana 2 | Entrega **Actividad 1** |
| Semana 3 | Conformación de equipos · elección del caso empresarial · instalación de `kubectl` y de un clúster local |
| Semana 4 | Entrega **Actividad 2** (ABP Paso 1) |
| Semana 5 | Entrega **Actividad 3** |
| Semana 6 | Entrega **Actividad 4** (matriz comparativa y arquitectura seleccionada) · entrega **Actividad 5** |
| Semana 7 | Entrega **Actividad 6** (aplicación funcional + informe técnico + código fuente) |
| Semana 8 | Socialización de notas · retroalimentación de la Actividad 6 · entrega de la **autoevaluación** |

## Qué ocurre en la Semana 8

La semana de cierre no es tiempo muerto: tiene función académica propia.

| Bloque | Dedicación | Propósito |
|---|---|---|
| Retroalimentación de la Actividad 6 | 2 h | Devolución técnica sobre la aplicación desplegada y el informe de cada equipo. Qué decisiones se sostienen y cuáles no. |
| Socialización de notas | 2 h | Revisión de las calificaciones de las seis actividades, resolución de reclamaciones y cierre de pendientes. |
| Cierre del módulo y autoevaluación | 2 h | Síntesis de los cuatro RAE, conexión con los módulos siguientes de la maestría y desarrollo de la autoevaluación (ser, saber, hacer). |
