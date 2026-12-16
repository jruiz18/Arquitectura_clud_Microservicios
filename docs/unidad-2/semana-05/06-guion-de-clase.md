# Guion de clase — Semana 5

**Documento para el docente.** Secuencia de la sesión de 6 horas con tiempos, preguntas
detonadoras y puntos de atención.

> **Carácter de la sesión.** Es la única semana enteramente conceptual del módulo: no hay
> herramienta nueva ni laboratorio. El riesgo asociado es el desenganche, y se contrarresta de
> una sola forma: **trabajando sobre los casos reales de los equipos**, no sobre ejemplos
> abstractos. Tres de los siete bloques son actividad del grupo, no exposición.

## Preparación previa

- [ ] Tener a mano los casos empresariales de la Actividad 2 de cada equipo. **Son el material
      de trabajo de la sesión**; sin ellos, los bloques 4 y 6 pierden su sentido.
- [ ] Verificar que los equipos están conformados y que cada uno tiene su caso. Si algún equipo
      no lo tiene, resolverlo en el bloque 1.
- [ ] Tener abierta una calculadora de precios de un proveedor, para el bloque 5.
- [ ] Tener abierto <https://microservices.io/patterns/> para proyectar, en el bloque 4.
- [ ] Imprimir o compartir la [plantilla de matriz comparativa](../../recursos/plantillas/plantilla-matriz-comparativa.md)
      para el taller del bloque 6.
- [ ] Confirmar que el **Cuestionario 2** está abierto en el aula y recordar su fecha de cierre.

---

## Bloque 1 · Encuadre y repaso (15 min)

| Tiempo | Contenido |
|---|---|
| 5 min | Dónde estamos: cuatro semanas respondiendo **cómo** se empaqueta y se orquesta un servicio. Esta semana responde **qué se delega**, **dónde se ejecuta** y **con qué criterio se elige**. |
| 5 min | Recordatorio de la Semana 1: el modelo de responsabilidad compartida. Hoy se convierte en el criterio para distinguir IaaS, PaaS y SaaS. |
| 5 min | Encuadre de las dos entregas: el **Cuestionario 2 cierra esta semana**; la **Actividad 4 cierra la Semana 6** y se trabaja con el contenido de hoy. |

**Decir explícitamente desde el inicio:**

> «Hoy no vamos a instalar nada. Vamos a decidir. Y al final de la sesión cada equipo debe
> salir con el borrador de la matriz de su propio caso.»

---

## Bloque 2 · Eje 1 — Modelos de servicio (70 min)

**Material:** [`01-modelos-de-servicio-y-despliegue.md`](01-modelos-de-servicio-y-despliegue.md),
secciones 1 y 2.

### 2.1 La pregunta de partida (10 min)

Pregunta detonadora, antes de cualquier definición:

> «¿Cuántas horas a la semana dedica su equipo a parchear sistemas operativos? ¿Y qué habría
> hecho con esas horas?»

Conduce al planteamiento real del bloque: la elección del modelo no es sobre tecnología, es
sobre **dónde gastar la capacidad de ingeniería**.

### 2.2 Las tres definiciones de NIST (15 min)

Proyectar las tres definiciones textuales y hacer notar la fórmula común: **cada una se
construye enunciando lo que el consumidor no controla.** Es el hallazgo del bloque y suele
pasar desapercibido en una lectura rápida.

Anunciar que la sección 3 del documento es la lectura obligatoria de la semana.

### 2.3 La tabla de la pila (20 min)

Recorrer la tabla de doce capas por columnas, no por filas. Y detenerse en dos puntos:

- **La fila del sistema operativo**, que es la que decide el modelo en la práctica. Preguntar:
  «¿quién de ustedes tiene hoy un inventario de parches al día?»
- **Las dos primeras filas, que no se mueven nunca.** Datos, su clasificación e identidades
  son del cliente en los cuatro modelos.

**Error conceptual a desmontar activamente:** «con SaaS la seguridad es del proveedor». No lo
es. La mayoría de los incidentes publicados en servicios cloud son configuraciones del
cliente, no fallos del proveedor.

### 2.4 CaaS, FaaS y la dependencia del proveedor (15 min)

| Tiempo | Contenido |
|---|---|
| 5 min | Los modelos intermedios, y que **no están en la taxonomía de NIST**. Decirlo: si lo citan como normativo en el informe, es un error. |
| 5 min | **CaaS es lo que este módulo practica.** Enlazar con los Laboratorios 02 a 04: imágenes y manifiestos. Su argumento fuerte es la portabilidad del artefacto. |
| 5 min | La tabla de costo de migrar. Insistir: el error no es aceptar dependencia, es aceptarla sin saberlo. |

### 2.5 El criterio que de verdad decide (10 min)

Cerrar el bloque con la pregunta de la sección 2.6:

> «¿Qué puede operar este equipo, de forma sostenida, con la gente que tiene?»

Y la observación que ordena todo lo anterior: **la pregunta se responde por carga de trabajo,
no para la empresa entera.** Casi ninguna organización usa un solo modelo.

---

## Pausa (15 min)

---

## Bloque 3 · Eje 1 — Modelos de despliegue (55 min)

**Material:** sección 3 del eje 1.

| Tiempo | Contenido |
|---|---|
| 10 min | Los cuatro de NIST, **y que la multinube no es uno de ellos**. La comunitaria sí lo es y suele omitirse; en el sector salud y universitario colombiano hay casos reales. |
| 10 min | Híbrida frente a multinube: se distinguen por **qué** se combina. Trabajar el diagrama. Señalar que se pueden dar a la vez. |
| 10 min | Las motivaciones reales de cada modelo. Decir la parte incómoda: la híbrida se presenta como estrategia y suele ser el resultado de una migración que no terminó. |
| 10 min | El impuesto de la multinube, con el **mínimo común denominador** como argumento central: para correr en dos proveedores solo se puede usar lo que ambos ofrecen, y se renuncia a lo que justificaba ir a la nube. |
| 15 min | **Residencia de datos y el marco colombiano.** Ley 1581 de 2012, transferencia internacional, datos sensibles, y que el responsable sigue siendo responsable aunque el tratamiento lo ejecute un tercero. |

**El punto de la residencia de datos merece el tiempo que tiene.** Formularlo así:

> «La región donde van sus datos no la decide ingeniería. La decide la ley, y después
> ingeniería trabaja con lo que queda.»

**Pregunta para el grupo:** «¿cuántos de sus casos manejan datos personales?» —levantarán casi
todos— «entonces todos ustedes tienen una restricción de entrada que todavía no han escrito».

**Advertencia pedagógica.** No dar por sentada la normativa vigente ni dictarla de memoria:
remitir a la fuente de la SIC y decir por qué —la lista de países y las circulares cambian—.
Modelar ese hábito es parte del contenido.

---

## Bloque 4 · Eje 2 — Arquitecturas de referencia y patrones (90 min)

**Material:** [`02-arquitecturas-y-criterios-de-seleccion.md`](02-arquitecturas-y-criterios-de-seleccion.md),
secciones 1 a 6.

### 4.1 Qué es una arquitectura de referencia (10 min)

Empezar por lo que **no** es, con la tabla de la sección 1. Y los pilares de los marcos de
buena arquitectura, señalando que los cuatro criterios del PAC se mapean casi uno a uno: es el
andamio del informe.

### 4.2 Cómo se lee un patrón (10 min)

Las tres partes —problema, solución, **consecuencias**— y la regla del bloque:

> «Un patrón aplicado sin su problema es complejidad gratuita. Y aplicado sin conocer sus
> consecuencias es una deuda contraída sin leer el contrato.»

Proyectar una ficha de microservices.io y mostrar dónde está el apartado *resulting context*.
**Que vean que el catálogo trae las consecuencias y que casi nadie las lee.**

### 4.3 Entrada, descubrimiento y resiliencia (25 min)

| Tiempo | Contenido |
|---|---|
| 8 min | API Gateway y BFF. El primero lo implementaron ya en el Laboratorio 03; enlazarlo. |
| 17 min | Los cinco de resiliencia. **No explicarlos uno por uno en detalle**: se implementan y se miden en la Semana 6. Aquí interesa su lugar en la decisión. |

**Dedicar tiempo real al mamparo**, que es el menos conocido y el que explica el fallo más
desconcertante en producción: un servicio cae por una dependencia que no era necesaria para la
operación que estaba fallando.

### 4.4 Patrones de datos (25 min)

| Tiempo | Contenido |
|---|---|
| 5 min | Base de datos por servicio, y que **los cuatro patrones siguientes existen para compensar lo que ese principio hace perder**. |
| 5 min | Composición por API y su aritmética: latencia sumada, disponibilidad multiplicada. |
| 5 min | Saga: compensar no es deshacer. |
| 5 min | Bandeja de salida transaccional. **El patrón más subestimado de la lista**: resuelve un problema que casi todo sistema basado en eventos tiene y nadie ve hasta que aparecen datos inconsistentes. |
| 5 min | CQRS y event sourcing, con su costo por delante. |

**En event sourcing, no omitir el choque con el derecho de supresión** de la Ley 1581. Es el
enlace con el bloque 3 y el ejemplo más claro de que una decisión técnica puede ser
jurídicamente inviable.

### 4.5 Cuándo un patrón solo añade piezas (20 min) — actividad en equipos

**Es el momento de mayor valor del bloque.** Proyectar la tabla de síntoma → patrón → costo y
plantear:

> «Cada equipo: tomen su caso de la Actividad 2 y nombren **tres síntomas reales** que tenga.
> Después busquen en la tabla qué patrón corresponde a cada uno. Diez minutos.»

Recoger dos o tres en voz alta. **Corregir en el momento el error típico**: el equipo nombra el
patrón primero y busca el síntoma después. Si no se puede nombrar el síntoma, el patrón está de
más.

Cerrar con la frase que va a determinar su calificación:

> «Tres patrones bien justificados valen más que ocho enumerados. En el informe, cada patrón
> tiene que estar atado a un requerimiento de su caso.»

---

## Bloque 5 · Eje 2 — Los cuatro criterios, hechos medibles (50 min)

**Material:** sección 7 del eje 2.

| Tiempo | Contenido |
|---|---|
| 10 min | **Escalabilidad.** Reemplazar «¿escala?» por las cinco preguntas respondibles. El caso típico: aplicación que escala horizontalmente sobre una única base de datos. El cuello de botella se desplazó, no desapareció. |
| 20 min | **Disponibilidad.** El bloque cuantitativo de la sesión. |
| 10 min | **Seguridad.** La tabla de «en lugar de… pregunte…», y los tres principios: mínimo privilegio, defensa en profundidad, fallar cerrado. Enlazar con los pasos 15 y 16 del Laboratorio 03, donde los tres están implementados. |
| 10 min | **Costos.** El costo total de propiedad y la partida que invierte comparaciones: las horas de ingeniería. |

### Cómo trabajar los 20 minutos de disponibilidad

Hacer las dos cuentas **en el tablero**, no en la diapositiva.

Primero la tabla de los nueves, para fijar la magnitud: el 99 % son 3,65 días al año, y casi
nadie lo tiene presente cuando lo escribe en una propuesta.

Después las dos aritméticas, y que se distinguen:

```
EN SERIE (dependencias)   0,999 × 0,999 × 0,999 = 99,7 %     → baja
EN PARALELO (réplicas)    1 − (0,01 × 0,01)     = 99,99 %    → sube
```

**Insistir en la palabra «independientes».** Dos réplicas en el mismo nodo, o en la misma zona
de disponibilidad, fallan juntas y la segunda cuenta no aplica. Es el error que convierte una
redundancia sobre el papel en ninguna redundancia.

Terminar con RTO y RPO, y con la observación que los ancla:

> «Un RPO de cero exige replicación sincrónica, que cuesta latencia en cada escritura. Por eso
> el RTO y el RPO se le preguntan al negocio. No se deciden en ingeniería.»

**Para los 10 minutos de costos**, abrir la calculadora de un proveedor y estimar en vivo una
configuración pequeña. Mostrar dónde aparecen —y dónde no— la salida de datos y el balanceador.

---

## Bloque 6 · Taller: la matriz comparativa (50 min)

**Material:** sección 8 del eje 2 y la
[plantilla](../../recursos/plantillas/plantilla-matriz-comparativa.md).

**Es el bloque que produce la entrega.** Cada equipo debe salir de la sesión con un borrador.

| Tiempo | Contenido |
|---|---|
| 12 min | Los seis pasos del método. Detenerse en el paso 3 —**definir la escala antes de puntuar**—, que casi todos omiten y sin el cual los números no significan nada. |
| 8 min | El ejemplo trabajado, y el análisis de sensibilidad. |
| 25 min | **Taller por equipos**, con acompañamiento del docente mesa por mesa. |
| 5 min | Puesta en común: dos equipos exponen sus criterios y sus pesos. El grupo cuestiona. |

### Qué pedir en los 25 minutos de taller

1. Cuatro criterios **derivados de los requerimientos de su caso**, con una frase de
   justificación por peso.
2. La escala de puntuación, definida.
3. Dos alternativas realistas, puntuadas.
4. Los totales ponderados, **calculados a mano**.

### Qué corregir mesa por mesa

Son los cuatro errores que aparecen siempre:

| Si ve… | Pregunte… |
|---|---|
| Los mismos cuatro criterios genéricos que otro equipo | «¿Qué hay en **su** caso que haga que este criterio pese esto?» |
| Pesos sin justificación | «Si le quito cinco puntos a este peso y se los doy a aquel, ¿cambia la decisión?» |
| Una alternativa que puntúa 1 en todo | «¿Alguien consideraría en serio esta opción? Si no, no está comparando: está decorando.» |
| Solo ventajas de la opción elegida | «Nómbreme tres cosas que pierden al elegirla.» |

### El análisis de sensibilidad, en una frase

> «Hagan la cuenta de qué peso tendría que cambiar, y cuánto, para que ganara la otra. Si no
> cambia con ningún reparto razonable, la decisión es robusta y lo dicen. Si cambia con un
> ajuste pequeño, acaban de descubrir cuál es el dato que les falta conseguir.»

---

## Bloque 7 · Cierre (15 min)

| Tiempo | Contenido |
|---|---|
| 6 min | Síntesis: las cuatro preguntas encadenadas de la sesión —qué se delega, dónde se ejecuta, con qué forma, con qué criterio—. Recorrer el diagrama del eje 1. |
| 5 min | Encuadre de la Semana 6: de las cuatro, la que se **implementa** es la tercera. Lo que hoy fue «API Gateway, descubrimiento, tiempos de espera, reintentos» la semana que viene se construye y se mide. |
| 4 min | Trabajo independiente: lecturas, los dos ejercicios, el **Cuestionario 2 que cierra esta semana** y el avance de la matriz. Recordar que la Actividad 4 cierra al final de la Semana 6. |

**Pregunta de cierre para dejar abierta:**

> «Su matriz dice que la alternativa A es la mejor. ¿Qué tendría que pasar para que dejara de
> serlo?»

Es, literalmente, el análisis de sensibilidad, y es lo que distingue un informe que decide de
uno que justifica una decisión ya tomada.

---

## Gestión del tiempo

Si la sesión se retrasa, el orden de recorte es este:

| Prioridad | Bloque | Por qué |
|---|---|---|
| **Nunca recortar** | 6 · Taller de la matriz | Produce la entrega. Sin él, los equipos llegan a la Semana 6 sin empezar |
| **Nunca recortar** | 5 · Disponibilidad (20 min) | Es el único contenido cuantitativo de la unidad y se evalúa en el Cuestionario 2 |
| Recortar al final | 4.4 · Patrones de datos | CQRS y event sourcing se pueden dejar a la lectura; se analizan, no se implementan |
| Recortar al final | 3 · Motivaciones de cada modelo | La tabla se lee bien sola |
| Primero en recortar | 2.4 · CaaS y FaaS | Importante, pero el módulo entero es una demostración práctica de CaaS |

---

## Notas de seguimiento

Espacio para registrar, después de la sesión, qué funcionó y qué ajustar:

| Aspecto | Observación |
|---|---|
| Equipos que llegaron sin caso definido | |
| Bloques que tomaron más tiempo del previsto | |
| Calidad de los borradores de matriz al cerrar el taller | |
| Confusiones recurrentes (híbrida/multinube, serie/paralelo…) | |
| Ajustes para la próxima cohorte | |

---

| ← | Semana 5 | → |
|---|---|---|
| [Recursos](04-recursos.md) | **Guion de clase** | [Guía de la semana](README.md) |
