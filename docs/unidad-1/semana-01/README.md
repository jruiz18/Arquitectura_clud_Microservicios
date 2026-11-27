# Semana 1 — Fundamentos de la computación en la nube y principios de microservicios

**Unidad 1 · RAE 1 · 6 h HTD + 12 h HTI**

## Propósito de la semana

La semana cubre los **dos primeros contenidos de la Unidad 1** del PAC:

1. Fundamentos y características de la computación en la nube.
2. Principios de arquitectura de microservicios y aplicaciones distribuidas.

No son dos temas yuxtapuestos. La primera parte establece qué condiciones impone el entorno
cloud al software; la segunda presenta los microservicios como una **respuesta arquitectónica
a esas condiciones**. La cadena argumental que une ambos ejes es:

> elasticidad → escalamiento horizontal → instancias intercambiables → sin estado
> conversacional → externalización del estado → fronteras de propiedad de los datos →
> descomposición en servicios

Al terminar, el estudiante debe poder clasificar una infraestructura como nube o no, y
argumentar cuándo la descomposición en microservicios es —y cuándo no es— la alternativa
adecuada.

## Objetivos de aprendizaje

Al finalizar la semana, el estudiante estará en capacidad de:

1. Fundamentar la definición de computación en la nube en las **cinco características
   esenciales** del modelo NIST y aplicarla como criterio de clasificación.
2. Diferenciar **virtualización por hipervisor** y **contenerización**, explicando qué
   comparte cada modelo con el sistema anfitrión y qué implicaciones tiene en densidad,
   arranque y aislamiento.
3. Explicar el modelo de **responsabilidad compartida** y por qué cambia según el modelo de
   servicio contratado.
4. Reconocer el efecto de la nube sobre el **modelo de costos** (CapEx → OpEx) y sobre las
   decisiones de arquitectura.
5. Identificar las implicaciones de la nube para el **diseño de aplicaciones**: elasticidad,
   fallo como condición normal, servicios gestionados.
6. Enunciar los **principios de la arquitectura de microservicios** y los criterios de
   descomposición por contexto acotado.
7. Reconocer las **clases de fallo propias de los sistemas distribuidos** y las falacias de
   la computación distribuida.
8. Evaluar el **costo de distribuir** y juzgar en qué contextos un monolito modular es la
   decisión correcta.

## Agenda de la sesión (6 h HTD)

| Bloque | Tiempo | Contenido |
|---|---|---|
| 1 | 30 min | Presentación del módulo, del PAC y de la metodología ABP. Recorrido del repositorio. |
| 2 | 30 min | **Evaluación diagnóstica** — reconocimiento de saberes previos. |
| 3 | 80 min | **Eje 1** · Fundamentos de la computación en la nube: definición NIST y cinco características esenciales. |
| — | 20 min | Pausa |
| 4 | 60 min | **Eje 1** · Virtualización y contenedores, responsabilidad compartida, límites de la nube y exigencias sobre el diseño. |
| 5 | 90 min | **Eje 2** · Principios de arquitectura de microservicios y aplicaciones distribuidas. |
| 6 | 50 min | **Laboratorio 01** — verificación empírica del estado bajo réplica. |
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
