# Recursos y lecturas — Semana 3

## Lectura central

**Giraldo-Mejia, J. C., et al. (2025).** Arquitectura de microservicios en Azure para la
recuperación automatizada de incidentes. *Salud, Ciencia y Tecnología, 5*, 1–8.
https://sct.ageditor.ar/index.php/sct/article/view/1865

Caso aplicado de microservicios orquestados en una nube pública. Interesa cómo describen la
recuperación automatizada: es el bucle de control de esta semana, visto en un sistema real.

**Preguntas que debe poder responder:**
1. ¿Qué parte de la recuperación es automática y qué parte sigue exigiendo intervención?
2. ¿Qué decisiones de arquitectura habilitaron esa automatización?

## Lecturas de la unidad

**Mamani-Rodríguez, Z., del Pino-Rodríguez, L., y Gonzales-Suarez, J. C. (2020).**
Arquitectura basada en microservicios y DevOps para una ingeniería de software continua.
*Industrial Data, 23*(2), 141–149.
https://www.redalyc.org/journal/816/81665362014/81665362014.pdf

Ya se usó en la Semana 1. Reléala ahora fijándose en la parte de despliegue continuo: la
orquestación es lo que hace viable ese ciclo.

**Ortega-Leonato, A. (2024).** *Diseño y despliegue de una solución CI/CD y microservicios
con AWS* [Trabajo de pregrado, pp. 7–58]. Universidad Politécnica de Madrid.

Lectura de apoyo con el detalle operativo que un artículo corto no alcanza a dar.

## Documentación técnica

| Recurso | Para qué |
|---|---|
| [Kubernetes — Conceptos](https://kubernetes.io/es/docs/concepts/) | Referencia principal, disponible en español |
| [Kubernetes — Pods](https://kubernetes.io/es/docs/concepts/workloads/pods/) | La unidad mínima, en detalle |
| [Kubernetes — Deployments](https://kubernetes.io/es/docs/concepts/workloads/controllers/deployment/) | Actualizaciones progresivas y vuelta atrás |
| [Kubernetes — Service](https://kubernetes.io/es/docs/concepts/services-networking/service/) | Tipos de Service y selectores |
| [Kubernetes — Sondas](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/) | readiness, liveness y startup |

> No intente leer la documentación completa. Recorra la sección *Conceptos* y vuelva a ella
> como referencia durante el Laboratorio 02.

## Vídeos complementarios de la unidad

- Pragma S.A. (2023, octubre 13). *Pragma Talk: Arquitectura de Microservicios en AWS y sus
  componentes esenciales* [Video]. YouTube.
- Smart Data. (2024, octubre 31). *Arquitectura de Microservicios en AWS* [Video]. YouTube.

## Checklist de la semana

- [ ] Estudiar el [documento de teoría](01-orquestacion-kubernetes.md).
- [ ] Leer Giraldo-Mejia et al. (2025).
- [ ] Recorrer *Conceptos* de la documentación oficial.
- [ ] Resolver el ejercicio de la sección 10.
- [ ] **Dejar el clúster local funcionando** y comprobarlo con `kubectl get nodes`.
- [ ] Tener elegido el caso empresarial de la Actividad 2.
