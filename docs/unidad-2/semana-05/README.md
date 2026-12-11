# Semana 5 — Modelos de servicio, despliegue y arquitecturas de referencia

**Unidad 2 · RAE 2 · Semana de teoría · 6 h HTD + 12 h HTI**

> 🔜 **Material en preparación.**

## Propósito de la semana

Las cuatro semanas anteriores respondieron *cómo* se empaqueta y se orquesta un servicio.
Esta responde *dónde* y *con qué criterio*. Es la semana de las decisiones: qué parte de la
pila se delega al proveedor, qué modelo de despliegue admite la organización y qué patrón
arquitectónico corresponde a cada requerimiento.

Concentra **toda la Unidad 2** —los cuatro contenidos del PAC— porque es contenido
conceptual y de criterio, no de herramienta.

## Contenidos previstos

**Modelos de servicio**

- IaaS, PaaS y SaaS: qué administra el proveedor y qué queda del lado del cliente.
- La frontera de responsabilidad compartida en cada modelo, y lo que nunca se delega.
- Modelos adyacentes: contenedores gestionados (CaaS), funciones y computación sin servidor.
- Qué modelo sostiene mejor una arquitectura de microservicios, y por qué la respuesta
  depende del equipo y no solo de la tecnología.

**Modelos de despliegue**

- Nube pública, privada, híbrida y multinube: motivaciones reales de cada una.
- Costos de salida, dependencia del proveedor y portabilidad efectiva.
- Restricciones de residencia de datos y su efecto sobre el diseño.

**Arquitecturas de referencia y patrones**

- Patrones de entrada: API Gateway y Backend for Frontend.
- Patrones de descubrimiento y resiliencia: Service Discovery, Circuit Breaker, reintento
  con retroceso exponencial.
- Patrones de datos: base de datos por servicio, Saga, CQRS, Event Sourcing.
- Cuándo cada patrón resuelve un problema y cuándo solo añade piezas.

**Criterios de selección**

- Escalabilidad, disponibilidad, seguridad y costos como ejes de comparación.
- Construcción de una matriz comparativa defendible: criterios, pesos y justificación.
- Por qué una decisión arquitectónica se documenta con sus alternativas descartadas.

## Qué se evalúa esta semana

**Actividad 3 · Cuestionario 2** (individual). Ver [ficha](../../actividades/actividad-3-cuestionario-2.md).

La **Actividad 4 · Tarea 2** (ABP Paso 2) se trabaja con el contenido de esta semana y se
entrega al cierre de la **Semana 6**. Ver [ficha](../../actividades/actividad-4-tarea-2.md).

## Material previsto

| # | Documento | Estado |
|---|---|---|
| 01 | Contenido teórico | Pendiente |
| 02 | Guion de clase | Pendiente |
| 04 | Recursos y lecturas | Pendiente |

## Conexión con lo que sigue

Esta semana se elige la arquitectura sobre el papel. La **Semana 6** implementa la pieza
central de esa elección —la comunicación entre servicios— y la **Semana 7** la despliega y
la mide.

## Referencias

[Bibliografía de la Unidad 2](../../00-programa/05-bibliografia.md)
