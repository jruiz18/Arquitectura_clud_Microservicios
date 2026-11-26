# Evaluación diagnóstica — Reconociendo saberes previos

**Semana 1 · No calificable · 30 minutos · Individual**

> **Criterio de desempeño (PAC):** identifica conceptos básicos relacionados con el diseño
> de software, las aplicaciones distribuidas y los servicios de computación en la nube.

## Para qué sirve

Esta evaluación **no afecta la nota**. Su propósito es doble: que el docente conozca el
punto de partida del grupo y que usted identifique qué conceptos necesita reforzar antes de
la primera actividad calificable.

Responda con lo que sabe ahora. No consulte fuentes.

---

## Parte A — Conceptos previos (10 min)

Responda brevemente, con sus propias palabras.

1. ¿Qué entiende por «computación en la nube»? Escriba su definición en dos o tres líneas.

2. Nombre tres servicios en la nube que haya usado, como usuario o como desarrollador.

3. ¿Qué es una **API**? ¿Para qué se usa en el desarrollo de software?

4. ¿Qué diferencia hay entre una **aplicación monolítica** y una **aplicación distribuida**?

5. ¿Ha trabajado con **contenedores** (Docker u otro)? Si es así, describa brevemente en qué.

6. ¿Qué entiende por **escalabilidad** de un sistema?

---

## Parte B — Experiencia práctica (5 min)

Marque su nivel con honestidad. No hay respuesta correcta.

| Tecnología / práctica | No la conozco | He leído sobre ella | La he usado | La uso con frecuencia |
|---|---|---|---|---|
| Control de versiones (Git) | ☐ | ☐ | ☐ | ☐ |
| APIs REST | ☐ | ☐ | ☐ | ☐ |
| Docker | ☐ | ☐ | ☐ | ☐ |
| Kubernetes | ☐ | ☐ | ☐ | ☐ |
| Alguna nube pública (AWS, Azure, GCP) | ☐ | ☐ | ☐ | ☐ |
| Integración / entrega continua (CI/CD) | ☐ | ☐ | ☐ | ☐ |
| Arquitectura de microservicios | ☐ | ☐ | ☐ | ☐ |
| Bases de datos relacionales | ☐ | ☐ | ☐ | ☐ |
| Mensajería o colas (Kafka, RabbitMQ, SQS…) | ☐ | ☐ | ☐ | ☐ |
| Observabilidad (métricas, logs, trazas) | ☐ | ☐ | ☐ | ☐ |

**Lenguajes de programación con los que se siente cómodo:**
_____________________________________________

---

## Parte C — Situación de análisis (10 min)

> Una empresa de domicilios opera una aplicación web que funciona bien la mayor parte del
> tiempo. Sin embargo, los viernes entre 7 y 10 de la noche el sistema se vuelve muy lento
> y a veces deja de responder. La aplicación está en un único servidor propio, en las
> oficinas de la empresa. El área de TI propone comprar un servidor más potente.

Responda:

1. ¿Qué problema de fondo tiene la propuesta de comprar un servidor más potente?

2. Mencione una alternativa que se le ocurra y explique por qué podría funcionar mejor.

3. ¿Qué información adicional pediría antes de recomendar una solución?

---

## Parte D — Expectativas (5 min)

1. ¿Qué espera aprender en este módulo?

2. ¿Hay algún problema técnico de su trabajo actual que le gustaría poder abordar al
   terminar el curso?

3. ¿Cuál cree que será su mayor dificultad en este módulo?

---

## Para el docente

**Lectura de resultados.**

| Señal | Indicación |
|---|---|
| Predominio de «la nube es almacenamiento remoto» en A.1 | Reforzar la definición NIST completa; es el malentendido más común |
| Poca experiencia con Docker (Parte B) | Ampliar el tiempo del Laboratorio 01 y reforzar la Semana 3 |
| Confusión entre monolito y distribuido en A.4 | Dedicar más tiempo al arranque de la Semana 2 |
| Respuestas a C.1 centradas solo en el hardware | Buen punto de partida: el caso ilustra exactamente el dilema de escalamiento vertical frente a horizontal |
| Grupo con experiencia alta en Kubernetes | Elevar la exigencia del Laboratorio de la Semana 3 y del proyecto base |

**Sobre el caso de la Parte C.** Es deliberadamente el mismo dilema de la sección 1 de la
teoría. Recogerlo y retomarlo en el Bloque 3 de la clase conecta el diagnóstico con el
contenido y hace visible para el grupo que su respuesta inicial ya contenía el problema.

**Uso posterior.** Conserve las respuestas de la Parte D: las expectativas y los problemas
de trabajo que mencionen los estudiantes son candidatos naturales a caso empresarial para
la Actividad 2.
