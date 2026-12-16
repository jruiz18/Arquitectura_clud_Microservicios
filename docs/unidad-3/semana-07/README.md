# Semana 7 — Laboratorio 03, segunda parte: medir, asegurar y desplegar

**Unidad 3 · RAE 3 y 4 · Semana de laboratorio · 6 h HTD + 12 h HTI**

## Propósito de la semana

**Última semana de contenido.** El sistema de la Semana 6 funciona, pero es una caja negra:
nadie sabe cuánto consume, cuánto costaría ni qué protege. Esta semana deja de serlo.

No hay laboratorio nuevo. Se **continúa el mismo Laboratorio 03** desde donde quedó —el
sistema sigue corriendo, los pods no se borraron— con los **pasos 13 a 20**. Esa continuidad
es deliberada: la Actividad 6 pide una aplicación funcional analizada, no dos aplicaciones
distintas.

El recorrido tiene una dependencia que organiza todo lo demás: **primero se mide, después se
decide**. No se ajustan recursos por intuición ni se activa el escalado automático sobre
cifras inventadas.

```mermaid
graph LR
    A["Medir<br/>consumo real"] --> B["Decidir<br/>requests y limits"]
    B --> C["Automatizar<br/>autoescalado"]
    C --> D["Asegurar<br/>secretos y contenedor"]
    D --> E["Costear<br/>y desplegar fuera"]

    style A fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style B fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style D fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style E fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

## Material de la semana

| # | Documento | Qué es |
|---|---|---|
| 01 | [Observabilidad, elasticidad y uso responsable de recursos](01-observabilidad-y-recursos.md) | Bloque conceptual de 2 h. Se lee antes de clase |
| — | [Laboratorio 03, pasos 13 a 20](../semana-06/03-laboratorio-03-comunicacion.md#paso-13--medir-el-consumo-real-y-ajustar-los-recursos) | La misma guía de la Semana 6, segunda mitad |
| 04 | [Recursos y lecturas](04-recursos.md) | Lecturas, herramientas y lo que la semana deja fuera |
| — | [`../semana-06/laboratorio-03/`](../semana-06/laboratorio-03/) | El mismo código y los mismos manifiestos de la Semana 6 |

## Agenda de las 6 h

| Bloque | Duración | Contenido |
|---|---|---|
| Conceptual | 2 h | `requests` y `limits` · la asimetría CPU/memoria · HPA y oscilación · qué factura la nube · secretos y defensa en profundidad · las tres dimensiones del uso responsable |
| Laboratorio | 3 h | Pasos 13 a 18 del Laboratorio 03 |
| Cierre y acompañamiento | 1 h | Paso 20 (análisis), dudas de la Actividad 6, revisión de las entregas en curso |

## Qué se añade al sistema

Sobre el sistema de la Semana 6, **sin cambiar su lógica**:

| Paso | Añadido | Qué habilita |
|---|---|---|
| 13 | `metrics-server` + `medir.ps1` | Consumo real frente a capacidad reservada, en una tabla |
| 13 | `requests` y `limits` ajustados con el dato | Dejar de pagar por capacidad que nadie usa |
| 14 | `k8s/05-autoescalado.yaml` (HPA del catálogo) | Escalado automático, con techo de gasto |
| 15 | `k8s/00-secreto.yaml` + comprobación de base64 | Secretos fuera de la imagen · fallar cerrado |
| 16 | `securityContext` verificado | Sin root, sin capacidades, sin poder escribir |
| 17 | `costos.md` | Estimación mensual y tres recortes defendibles |
| 18 | Despliegue en un clúster que no es el propio | La prueba de que el despliegue es reproducible |
| 18 | Diagrama de arquitectura final | La figura que exige el informe |

> El Secret y el endurecimiento del contenedor ya venían aplicados desde el primer despliegue
> de la Semana 6. Los pasos 15 y 16 no los instalan: los **comprueban, los rompen a propósito
> y piden explicarlos**, que es lo que evalúa el informe.

## Qué sabrá hacer el estudiante al terminar

- Medir el consumo real de un servicio y calcular cuánta capacidad reservada se desperdicia.
- Ajustar `requests` y `limits` con datos, y explicar por qué la memoria se trata distinto a
  la CPU.
- Explicar por qué el HPA no funciona si las `requests` están mal puestas.
- Justificar que el autoescalado suba rápido y baje despacio.
- Comprobar que un Secret de Kubernetes **no está cifrado**, y nombrar la alternativa correcta.
- Reconocer un sistema que **falla cerrado**, y distinguirlo de uno que falla abierto a propósito.
- Verificar que un contenedor corre sin privilegios y argumentar qué aporta eso realmente.
- Estimar el costo mensual de un despliegue y proponer recortes con su contrapartida.
- Demostrar que su despliegue es reproducible fuera de la máquina donde se construyó.
- Dejar un entorno limpio, y verificar que lo está.

## Requisitos antes de la clase

| | Comprobación |
|---|---|
| **El sistema de la Semana 6 sigue corriendo** | `kubectl get pods` muestra siete pods `Running` |
| Las cuatro imágenes siguen construidas | `docker images` |
| Docker funcionando | `docker ps` |
| Clúster local funcionando | `kubectl get nodes` |
| Lecturas 1 a 4 | [`04-recursos.md`](04-recursos.md) |

> **Si borró el sistema al terminar la Semana 6**, vuelva a levantarlo antes de clase:
> `.\construir.ps1` y `.\desplegar.ps1` desde `laboratorio-03`. Tarda unos minutos y no hay
> que repetir los pasos 0 a 12.
>
> **`metrics-server` no viene activo en Docker Desktop**, y sin él los pasos 13 y 14 no se
> pueden hacer. La instalación —y el arreglo del problema de certificados que afecta a casi
> todos los clústeres locales— es el paso 13.1. Quien pueda resolverlo antes de clase gana
> veinte minutos.

## Qué se evalúa esta semana

**Actividad 6 · Tarea 3 — ABP Pasos 3 y 4** (colaborativa).
Ver [ficha](../../actividades/actividad-6-tarea-3.md).

Es la entrega mayor del módulo: aplicación distribuida funcional, informe técnico con
evidencias y código fuente.

El laboratorio **produce la entrega**. La tabla «Cómo este laboratorio se convierte en la
Actividad 6», al principio del
[Laboratorio 03](../semana-06/03-laboratorio-03-comunicacion.md#cómo-este-laboratorio-se-convierte-en-la-actividad-6),
asocia cada apartado del informe con los pasos que lo alimentan, y el paso 20 son las
veinticuatro preguntas que forman su cuerpo argumentativo.

> **Guarde cada salida en pantalla desde el primer paso.** Un informe que afirme «se redujo el
> consumo reservado un 40 %» sin la medición antes y después no puntúa.

Cierra al final de esta semana, para que exista una semana completa de calificación y
retroalimentación antes de la socialización de notas.

## Trabajo independiente (12 h)

| Actividad | Horas |
|---|---|
| Lecturas obligatorias (4) | 2 h |
| Completar los pasos del laboratorio que no se terminaron en clase | 2 h |
| Rellenar [`costos.md`](../semana-06/laboratorio-03/costos.md): consultar precios, estimar, proponer recortes | 2 h |
| Desplegar fuera del portátil (paso 18) y dibujar el diagrama | 1 h |
| Responder las veinticuatro preguntas del paso 20 | 2 h |
| Redactar y armar el informe de la Actividad 6 | 3 h |

## Conexión con lo anterior y lo siguiente

```mermaid
graph LR
    S6["<b>Semana 6</b><br/>El sistema funciona:<br/>cuatro servicios,<br/>tolerancia a fallos"] --> S7["<b>Semana 7</b><br/>El mismo sistema, medido:<br/>recursos, seguridad,<br/>costos, despliegue"]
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
