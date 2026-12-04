# Semana 3 — Fundamentos de orquestación de contenedores con Kubernetes

**Unidad 1 · RAE 1 · Semana de teoría · 6 h HTD + 12 h HTI**

## Propósito de la semana

Cerrar el recorrido técnico de la Unidad 1. Las semanas 1 y 2 llevaron de la nube al
contenedor; esta responde la pregunta que quedó abierta en el Laboratorio 01: **¿quién
sostiene todo esto cuando hay muchos contenedores sobre muchas máquinas, de madrugada y sin
nadie mirando?**

El salto conceptual no es «hay más máquinas». Es que **se deja de dar órdenes y se pasa a
declarar un resultado**, y un bucle de control se encarga de sostenerlo.

## Objetivos de aprendizaje

Al finalizar la semana, el estudiante estará en capacidad de:

1. Explicar la diferencia entre un enfoque **imperativo y uno declarativo**, y describir el
   bucle de control en términos de estado real, estado deseado y corrección.
2. Identificar los componentes del **plano de control** y de los **nodos**, y decir qué hace
   cada uno.
3. Distinguir **Pod, ReplicaSet, Deployment y Service**, y explicar por qué casi nunca se
   crea un pod directamente.
4. Justificar la diferencia entre sondas **readiness** y **liveness**, y las consecuencias
   de confundirlas.
5. Argumentar **qué resuelve y qué no resuelve** un orquestador, y en qué contextos
   adoptarlo es desproporcionado.

## Agenda de la sesión (6 h HTD)

| Bloque | Tiempo | Contenido |
|---|---|---|
| 1 | 30 min | Repaso del Laboratorio 01 y las preguntas que dejó abiertas. |
| 2 | 60 min | El problema de escala. Declarativo frente a imperativo. El bucle de control. |
| — | 20 min | Pausa |
| 3 | 60 min | Arquitectura del clúster: plano de control y nodos. |
| 4 | 90 min | Los objetos: Pod, ReplicaSet, Deployment, Service, ConfigMap y Secret. |
| 5 | 50 min | Sondas de salud, actualizaciones progresivas y recursos. |
| 6 | 40 min | Qué resuelve y qué no. Costo de adoptarlo. Discusión. |
| 7 | 30 min | Cierre y preparación del Laboratorio 02: verificar el clúster local. |

## Material de la semana

| # | Documento | Tipo |
|---|---|---|
| 01 | [Fundamentos de orquestación con Kubernetes](01-orquestacion-kubernetes.md) | Teoría · estudio principal |
| 04 | [Recursos y lecturas](04-recursos.md) | Bibliografía |

## Trabajo independiente (12 h)

| Tarea | Dedicación |
|---|---|
| Estudiar el documento de teoría | 3 h |
| Leer Giraldo-Mejia et al. (2025), microservicios en Azure | 2 h |
| Recorrer *Conceptos* de la documentación oficial de Kubernetes | 2 h |
| Resolver el ejercicio de la sección 10 | 1 h |
| **Dejar el clúster local funcionando antes de la Semana 4** | 2 h |
| Avanzar en la elección del caso empresarial de la Actividad 2 | 2 h |

> ⚠️ **Lo más importante del trabajo independiente es el clúster.** Si llega a la Semana 4
> sin Kubernetes funcionando, el laboratorio se le va en instalar en vez de en aprender.
> Verifique con `kubectl get nodes` que aparece un nodo en estado `Ready`.

## Qué se evalúa esta semana

Nada calificable. La **Actividad 2** se entrega al cierre de la Semana 4 y recoge el trabajo
de ambas semanas.

## Conexión con lo que sigue

La Semana 4 lleva al clúster el mismo servicio del Laboratorio 01 y comprueba con datos
propios las dos afirmaciones centrales de esta sesión: que el orquestador sostiene el estado
declarado, y que **no arregla el diseño de la aplicación**.
