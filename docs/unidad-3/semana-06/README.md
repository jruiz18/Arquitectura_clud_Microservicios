# Semana 6 — Laboratorio: comunicación entre microservicios

**Unidad 3 · RAE 3 · Semana de laboratorio · 6 h HTD + 12 h HTI**

> 🔜 **Material en preparación.**

## Propósito de la semana

Hasta aquí ha habido **un** servicio replicado. Esta semana deja de estar solo: aparece un
segundo servicio y, con él, todos los problemas que no existen cuando el código vive en un
solo proceso. Una llamada entre servicios puede tardar, puede fallar a medias y puede
responder algo inesperado.

La semana abre con un **bloque conceptual de 2 h** y dedica las **4 h** restantes al
laboratorio.

## Contenidos previstos

**Bloque conceptual (2 h)**

- Diseño de APIs REST: recursos, verbos, códigos de estado, idempotencia.
- Documentación de contratos con OpenAPI y por qué el contrato precede al código.
- Versionado de APIs y evolución sin romper a los consumidores.
- Comunicación síncrona frente a asíncrona. Mensajería y eventos.
- Las ocho falacias de la computación distribuida, revisitadas con código a la vista.
- Prácticas de integración y entrega continua.

**Laboratorio 03 (4 h)**

- Añadir un segundo servicio que consuma el catálogo de los laboratorios anteriores.
- Resolver el descubrimiento por nombre dentro del clúster.
- Poner una puerta de entrada delante de los dos servicios.
- Provocar fallos a propósito: apagar el servicio consumido y observar el efecto.
- Aplicar tiempos de espera, reintentos y un interruptor de corte.
- Comprobar que un reintento sobre una operación no idempotente duplica trabajo.

## Qué se evalúa esta semana

**Actividad 5 · Cuestionario 3** (individual). Ver [ficha](../../actividades/actividad-5-cuestionario-3.md).

**Actividad 4 · Tarea 2 — ABP Paso 2** (colaborativa). Evalúa el contenido de la
[Semana 5](../../unidad-2/semana-05/README.md) y se entrega al cierre de esta semana.
Ver [ficha](../../actividades/actividad-4-tarea-2.md).

> Las dos entregas no compiten: una es un cuestionario autocalificable y la otra es el
> informe que el equipo redacta durante el trabajo independiente.

## Material previsto

| # | Documento | Estado |
|---|---|---|
| 01 | Bloque conceptual: APIs REST y comunicación | Pendiente |
| 03 | Laboratorio 03 | Pendiente |
| 04 | Recursos y lecturas | Pendiente |

## Conexión con lo que sigue

Al terminar la semana hay una aplicación distribuida que funciona en un clúster local. La
**Semana 7** la saca de la máquina del estudiante, la observa y mide lo que consume.

## Referencias

[Bibliografía de la Unidad 3](../../00-programa/05-bibliografia.md)
