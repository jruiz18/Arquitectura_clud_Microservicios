# Semana 5 — Modelos de servicio, despliegue y arquitecturas de referencia

**Unidad 2 · RAE 2 · Semana de teoría · 6 h HTD + 12 h HTI**

## Propósito de la semana

Las cuatro semanas anteriores respondieron **cómo** se empaqueta y se orquesta un servicio.
Esta responde **qué se delega**, **dónde se ejecuta** y **con qué criterio se elige**. Es la
semana de las decisiones.

Concentra **toda la Unidad 2** —los cuatro contenidos del PAC— porque es contenido conceptual
y de criterio, no de herramienta. Es la única semana del módulo sin laboratorio, y por eso
tres de sus siete bloques son trabajo de los equipos sobre sus propios casos, no exposición.

```mermaid
flowchart LR
    A["<b>¿Qué se delega?</b><br/>IaaS · PaaS · SaaS"]
    B["<b>¿Dónde se ejecuta?</b><br/>pública · privada ·<br/>híbrida · multinube"]
    C["<b>¿Con qué forma?</b><br/>arquitecturas de referencia<br/>y patrones"]
    D["<b>¿Con qué criterio?</b><br/>matriz comparativa"]
    A --> B --> C --> D

    style A fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style B fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style C fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style D fill:#F4F6FB,stroke:#1A2E6E,color:#15171C
```

## Material de la semana

| # | Documento | Tipo |
|---|---|---|
| 01 | [Modelos de servicio y modelos de despliegue](01-modelos-de-servicio-y-despliegue.md) | Teoría · eje 1 · estudio principal |
| 02 | [Arquitecturas de referencia, patrones y criterios de selección](02-arquitecturas-y-criterios-de-seleccion.md) | Teoría · eje 2 · estudio principal |
| 04 | [Recursos y lecturas](04-recursos.md) | Bibliografía |
| 06 | [Guion de clase](06-guion-de-clase.md) | Docente |

> Los documentos **01 y 02** son los dos ejes de la semana y cubren los cuatro contenidos del
> PAC. El **06** es la guía de conducción de la sesión, para el docente.

## Objetivos de aprendizaje

Al finalizar la semana, el estudiante estará en capacidad de:

1. Distinguir IaaS, PaaS y SaaS por **lo que el consumidor no controla**, según NIST SP
   800-145, y situar CaaS, FaaS y DBaaS respecto de esa taxonomía.
2. Identificar las dos capas de responsabilidad que **no se delegan en ningún modelo**.
3. Diferenciar los cuatro modelos de despliegue de NIST y explicar por qué la multinube no es
   uno de ellos.
4. Distinguir nube híbrida de multinube y calcular el costo de esta última.
5. Evaluar la **portabilidad efectiva** de una carga en términos de costo de salida, ventana
   de parada y código a reescribir.
6. Incorporar las restricciones de **residencia de datos** del marco colombiano como
   restricción de entrada del diseño.
7. Leer un patrón con sus tres partes —problema, solución y **consecuencias**— y reconocer
   cuándo un patrón solo añade piezas.
8. Convertir escalabilidad, disponibilidad, seguridad y costos en criterios **medibles**, e
   incluir el cálculo de disponibilidad en serie y en paralelo.
9. Construir una **matriz comparativa defendible** y hacer su análisis de sensibilidad.
10. Registrar una decisión arquitectónica con sus consecuencias positivas y negativas.

## Agenda de la sesión (6 h HTD)

| Bloque | Tiempo | Contenido |
|---|---|---|
| 1 | 15 min | Encuadre y repaso de la responsabilidad compartida. |
| 2 | 70 min | **Eje 1** · Modelos de servicio: las tres definiciones de NIST, la pila capa por capa, CaaS y FaaS, dependencia del proveedor. |
| — | 15 min | Pausa |
| 3 | 55 min | **Eje 1** · Modelos de despliegue: los cuatro de NIST, híbrida frente a multinube, portabilidad efectiva y residencia de datos. |
| 4 | 90 min | **Eje 2** · Arquitecturas de referencia y patrones: entrada, resiliencia y datos. Cierra con actividad por equipos sobre sus casos. |
| 5 | 50 min | **Eje 2** · Los cuatro criterios hechos medibles, con la aritmética de la disponibilidad. |
| 6 | 50 min | **Taller: la matriz comparativa** del caso de cada equipo. |
| 7 | 15 min | Cierre y encuadre de la Semana 6. |

**Total: 360 min = 6 h**, pausa incluida. El bloque 6 produce la entrega y no se recorta; el
[guion](06-guion-de-clase.md) incluye el orden de recorte si la sesión se retrasa.

## Qué se evalúa esta semana

**Actividad 3 · Cuestionario 2** (individual), que **cierra esta semana**.
Ver [ficha](../../actividades/actividad-3-cuestionario-2.md).

**Actividad 4 · Tarea 2 — ABP Paso 2** (colaborativa). Se trabaja con el contenido de esta
semana y **cierra al final de la Semana 6**.
Ver [ficha](../../actividades/actividad-4-tarea-2.md).

> **El bloque 6 de la sesión produce el borrador de la Actividad 4.** Cada equipo debe salir de
> clase con sus criterios, sus pesos, su escala de puntuación y dos alternativas puntuadas. La
> sección 8 del [eje 2](02-arquitecturas-y-criterios-de-seleccion.md) es el método completo, y
> la sección 8.4 enumera los siete errores que se detectan al corregir.

## Requisitos antes de la clase

| | Comprobación |
|---|---|
| El equipo está conformado | Se conformaron en la Semana 3 |
| **El caso empresarial está elegido** | Es el de la Actividad 2, y es el material de trabajo de la sesión |
| NIST SP 800-145, sección 3 | 2 páginas, [recursos](04-recursos.md) |
| Catálogo de patrones, revisado | <https://microservices.io/patterns/> |

> **El caso es el requisito que importa.** Los bloques 4 y 6 son trabajo sobre el caso propio.
> Un equipo que llega sin caso definido pierde la mitad del valor de la sesión.

## Trabajo independiente (12 h)

| Tarea | Dedicación |
|---|---|
| **Eje 1** · NIST SP 800-145, sección 3, y consulta de la normativa vigente de la SIC si el caso maneja datos personales | 2 h |
| **Eje 2** · Catálogo de microservices.io, pilares del AWS Well-Architected Framework y la entrada de Nygard sobre ADR | 2 h |
| Ejercicio del eje 1: clasificación de modelos y recomendación para un caso | 1 h |
| Ejercicio del eje 2: del síntoma al patrón, aritmética de disponibilidad y matriz | 2 h |
| Presentar el **Cuestionario 2** | 1 h |
| Avanzar la **Actividad 4**: completar la matriz, estimar costos con la calculadora del proveedor y redactar las justificaciones | 4 h |

## Conexión con lo anterior y lo siguiente

```mermaid
graph LR
    U1["<b>Semanas 1 a 4</b><br/>Unidad 1<br/>Contenedores y orquestación:<br/><i>cómo</i> se empaqueta<br/>y se ejecuta"] --> S5["<b>Semana 5</b><br/>Unidad 2<br/>Modelos y criterios:<br/><i>qué</i> se delega,<br/><i>dónde</i> y con qué criterio"]
    S5 --> S6["<b>Semanas 6 y 7</b><br/>Unidad 3<br/>Se implementa, se despliega<br/>y se mide lo decidido"]

    style U1 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style S5 fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
    style S6 fill:#FFFFFF,stroke:#3C56A8,color:#15171C
```

De las cuatro preguntas de esta semana, la que se **implementa** es la tercera. Lo que aquí se
analiza como patrón —API Gateway, descubrimiento de servicios, tiempos de espera, reintentos,
idempotencia— la [Semana 6](../../unidad-3/semana-06/README.md) lo construye y lo mide; la
[Semana 7](../../unidad-3/semana-07/README.md) convierte el criterio de costos en una
estimación con datos reales.

Los patrones de datos —saga, CQRS, abastecimiento de eventos— se analizan y **no** se
implementan: cada uno es un proyecto en sí. Queda dicho en [recursos](04-recursos.md), en la
sección de lo que la semana deja fuera.

## Referencias

[Bibliografía de la Unidad 2](../../00-programa/05-bibliografia.md) ·
[Recursos de la semana](04-recursos.md)

---

| ← | Semana 5 | → |
|---|---|---|
| [Semana 4](../../unidad-1/semana-04/README.md) | **README** | [Eje 1 · Modelos](01-modelos-de-servicio-y-despliegue.md) |
