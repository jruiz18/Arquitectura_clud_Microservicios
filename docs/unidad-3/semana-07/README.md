# Semana 7 — Laboratorio: despliegue en la nube, observabilidad y uso responsable de recursos

**Unidad 3 · RAE 3 y 4 · Semana de laboratorio · 6 h HTD + 12 h HTI**

> 🔜 **Material en preparación.**

## Propósito de la semana

Última semana de contenido. La aplicación distribuida sale del portátil, se despliega en un
entorno cloud de práctica y se instrumenta para poder responder tres preguntas que hasta
ahora no se podían contestar: **¿está funcionando?**, **¿cuánto consume?** y **¿cuánto
cuesta?**

La semana abre con un **bloque conceptual de 2 h** y dedica las **4 h** restantes al
laboratorio y al acompañamiento de la Actividad 6.

## Contenidos previstos

**Bloque conceptual (2 h)**

- Observabilidad: métricas, registros y trazas distribuidas. Qué responde cada una.
- Dimensionamiento de recursos: `requests` y `limits` como decisión económica, no técnica.
- Escalado automático horizontal y sus condiciones previas.
- Gestión de costos en la nube: qué se paga realmente y qué se paga sin usarse.
- Uso responsable de la infraestructura: apagar lo que no se usa, dimensionar sin exceso,
  medir antes de ampliar. La huella energética como criterio de ingeniería.
- Seguridad operativa: secretos fuera de la imagen, usuarios sin privilegios, superficie
  expuesta mínima.

**Laboratorio 04 (4 h)**

- Desplegar la aplicación de la Semana 6 en un entorno cloud de práctica.
- Exponer la aplicación al exterior y verificar el acceso desde fuera del clúster.
- Recolectar métricas y registros de los servicios desplegados.
- Observar una traza que atraviesa los dos servicios y localizar en ella la latencia.
- Medir el consumo real y ajustar `requests` y `limits` con ese dato, no por intuición.
- Estimar el costo mensual del despliegue y proponer dos reducciones concretas.
- Apagar y limpiar todo lo creado: parte del uso responsable es no dejar recursos vivos.

## Qué se evalúa esta semana

**Actividad 6 · Tarea 3 — ABP Pasos 3 y 4** (colaborativa).
Ver [ficha](../../actividades/actividad-6-tarea-3.md).

Es la entrega mayor del módulo: aplicación distribuida funcional, informe técnico con
evidencias y código fuente. Cierra al final de esta semana para que exista una semana
completa de calificación y retroalimentación antes de la socialización de notas.

## Material previsto

| # | Documento | Estado |
|---|---|---|
| 01 | Bloque conceptual: observabilidad y uso responsable de recursos | Pendiente |
| 03 | Laboratorio 04 | Pendiente |
| 04 | Recursos y lecturas | Pendiente |

## Conexión con lo que sigue

La [Semana 8](../../cierre/semana-08/README.md) no añade contenido: devuelve la
retroalimentación de esta entrega, socializa las notas de las seis actividades y cierra el
módulo con la autoevaluación.

## Referencias

[Bibliografía de la Unidad 3](../../00-programa/05-bibliografia.md)
