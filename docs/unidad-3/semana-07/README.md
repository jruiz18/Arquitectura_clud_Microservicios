# Semana 7 — Laboratorio: despliegue, observabilidad y uso responsable de recursos

**Unidad 3 · RAE 3 y 4 · Semana de laboratorio · 6 h HTD + 12 h HTI**

## Propósito de la semana

**Última semana de contenido.** El sistema de la Semana 6 funciona, pero es una caja negra:
nadie sabe cuánto tarda, cuánto consume ni cuánto costaría. Esta semana deja de serlo.

El recorrido tiene una dependencia que organiza todo lo demás: **primero se mide, después se
decide**. No se ajustan recursos por intuición ni se activa el escalado automático sobre
cifras inventadas. Se instrumenta el sistema, se obtienen datos y con esos datos se toman tres
decisiones: cuánta capacidad reservar, cuándo escalar y qué recortar.

```mermaid
graph LR
    A["Instrumentar<br/>registros y métricas"] --> B["Medir<br/>latencia y consumo"]
    B --> C["Decidir<br/>requests, HPA, recortes"]
    C --> D["Desplegar fuera<br/>del portátil"]
    D --> E["Apagar<br/>y verificar"]

    style A fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style B fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style D fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style E fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

## Material de la semana

| # | Documento | Qué es |
|---|---|---|
| 01 | [Observabilidad, elasticidad y uso responsable de recursos](01-observabilidad-y-recursos.md) | Bloque conceptual de 2 h. Se lee antes de clase |
| 03 | [Laboratorio 04 — Despliegue, observabilidad y uso responsable](03-laboratorio-04-despliegue-cloud.md) | La guía paso a paso. 14 pasos |
| 04 | [Recursos y lecturas](04-recursos.md) | Lecturas, herramientas y lo que la semana deja fuera |
| — | [`laboratorio-04/`](laboratorio-04/) | Código, siete manifiestos y tres herramientas |

## Agenda de las 6 h

| Bloque | Duración | Contenido |
|---|---|---|
| Conceptual | 2 h | Monitoreo frente a observabilidad · los tres pilares · registro estructurado · cardinalidad · `requests` y `limits` · HPA y oscilación · qué factura la nube · las tres dimensiones del uso responsable |
| Laboratorio | 3 h | Pasos 0 a 12 del Laboratorio 04 |
| Cierre y acompañamiento | 1 h | Paso 13 (análisis), dudas de la Actividad 6, revisión de las entregas en curso |

## Lo que se construye

Sobre el sistema de la Semana 6, **sin cambiar su lógica**:

| Añadido | Qué habilita |
|---|---|
| `comun/observabilidad.py` | Métricas y registro estructurado, compartidos por los tres servicios |
| Registro en JSON con duración | Preguntas como «¿cuántas peticiones tardaron más de 1 s?» |
| `/metrics` en los tres servicios | Latencia por ruta, peticiones por código, fallos de dependencia |
| Registro JSON en la puerta, con `ms_total` y `ms_servicio` | Distinguir si el problema está en el servicio o en la red |
| Secret con token administrativo | Secretos fuera de la imagen · fallar cerrado |
| `securityContext` restrictivo | Sin root, sin capacidades, sin poder escribir |
| HPA del catálogo | Escalado automático, con techo de gasto |
| `medir.sh` | Consumo real frente a capacidad reservada, en una tabla |
| `costos.md` | Estimación mensual y tres recortes defendibles |

## Qué sabrá hacer el estudiante al terminar

- Leer y consultar un registro estructurado, no solo mirarlo.
- Distinguir `counter` de `gauge`, y explicar por qué una media esconde los casos lentos.
- Diagnosticar un problema de latencia **sin saber de antemano dónde está**.
- Medir el consumo real de un servicio y calcular cuánta capacidad reservada se desperdicia.
- Ajustar `requests` y `limits` con datos, y explicar por qué la memoria se trata distinto a
  la CPU.
- Explicar por qué el HPA no funciona si las `requests` están mal puestas.
- Comprobar que un Secret de Kubernetes **no está cifrado**, y nombrar la alternativa correcta.
- Estimar el costo mensual de un despliegue y proponer recortes con números.
- Dejar un entorno limpio, y verificar que lo está.

## Requisitos antes de la clase

| | Comprobación |
|---|---|
| El sistema de la Semana 6 funcionó | Laboratorio 03 completado |
| Docker funcionando | `docker ps` |
| Clúster local funcionando | `kubectl get nodes` |
| **`metrics-server` instalado** | `kubectl top nodes` |
| Lecturas 1 a 4 | [`04-recursos.md`](04-recursos.md) |

> **`metrics-server` es el requisito que conviene resolver antes de clase.** Sin él, los pasos
> 6 y 7 —medir el consumo y ver el autoescalado— no se pueden hacer. La instalación está en el
> paso 0.3 del laboratorio, incluido el arreglo del problema de certificados que afecta a casi
> todos los clústeres locales.

## Qué se evalúa esta semana

**Actividad 6 · Tarea 3 — ABP Pasos 3 y 4** (colaborativa).
Ver [ficha](../../actividades/actividad-6-tarea-3.md).

Es la entrega mayor del módulo: aplicación distribuida funcional, informe técnico con
evidencias y código fuente.

El laboratorio **produce la entrega**. La tabla del encabezado del
[Laboratorio 04](03-laboratorio-04-despliegue-cloud.md) asocia cada paso con el apartado del
informe que alimenta, y el paso 13 son las quince preguntas que forman su cuerpo
argumentativo.

> **Guarde cada salida en pantalla desde el primer paso.** Un informe que afirme «se redujo el
> consumo reservado un 70 %» sin la medición antes y después no puntúa.

Cierra al final de esta semana, para que exista una semana completa de calificación y
retroalimentación antes de la socialización de notas.

## Trabajo independiente (12 h)

| Actividad | Horas |
|---|---|
| Lecturas obligatorias (4) | 2 h |
| Completar los pasos del laboratorio que no se terminaron en clase | 2 h |
| Rellenar [`costos.md`](laboratorio-04/costos.md): consultar precios, estimar, proponer recortes | 2 h |
| Desplegar por el Camino A o B (paso 11) | 1 h |
| Responder las quince preguntas del paso 13 | 2 h |
| Redactar y armar el informe de la Actividad 6 | 3 h |

## Conexión con lo anterior y lo siguiente

```mermaid
graph LR
    S6["<b>Semana 6</b><br/>El sistema funciona:<br/>cuatro servicios,<br/>tolerancia a fallos"] --> S7["<b>Semana 7</b><br/>El sistema se mide:<br/>observabilidad,<br/>recursos, costos"]
    S7 --> S8["<b>Semana 8</b><br/>Cierre:<br/>notas, retroalimentación,<br/>autoevaluación"]

    style S6 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style S7 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style S8 fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

La [Semana 8](../../cierre/semana-08/README.md) no añade contenido: devuelve la
retroalimentación de esta entrega, socializa las notas de las seis actividades y cierra el
módulo con la autoevaluación.

## Referencias

[Bibliografía de la Unidad 3](../../00-programa/05-bibliografia.md) ·
[Recursos de la semana](04-recursos.md)

---

| ← | Semana 7 | → |
|---|---|---|
| [Semana 6](../semana-06/README.md) | **README** | [Bloque conceptual](01-observabilidad-y-recursos.md) |
