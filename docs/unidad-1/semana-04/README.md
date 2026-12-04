# Semana 4 — Laboratorio: despliegue y orquestación en Kubernetes

**Unidad 1 · RAE 1 · Semana de laboratorio · 6 h HTD + 12 h HTI**

## Propósito de la semana

Llevar a la práctica la teoría de la Semana 3. El servicio contenedorizado en el
Laboratorio 01 se despliega ahora en un clúster, y el estudiante comprueba con datos
propios que un orquestador **sostiene un estado declarado** en lugar de ejecutar órdenes.

Cierra la Unidad 1 y entrega la **Actividad 2**, que pide analizar Docker y Kubernetes y
explicar cómo se complementan. Todo lo que se hace esta semana es material directo para
ese informe.

## Objetivos

Al finalizar la semana, el estudiante estará en capacidad de:

1. Desplegar un servicio contenedorizado en un clúster mediante **Deployment** y **Service**.
2. Explicar el **bucle de control** del orquestador en términos de estado real, estado
   declarado y corrección de la diferencia, habiéndolo provocado.
3. Escalar y reducir réplicas, y relacionarlo con la elasticidad de la Semana 1.
4. Declarar **sondas de salud** y **límites de recursos**, y argumentar por qué su ausencia
   es un problema de gestión responsable de la infraestructura.
5. Contrastar lo que resuelve Kubernetes con lo que sigue siendo responsabilidad del
   **diseño de la aplicación**.

## Agenda de la sesión (6 h HTD)

| Bloque | Tiempo | Contenido |
|---|---|---|
| 1 | 30 min | Repaso de la Semana 3: estado deseado, Pod, Deployment, Service. Preguntas. |
| 2 | 40 min | **Pasos 0 a 2** · Clúster listo, imagen cargada, lectura del Deployment. |
| — | 20 min | Pausa |
| 3 | 50 min | **Paso 3** · Desplegar. Diagnóstico de los pods que no arrancan. |
| 4 | 60 min | **Paso 4** · El experimento: borrar un pod, escalar, volver. |
| 5 | 50 min | **Paso 5** · El contador a través del Service. Discusión. |
| 6 | 60 min | **Actividad 2** · Trabajo en equipo sobre el informe, con el docente disponible. |
| 7 | 30 min | Cierre: síntesis de la Unidad 1 y encuadre de la Unidad 2. |

## Material de la semana

| # | Documento | Tipo |
|---|---|---|
| 03 | [Laboratorio 02 — Despliegue y orquestación en Kubernetes](03-laboratorio-02-kubernetes.md) | Práctica guiada |
| — | [Manifiestos y scripts](laboratorio-02/) | Código |

## Requisito previo

La imagen `servicio-catalogo:1.0` del [Laboratorio 01](../semana-01/laboratorio-01/) y un
clúster local: Kubernetes de Docker Desktop, o minikube. **Conviene verificarlo la semana
anterior**, no el día de la sesión.

## Trabajo independiente (12 h)

| Tarea | Dedicación |
|---|---|
| Completar el Laboratorio 02 y responder las preguntas del paso 7 | 4 h |
| Elaborar el informe de la **Actividad 2** en equipo | 6 h |
| Lecturas de la unidad pendientes | 2 h |

## Qué se evalúa esta semana

**Actividad 2 · Tarea 1 — ABP Paso 1** (colaborativa, equipos de 2 a 3).
Ver [ficha](../../actividades/actividad-2-tarea-1.md).

> Esta semana se **conforman los equipos** y se **elige el caso empresarial** que se
> conservará hasta la Actividad 6. Es la decisión que más condiciona el resto del curso.

## Conexión con lo que sigue

La Unidad 1 queda cerrada: ya se sabe qué es la nube, cómo se estructura una aplicación
para aprovecharla, cómo se empaqueta y cómo se orquesta. La **Unidad 2** cambia de plano:
deja de preguntar *cómo se despliega* y empieza a preguntar *qué modelo de servicio y de
despliegue conviene contratar*, y con qué criterios se decide.
