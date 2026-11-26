# Semana 1 — Fundamentos y características de la computación en la nube

**Unidad 1 · RAE 1 · 6 h HTD + 12 h HTI**

## Propósito de la semana

Establecer una definición precisa y operativa de computación en la nube —no la intuitiva de
«servidores de otro»— y conectarla con las decisiones de arquitectura que el módulo abordará
en las semanas siguientes. Al terminar la semana el estudiante debe poder decir, frente a
una infraestructura concreta, **si es nube o no lo es, y por qué**.

## Objetivos de aprendizaje

Al finalizar la semana, el estudiante estará en capacidad de:

1. Definir la computación en la nube a partir de las **cinco características esenciales**
   del modelo NIST y aplicar esa definición para clasificar infraestructuras reales.
2. Diferenciar **virtualización por hipervisor** y **contenerización**, explicando qué
   comparte cada modelo con el sistema anfitrión y qué implicaciones tiene en densidad,
   arranque y aislamiento.
3. Explicar el modelo de **responsabilidad compartida** y por qué cambia según el modelo de
   servicio contratado.
4. Reconocer el efecto de la nube sobre el **modelo de costos** (CapEx → OpEx) y sobre las
   decisiones de arquitectura.
5. Identificar las implicaciones de la nube para el **diseño de aplicaciones**: elasticidad,
   fallo como condición normal, servicios gestionados.

## Agenda de la sesión (6 h HTD)

| Bloque | Tiempo | Contenido |
|---|---|---|
| 1 | 30 min | Presentación del módulo, del PAC y de la metodología ABP. Recorrido del repositorio. |
| 2 | 30 min | **Evaluación diagnóstica** — reconocimiento de saberes previos. |
| 3 | 90 min | Fundamentos de la computación en la nube: definición NIST, cinco características esenciales, evolución histórica. |
| — | 20 min | Pausa |
| 4 | 60 min | Virtualización, contenedores y el sustrato técnico de la nube. |
| 5 | 60 min | Economía de la nube, responsabilidad compartida y sus efectos sobre la arquitectura. |
| 6 | 70 min | **Laboratorio 01** — preparación del entorno y primer contenedor. |
| 7 | 20 min | Cierre: discusión guiada y encuadre de la Semana 2. |

[Guion detallado de la sesión →](02-guion-de-clase.md)

## Material de la semana

| # | Documento | Tipo |
|---|---|---|
| 01 | [Fundamentos de la computación en la nube](01-fundamentos-cloud.md) | Teoría · estudio principal |
| 02 | [Guion de clase](02-guion-de-clase.md) | Docente |
| 03 | [Laboratorio 01 — Preparación del entorno y primer contenedor](03-laboratorio-01-entorno.md) | Práctica guiada |
| 04 | [Recursos y lecturas](04-recursos.md) | Bibliografía |
| 05 | [Evaluación diagnóstica](05-evaluacion-diagnostica.md) | Evaluación (no calificable) |

## Trabajo independiente (12 h)

| Tarea | Dedicación |
|---|---|
| Leer Mell y Grance (2011), *The NIST definition of cloud computing* — 7 páginas, lectura central de la semana | 2 h |
| Leer Dziak (2022), *Cloud computing* | 1 h |
| Leer Beltrán-López (2025), *Cloud computing as an Industry 5.0 enabling technology* | 2 h |
| Completar el Laboratorio 01 y dejar el entorno verificado | 4 h |
| Ejercicio de clasificación de infraestructuras (al final del documento de teoría) | 1 h |
| Iniciar la preparación del Cuestionario 1 (se entrega en la Semana 2) | 2 h |

## Qué se evalúa esta semana

Nada calificable. La **evaluación diagnóstica** identifica saberes previos y no afecta la
nota. La primera actividad calificable (Cuestionario 1) cierra la Semana 2.

## Conexión con lo que sigue

La Semana 2 responde la pregunta que esta semana deja abierta: si la nube ofrece elasticidad
y servicios gestionados, **¿cómo debe estructurarse una aplicación para aprovecharlos?** De
ahí el paso del monolito a los microservicios.
