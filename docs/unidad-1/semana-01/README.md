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
| 1 | 25 min | Presentación del módulo, del PAC y de la metodología ABP. Recorrido del repositorio. |
| 2 | 20 min | **Evaluación diagnóstica** — reconocimiento de saberes previos. |
| 3 | 75 min | **Eje 1** · Fundamentos de la computación en la nube: definición NIST y cinco características esenciales. |
| — | 15 min | Pausa |
| 4 | 45 min | **Eje 1** · Virtualización y contenedores. |
| 5 | 40 min | **Eje 1** · Economía, responsabilidad compartida, límites de la nube y exigencias sobre el diseño. |
| 6 | 80 min | **Eje 2** · Principios de arquitectura de microservicios: el monolito y lo que se rompe, los principios, dónde va la frontera, el monolito distribuido y el costo de distribuir. |
| 7 | 45 min | **Laboratorio 01** — verificación empírica del estado bajo réplica. |
| 8 | 15 min | Cierre: síntesis de la cadena argumental y encuadre de la Semana 2. |

**Total: 360 min = 6 h**, pausa incluida. El bloque 6 es el más extenso y el que más se
resiente si los anteriores se alargan; si hay que recortar, recórtese el bloque 7 —el
laboratorio tiene 3 h asignadas en el trabajo independiente— y nunca el bloque 6.

[Guion detallado de la sesión →](06-guion-de-clase.md)

## Material de la semana

| # | Documento | Tipo |
|---|---|---|
| 01 | [Fundamentos de la computación en la nube](01-fundamentos-cloud.md) | Teoría · eje 1 · estudio principal |
| 02 | [Principios de arquitectura de microservicios y aplicaciones distribuidas](02-microservicios.md) | Teoría · eje 2 · estudio principal |
| 03 | [Laboratorio 01 — Preparación del entorno y primer contenedor](03-laboratorio-01-entorno.md) | Práctica guiada |
| 04 | [Recursos y lecturas](04-recursos.md) | Bibliografía |
| 05 | [Evaluación diagnóstica](05-evaluacion-diagnostica.md) | Evaluación (no calificable) |
| 06 | [Guion de clase](06-guion-de-clase.md) | Docente |

> Los documentos **01 y 02** son los dos ejes de la semana y se corresponden con los dos
> contenidos de la Unidad 1 que el PAC asigna aquí. Ambos son material de estudio del
> estudiante; el **06** es la guía de conducción de la sesión, para el docente.

## Trabajo independiente (12 h)

| Tarea | Dedicación |
|---|---|
| **Eje 1** · Mell y Grance (2011), *The NIST definition of cloud computing* — 7 páginas, lectura central | 2 h |
| **Eje 2** · Lewis y Fowler (2014), *Microservices*, y Newman (2021), capítulos 1 y 2 — lectura central | 2 h |
| **Eje 2** · Fowler, *MonolithFirst* y *Microservice Prerequisites* — dos entradas cortas sobre cuándo **no** distribuir | 1 h |
| Completar el Laboratorio 01 y dejar el entorno verificado | 3 h |
| Ejercicio de clasificación de infraestructuras ([§9 del eje 1](01-fundamentos-cloud.md)) | 1 h |
| Ejercicio de decisión arquitectónica ([§12 del eje 2](02-microservicios.md)) | 1 h |
| Iniciar la preparación del Cuestionario 1 (se entrega en la Semana 2) | 2 h |

Las lecturas de revisión básica de la unidad —Dziak (2022), Beltrán-López (2025) y
Mamani-Rodríguez *et al.* (2020)— quedan como apoyo opcional en
[recursos](04-recursos.md), para quien quiera un primer contacto más panorámico antes de las
dos lecturas centrales.

## Qué se evalúa esta semana

Nada calificable. La **evaluación diagnóstica** identifica saberes previos y no afecta la
nota. La primera actividad calificable (Cuestionario 1) cierra la Semana 2.

## Conexión con lo que sigue

Esta semana deja establecido **qué** hay que construir: servicios desplegables de forma
independiente, sin estado local, con sus datos propios y un contrato explícito. Lo que no
resuelve es **cómo**.

La [Semana 2](../semana-02/README.md) responde a la primera mitad de ese «cómo»: si una
instancia debe ser intercambiable y reproducible, el artefacto que se despliega tiene que ser
inmutable y traer sus dependencias dentro. De ahí los contenedores, y de ahí el Laboratorio 01,
que esta semana se empieza.

El eslabón que une las dos semanas es el experimento del paso 6 del laboratorio: tres réplicas
de una aplicación con un contador en memoria devuelven tres números distintos. Esa observación
—trivial de obtener, difícil de olvidar— es la demostración empírica de por qué la ausencia de
estado local no es una recomendación de estilo, sino un requisito.
