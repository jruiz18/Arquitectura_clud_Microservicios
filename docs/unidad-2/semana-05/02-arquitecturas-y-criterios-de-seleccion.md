# Arquitecturas de referencia, patrones y criterios de selección

**Semana 5 · Unidad 2 · RAE 2 · Eje 2**

> Continúa el [eje 1](01-modelos-de-servicio-y-despliegue.md). Allí se decidió qué se delega y
> dónde se ejecuta; aquí, **con qué forma** y **con qué criterio se elige**. Este documento es
> el material directo de la [Actividad 4](../../actividades/actividad-4-tarea-2.md): su
> sección 8 es el método de la matriz comparativa que la actividad exige.

---

## 1. Qué es una arquitectura de referencia

Una **arquitectura de referencia** es una solución documentada y reutilizable para una clase
de problema, con sus componentes, sus relaciones y las razones de cada decisión.

Conviene decir también qué **no** es:

| No es | Por qué |
|---|---|
| Un diagrama para copiar | Las decisiones que la sostienen dependen de un contexto que puede no ser el suyo |
| Una recomendación de producto | Nombrar servicios de un proveedor es una instancia de la arquitectura, no la arquitectura |
| Una garantía | Seguirla no evita fallar; reduce la probabilidad de fallar por lo ya conocido |
| Obligatoria | Desviarse es legítimo. Lo que no es legítimo es desviarse sin saber que se desvía |

Su valor real es doble: **acumula experiencia ajena** —los problemas que otros ya encontraron—
y **da un vocabulario común** para discutir alternativas sin describirlas desde cero.

### 1.1 Los marcos de buena arquitectura

Los tres grandes proveedores publican marcos de evaluación que son, en la práctica, listas de
verificación estructuradas. Sus pilares coinciden en lo esencial, lo que es en sí una señal:

| Pilar | AWS | Azure | Qué pregunta |
|---|---|---|---|
| Fiabilidad | Sí | Sí | ¿Se recupera de los fallos previstos? |
| Seguridad | Sí | Sí | ¿Protege datos, identidades y sistemas? |
| Optimización de costos | Sí | Sí | ¿Se paga solo por lo que aporta valor? |
| Excelencia operativa | Sí | Sí | ¿Se puede operar, observar y mejorar? |
| Eficiencia del desempeño | Sí | Sí | ¿Usa los recursos adecuados para la carga? |
| Sostenibilidad | Sí | — | ¿Minimiza el impacto ambiental? |

> **Para la Actividad 4, estos pilares son un andamio útil**: los cuatro criterios que el PAC
> pide —escalabilidad, disponibilidad, seguridad y costos— se mapean sobre ellos casi uno a
> uno. Usarlos como estructura del análisis da al informe una base reconocible y citable.

---

## 2. Cómo leer un catálogo de patrones

Un **patrón** tiene tres partes, y la tercera es la que se pierde cuando los patrones se
transmiten de oído:

```mermaid
flowchart LR
    P["<b>Problema</b><br/>recurrente,<br/>en un contexto"] --> S["<b>Solución</b><br/>estructura<br/>conocida"] --> C["<b>Consecuencias</b><br/>lo que cuesta<br/>y lo que complica"]

    style P fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style S fill:#FFFFFF,stroke:#3C56A8,color:#15171C
    style C fill:#E8EDF9,stroke:#1A2E6E,color:#15171C
```

**Un patrón aplicado sin su problema es complejidad gratuita.** Y aplicado sin conocer sus
consecuencias es una deuda contraída sin leer el contrato. Por eso cada patrón de las
secciones siguientes se presenta con las tres partes, y la sección 6 reúne lo que cuesta cada
uno.

---

## 3. Patrones de entrada

### 3.1 API Gateway

| | |
|---|---|
| **Problema** | Un cliente necesitaría conocer y llamar a N servicios internos, cada uno con su dirección, su autenticación y su formato de error |
| **Solución** | Un punto único de entrada que enruta, autentica, limita la tasa de peticiones y normaliza los errores. Los servicios internos dejan de estar expuestos |
| **Consecuencias** | Es un salto de red más; es un punto único de fallo si no se replica; **tiende a acumular lógica de negocio que no le corresponde** |

> Es el patrón que el [Laboratorio 03](../../unidad-3/semana-06/03-laboratorio-03-comunicacion.md)
> implementa con nginx, **con una sola réplica y a propósito**: la pregunta 13 del paso 20 le
> pide descubrir que eso convierte a la puerta en el punto único de fallo de todo el sistema, y
> proponer la corrección. Es exactamente la segunda consecuencia de la tabla.

### 3.2 Backend for Frontend (BFF)

| | |
|---|---|
| **Problema** | Una aplicación móvil y una web necesitan datos distintos de los mismos servicios. Una sola puerta que sirva a ambos acaba siendo un compromiso que no satisface a ninguno |
| **Solución** | Una puerta por tipo de cliente, cada una adaptada a sus necesidades: campos, agregaciones y formatos propios |
| **Consecuencias** | Más componentes que mantener y **duplicación de lógica de composición** entre los BFF |

**Cuándo sí:** cuando hay dos o más clientes con necesidades genuinamente distintas y equipos
distintos detrás de cada uno. **Cuándo no:** con un único cliente web, es una pieza sin
problema que resolver.

---

## 4. Patrones de descubrimiento y resiliencia

Estos cinco patrones responden a las falacias de la computación distribuida vistas en la
[Semana 1](../../unidad-1/semana-01/02-microservicios.md), y se implementan en el Laboratorio
03. Aquí interesa su lugar en la decisión arquitectónica.

### 4.1 Descubrimiento de servicios

| | |
|---|---|
| **Problema** | Las direcciones cambian: las réplicas se crean y destruyen. Fijar una dirección IP en la configuración garantiza que dejará de funcionar |
| **Solución** | Un registro que traduce un nombre estable a las direcciones vivas. En Kubernetes, el DNS del clúster lo hace de forma transparente |
| **Consecuencias** | El registro pasa a ser infraestructura crítica; la caché de resolución puede retener direcciones ya inválidas |

> La segunda consecuencia se observa directamente en el laboratorio: nginx resuelve los
> nombres al arrancar, y si un Service se recrea hay que reiniciar la puerta.

### 4.2 Tiempo de espera

| | |
|---|---|
| **Problema** | Una llamada sin límite de espera retiene un hilo indefinidamente. Suficientes llamadas así agotan el servicio que llama |
| **Solución** | Un plazo máximo explícito en cada llamada remota |
| **Consecuencias** | Si es muy corto, se cancelan peticiones que habrían tenido éxito; si es muy largo, no protege de nada. **Hay que medirlo, no estimarlo** |

### 4.3 Reintento con retroceso exponencial

| | |
|---|---|
| **Problema** | Un fallo transitorio de red hace fallar una operación que habría funcionado un instante después |
| **Solución** | Reintentar, duplicando la espera entre intentos y añadiendo una componente aleatoria para no sincronizar a todos los clientes |
| **Consecuencias** | **Un reintento puede duplicar el efecto** si la operación no es idempotente; y los reintentos de todos los clientes a la vez agravan la caída que pretendían sortear (*tormenta de reintentos*) |

### 4.4 Interruptor de circuito

| | |
|---|---|
| **Problema** | Seguir llamando a un servicio caído consume recursos del que llama y empeora la situación del que está caído |
| **Solución** | Tras N fallos consecutivos, dejar de llamar y responder de inmediato con un error o con una respuesta degradada. Reintentar al cabo de un intervalo |
| **Consecuencias** | Introduce estado y parámetros que hay que calibrar; mal ajustado, abre el circuito ante fallos que no lo merecían |

### 4.5 Mamparo (*bulkhead*)

| | |
|---|---|
| **Problema** | Un servicio lento consume todos los hilos o conexiones del que lo llama, que deja de atender también lo que no dependía de él |
| **Solución** | Reservar grupos separados de recursos por dependencia, como los compartimentos de un casco: si uno se inunda, el barco flota |
| **Consecuencias** | Peor aprovechamiento de los recursos, porque se reservan por adelantado y de forma aislada |

> Es el patrón menos conocido de los cinco y el que explica el fallo más desconcertante en
> producción: **un servicio cae por culpa de una dependencia que no era necesaria para la
> operación que estaba fallando.**

---

## 5. Patrones de datos

Son los más costosos de aplicar y de revertir, y los que más suelen aparecer en los informes
sin que su problema esté presente.

### 5.1 Base de datos por servicio

| | |
|---|---|
| **Problema** | Una base de datos compartida acopla a todos sus lectores a su esquema; cualquier cambio se vuelve una negociación con todos |
| **Solución** | Cada servicio es el único que accede a su almacén |
| **Consecuencias** | **Se pierden las uniones entre dominios y las transacciones que los abarcan.** De aquí nacen los cuatro patrones siguientes, que existen para compensar esa pérdida |

### 5.2 Composición por API

| | |
|---|---|
| **Problema** | Una consulta necesita datos de tres servicios, y ya no hay una unión que la resuelva |
| **Solución** | Un componente —a menudo la puerta— llama a los tres y combina las respuestas |
| **Consecuencias** | Latencia sumada; disponibilidad multiplicada (si los tres deben responder); ineficiencia si los conjuntos son grandes. **No sustituye a una unión en una base de datos: es mucho peor para volúmenes altos** |

### 5.3 Saga

| | |
|---|---|
| **Problema** | Una operación de negocio abarca varios servicios y debe completarse entera o no completarse |
| **Solución** | Una secuencia de transacciones locales, cada una con su transacción compensatoria |
| **Consecuencias** | **Compensar no es deshacer**: deja huella visible para el negocio. Hay estados intermedios que la interfaz y el negocio deben contemplar. La lógica de compensación es código que hay que probar, y probar una compensación es difícil |

### 5.4 Bandeja de salida transaccional (*transactional outbox*)

| | |
|---|---|
| **Problema** | Un servicio debe guardar un dato **y** publicar un evento. No hay transacción que abarque la base de datos y el sistema de mensajería: si falla entre las dos, el sistema queda inconsistente |
| **Solución** | Escribir el evento en una tabla del propio servicio, **dentro de la misma transacción** que el dato. Un proceso aparte lee esa tabla y publica |
| **Consecuencias** | Una pieza más en marcha; el evento se publica con retraso; **se publica al menos una vez**, nunca exactamente una, lo que exige consumidores idempotentes |

> **Es el patrón más subestimado de la lista.** Resuelve un problema que casi todo sistema
> basado en eventos tiene y que casi nadie ve hasta que aparecen los datos inconsistentes.

### 5.5 CQRS — separación de lectura y escritura

| | |
|---|---|
| **Problema** | El modelo que sirve para escribir con consistencia no sirve para consultar con eficiencia, y al revés |
| **Solución** | Dos modelos: uno de escritura, normalizado y transaccional; uno o varios de lectura, desnormalizados y optimizados para consultar. Se sincronizan de forma asíncrona |
| **Consecuencias** | **Consistencia eventual entre escritura y lectura**: lo que se acaba de escribir puede no aparecer todavía al consultar. Dos modelos que mantener y una sincronización que puede fallar o atrasarse |

**Cuándo sí:** cuando el patrón de lectura y el de escritura son radicalmente distintos y
medidos —muchas más lecturas que escrituras, con consultas que el modelo transaccional no
sirve bien. **Cuándo no:** por defecto. Es un patrón caro y se aplica con mucha más frecuencia
de la que se justifica.

### 5.6 Abastecimiento de eventos (*event sourcing*)

| | |
|---|---|
| **Problema** | Se necesita la historia completa de cómo se llegó al estado actual, no solo el estado: auditoría, reconstrucción, análisis a posteriori |
| **Solución** | Almacenar la secuencia de eventos como fuente de verdad. El estado actual se deriva reproduciéndolos |
| **Consecuencias** | **El más invasivo de todos.** Cambia cómo se piensa el dominio entero. Consultar el estado actual exige proyecciones. Versionar eventos antiguos es un problema permanente. Los eventos no se borran, lo que choca de frente con el derecho de supresión de datos personales |

> **Esa última consecuencia es decisiva en Colombia.** La Ley 1581 de 2012 reconoce al titular
> el derecho a solicitar la supresión de sus datos. Un almacén de eventos inmutable y un
> derecho de supresión son difíciles de conciliar, y la conciliación —cifrado por titular con
> destrucción de la clave, por ejemplo— hay que diseñarla desde el principio. **Si el caso
> empresarial maneja datos personales, elegir *event sourcing* sin mencionar esto es un hueco
> grave en el informe.**

---

## 6. Qué patrón resuelve qué, y qué cuesta

La tabla que conviene tener delante al redactar la Actividad 4. Se lee **de izquierda a
derecha**: primero el síntoma observado, después el patrón, después el precio.

| Síntoma observado en el caso | Patrón | Lo que cuesta |
|---|---|---|
| El cliente conoce demasiados servicios internos | API Gateway | Un salto de red; hay que replicarla |
| Dos clientes necesitan datos distintos | BFF | Duplicación de lógica de composición |
| Las direcciones cambian y se rompen las llamadas | Descubrimiento de servicios | Infraestructura crítica adicional |
| Las peticiones se quedan colgadas | Tiempo de espera | Hay que medirlo; mal puesto, cancela peticiones válidas |
| Fallos transitorios hacen fallar operaciones | Reintento con retroceso | Duplicación si no hay idempotencia |
| Un servicio caído arrastra a los demás | Interruptor de circuito | Parámetros que calibrar |
| Un servicio lento bloquea a su llamador por completo | Mamparo | Peor aprovechamiento de recursos |
| Un cambio de esquema obliga a desplegar varios servicios | Base de datos por servicio | Se pierden uniones y transacciones |
| Hace falta una vista que cruza tres servicios | Composición por API | Latencia sumada, disponibilidad multiplicada |
| Una operación de negocio abarca varios servicios | Saga | Compensaciones visibles, estados intermedios |
| Guardar un dato y publicar un evento se desincronizan | Bandeja de salida | Publicación al menos una vez |
| Las consultas no caben en el modelo transaccional | CQRS | Consistencia eventual entre lectura y escritura |
| Se exige auditoría completa de la historia | Event sourcing | Cambia el dominio; choca con el derecho de supresión |

### 6.1 Cuándo un patrón solo añade piezas

Señales de que un patrón está de más:

- **No se puede nombrar el síntoma** que lo justifica en el caso concreto. Si la respuesta a
  «¿por qué CQRS?» es «porque escala mejor», falta el síntoma.
- **El problema aún no existe.** Un interruptor de circuito con un solo servicio y sin
  dependencias externas no protege de nada.
- **La magnitud no lo pide.** Event sourcing para un sistema con 50 operaciones al día es
  complejidad sin contrapartida.
- **El equipo no puede operarlo.** Un patrón que nadie sabe diagnosticar cuando falla es un
  riesgo, no una mejora.

> **Para la Actividad 4 esto es evaluable directamente.** Un informe que enumera ocho patrones
> «aplicables» sin ligar cada uno a un requerimiento del caso no evidencia pensamiento
> crítico; evidencia haber copiado un catálogo. **Tres patrones bien justificados valen más que
> ocho enumerados.**

---

## 7. Los cuatro criterios, hechos medibles

El PAC pide comparar según escalabilidad, disponibilidad, seguridad y costos. El problema
práctico es que los cuatro se prestan a afirmaciones vacías. Esta sección los convierte en
algo que se puede puntuar.

### 7.1 Escalabilidad

**Pregunta mal formulada:** «¿escala?» — todo escala si se le echa dinero.

**Preguntas que se pueden responder:**

| Pregunta | Qué revela |
|---|---|
| ¿Qué componente se satura primero al multiplicar la carga por diez? | El cuello de botella real |
| ¿Escala horizontalmente, o solo verticalmente? | El techo: el escalamiento vertical tiene un límite físico |
| ¿Hay estado que impida replicar? | Si lo hay, no escala horizontalmente por mucho que se quiera |
| ¿Qué pasa con la base de datos cuando hay 20 réplicas de aplicación? | El cuello de botella casi siempre está ahí |
| ¿Cuánto tarda en estar listo un recurso nuevo? | La elasticidad real, no la declarada |

> **El caso típico:** una aplicación que «escala horizontalmente» apoyada en una única base de
> datos relacional. Las réplicas de aplicación crecen, y todas compiten por la misma base. El
> cuello de botella se desplazó, no desapareció.

### 7.2 Disponibilidad

Es el criterio que se puede cuantificar mejor, y el que más se enuncia sin números.

| Disponibilidad | Indisponibilidad al año | Al mes |
|---|---|---|
| 99 % | 3,65 días | 7,3 horas |
| 99,9 % | 8,8 horas | 43,8 minutos |
| 99,95 % | 4,4 horas | 21,9 minutos |
| 99,99 % | 52,6 minutos | 4,4 minutos |
| 99,999 % | 5,3 minutos | 26 segundos |

**Dos aritméticas que hay que saber distinguir:**

**Dependencias en serie —se multiplican.** Si una operación requiere que respondan A, B y C,
todos al 99,9 %:

```
0,999 × 0,999 × 0,999 = 0,997  →  99,7 %
```

Añadir dependencias sincrónicas **reduce** la disponibilidad. Es la cuenta de la Semana 1.

**Redundancia en paralelo —se compensa.** Si basta con que responda **una** de dos réplicas
independientes, ambas al 99 %:

```
1 − (0,01 × 0,01) = 0,9999  →  99,99 %
```

Dos componentes mediocres en paralelo superan a uno bueno. **La palabra clave es
independientes**: dos réplicas en el mismo nodo, o en la misma zona de disponibilidad, fallan
juntas y la cuenta no aplica.

**Y dos medidas que la disponibilidad no captura:**

| Medida | Qué significa | Pregunta de negocio |
|---|---|---|
| **RTO** — objetivo de tiempo de recuperación | Cuánto puede tardar el servicio en volver | ¿Cuántas horas sin servicio tolera la empresa? |
| **RPO** — objetivo de punto de recuperación | Cuántos datos se puede perder, medido en tiempo | ¿Cuántos minutos de transacciones se pueden perder? |

> Un RPO de cero exige replicación sincrónica, que cuesta latencia en cada escritura. **Es el
> ejemplo más limpio de que un requisito de negocio tiene precio técnico**, y por eso RTO y
> RPO se preguntan al negocio, no se deciden en ingeniería.

### 7.3 Seguridad

Lo que se puede puntuar, frente a lo que no:

| En lugar de… | Pregunte… |
|---|---|
| «¿Es seguro?» | ¿Qué superficie queda expuesta a internet? |
| «Usa cifrado» | ¿Cifrado en tránsito **y** en reposo? ¿Quién custodia las claves? |
| «Tiene autenticación» | ¿Hay autenticación **entre servicios**, o solo en la frontera? |
| «Los permisos están configurados» | ¿Mínimo privilegio, o una cuenta con todos los permisos? |
| «Hay respaldos» | ¿Se ha probado una restauración? ¿Cuándo? |
| «Cumple la norma» | ¿Qué norma, y qué controles concretos la satisfacen? |

Tres principios que estructuran el análisis:

- **Mínimo privilegio.** Cada componente tiene exactamente los permisos que necesita. En el
  Laboratorio 03 se materializa en `drop: ["ALL"]` y en el usuario sin privilegios.
- **Defensa en profundidad.** Varios controles independientes, de modo que fallar uno no abra
  el sistema. Por eso el Laboratorio 03 pone el usuario sin privilegios en el Dockerfile **y**
  `runAsNonRoot` en el manifiesto.
- **Fallar cerrado.** Ante la ausencia de una condición de seguridad, denegar. El token
  administrativo del Laboratorio 03 devuelve 503 cuando no hay Secret, en lugar de permitir el
  borrado.

Y el recordatorio del eje 1: **la responsabilidad sobre los datos y las identidades no se
delega en ningún modelo.** La mayoría de los incidentes publicados en servicios cloud no son
fallos del proveedor: son configuraciones del cliente.

### 7.4 Costos

El error de método es comparar precios de lista. Lo que se compara es el **costo total de
propiedad**, que incluye partidas que no aparecen en la calculadora del proveedor:

| Partida | Suele olvidarse |
|---|---|
| Cómputo | No |
| Almacenamiento | No |
| **Salida de datos** | **Sí** |
| **Balanceadores, IP fijas, pasarelas** | **Sí** — se facturan por hora, aunque no reciban tráfico |
| **Retención de registros y métricas** | **Sí** |
| Plano de control gestionado | A veces |
| Licencias de software | A veces |
| **Horas de ingeniería para operarlo** | **Casi siempre** |
| **Costo de migrar, si hay que salir** | **Casi siempre** |

> **La partida de horas de ingeniería es la que invierte comparaciones.** Una opción IaaS
> puede ser más barata en factura y más cara en total, porque exige dos personas dedicadas a
> operarla. Un informe que compara IaaS con PaaS solo por el precio por hora está comparando
> mal, y es un error que se detecta y se penaliza.

El [Laboratorio 03](../../unidad-3/semana-06/03-laboratorio-03-comunicacion.md) y su
[plantilla de costos](../../unidad-3/semana-06/laboratorio-03/costos.md) convierten esto en un
cálculo con datos medidos. Lo que aquí es criterio, allí es aritmética.

---

## 8. La matriz comparativa defendible

Es el elemento distintivo de la Actividad 4 y donde se concentra la evaluación del pensamiento
crítico. Una matriz mal construida es peor que ninguna: da apariencia de rigor a una decisión
que ya estaba tomada.

### 8.1 El método, en seis pasos

**Paso 1 — Derivar los criterios de los requerimientos del caso.**
No de una lista genérica. Si la empresa tiene una exigencia regulatoria fuerte, seguridad es
un criterio con peso alto porque **el caso lo impone**, no porque la seguridad sea importante
en general.

**Paso 2 — Asignar pesos, y justificar cada uno en el texto.**
Los pesos suman 100 %. Cada uno necesita una frase que lo explique:

| Criterio | Peso | Justificación exigible |
|---|---|---|
| Escalabilidad | 30 % | «La empresa concentra el 40 % de sus ventas en dos meses» |
| Disponibilidad | 25 % | «Una hora sin servicio en temporada cuesta X» |
| Seguridad | 25 % | «Trata datos financieros sujetos a la Ley 1581 y a regulación sectorial» |
| Costos | 20 % | «El presupuesto aprobado es de Y al mes» |

**Paso 3 — Definir la escala de puntuación antes de puntuar.**
Es el paso que casi todos omiten, y sin él los números no significan nada:

| Puntos | Significado |
|---|---|
| 1 | No satisface el criterio |
| 2 | Lo satisface parcialmente, con riesgo relevante |
| 3 | Lo satisface de forma aceptable |
| 4 | Lo satisface bien |
| 5 | Lo satisface plenamente, con margen |

**Paso 4 — Elegir alternativas comparables y realistas.**
Dos o tres opciones plausibles para el caso, no una buena y dos de relleno. Una alternativa
que nadie consideraría en serio no sostiene nada; la delata que puntúe 1 en todo.

**Paso 5 — Puntuar y justificar cada celda en el texto.**
Una celda con un número y sin explicación no sustenta la decisión. La justificación va en la
redacción, no en la tabla.

**Paso 6 — Calcular el total ponderado y comprobar la coherencia.**

```
total de una alternativa = Σ (peso del criterio × puntuación en ese criterio)
```

Si la alternativa elegida no es la de mayor total, **hay que decir por qué explícitamente**.
Es perfectamente legítimo —puede haber una restricción que la matriz no captura— pero
callarlo invalida el ejercicio.

### 8.2 Ejemplo trabajado

Los números son ilustrativos; lo que importa es la forma.

| Criterio | Peso | A: CaaS en pública | B: IaaS en privada | C: PaaS en pública |
|---|---|---|---|---|
| Escalabilidad | 30 % | 5 | 2 | 5 |
| Disponibilidad | 25 % | 4 | 3 | 5 |
| Seguridad | 25 % | 3 | 5 | 3 |
| Costos | 20 % | 4 | 3 | 2 |
| **Total ponderado** | **100 %** | **4,05** | **3,20** | **3,90** |

Comprobación del total de A: `0,30×5 + 0,25×4 + 0,25×3 + 0,20×4 = 1,50 + 1,00 + 0,75 + 0,80 =
4,05`. Conviene rehacer las tres cuentas a mano: un total mal sumado invalida el informe
entero, y es un error que se detecta en treinta segundos al corregir.

**Lo que esta matriz obliga a decir en el texto:**

- **Por qué A puntúa 3 en seguridad y B puntúa 5.** Es la única ventaja de B, y de su tamaño
  depende que B sea descartable o la respuesta correcta.
- **Por qué C puntúa 5 en disponibilidad y 2 en costos.** Un PaaS gestionado suele ofrecer
  mejor disponibilidad comprometida y cobrar más por unidad de cómputo. A y C se separan solo
  en esos dos criterios, y por muy poco: 4,05 frente a 3,90.
- **Qué se pierde al elegir A y no B:** control directo sobre la infraestructura, que en un
  caso con exigencia regulatoria fuerte puede ser determinante.
- **Qué se pierde al elegir A y no C:** disponibilidad comprometida por contrato y menos
  esfuerzo operativo, a cambio de mayor dependencia del proveedor.

### 8.3 Análisis de sensibilidad

Es lo que separa una matriz defendible de una decorativa, y cabe en un párrafo:

> **¿Cambia la decisión si cambian los pesos?**

En el ejemplo, A y C se diferencian solo en dos criterios: C saca un punto más en
disponibilidad y A saca dos más en costos. Es decir:

```
A supera a C   si y solo si   2 × (peso de costos) > (peso de disponibilidad)
```

Con los pesos propuestos: `2 × 20 % = 40 %` frente a `25 %`. A gana, pero **no con holgura**.

Si el caso justificara dar más peso a la disponibilidad y menos al costo —por ejemplo,
disponibilidad 35 % y costos 15 %, dejando escalabilidad en 30 % y seguridad en 20 %—, los
totales pasan a ser **A = 4,10 y C = 4,15: gana C.**

Eso es exactamente lo que un análisis de sensibilidad debe producir: **la decisión no es
robusta frente al reparto entre disponibilidad y costo**, y por tanto esos dos pesos son los
que hay que justificar mejor con los datos del caso. Si la empresa puede cuantificar lo que le
cuesta una hora sin servicio, ese número decide la elección; si no puede, la elección queda
apoyada en una preferencia y conviene decirlo.

B, en cambio, **no gana con ningún reparto razonable**: pierde en tres de los cuatro criterios,
y haría falta que seguridad pesara por encima del 42 % para que se impusiera. También eso es
un resultado del análisis, y se reporta: B solo es la respuesta si el caso tiene una exigencia
regulatoria que domine todo lo demás.

> **Dos resultados posibles, los dos válidos.** Una sensibilidad puede mostrar que la decisión
> es frágil —y entonces señala qué dato hay que conseguir— o que es robusta —y entonces
> refuerza la elección. Lo que no vale es no hacerla.

### 8.4 Errores que se detectan al corregir

| Error | Cómo se ve |
|---|---|
| Criterios genéricos | Los mismos cuatro criterios con los mismos pesos que cualquier otro equipo |
| Pesos sin justificar | Cuatro porcentajes que suman 100 y ninguna frase que los explique |
| Escala no definida | Números del 1 al 5 sin decir qué significa cada uno |
| Alternativas de relleno | Una opción que puntúa 1 en todo |
| Celdas sin justificación | La tabla es el único lugar donde aparecen los números |
| Selección incoherente | Se elige la segunda y no se explica por qué |
| Solo ventajas | Ninguna limitación de la alternativa elegida |

> **La última es la que más pesa**, porque el criterio actitudinal evaluado es el pensamiento
> crítico «considerando beneficios, limitaciones e implicaciones». **Toda alternativa
> seleccionada debe venir acompañada de lo que se renuncia al elegirla.**

---

## 9. Registrar la decisión: el ADR

Una decisión arquitectónica que no deja constancia se pierde, y en seis meses nadie recuerda
por qué el sistema es así. El formato más extendido para evitarlo es el **registro de decisión
arquitectónica** (*Architecture Decision Record*), propuesto por Michael Nygard en 2011: un
documento corto, de una página, por decisión.

| Apartado | Contenido |
|---|---|
| **Título** | La decisión, en una frase |
| **Estado** | Propuesta · Aceptada · Reemplazada por… |
| **Contexto** | Qué problema hay y qué restricciones existen. Sin opinión |
| **Decisión** | Qué se decidió hacer |
| **Consecuencias** | Qué mejora, qué empeora y qué queda pendiente. **Lo positivo y lo negativo** |

Su valor no está en documentar el acierto, sino en **conservar el razonamiento**: cuando el
contexto cambie y haya que revisar la decisión, lo que hace falta saber es qué se sabía
entonces. Un ADR con un apartado de consecuencias que solo enumera ventajas no sirve a ese
propósito.

> **La Actividad 4 es, en el fondo, un ADR extenso.** Su matriz es el contexto, su selección
> es la decisión, y la sección que el informe más suele olvidar —las limitaciones de lo
> elegido— es el apartado de consecuencias.

---

## 10. Glosario del eje 2

| Término | Definición |
|---|---|
| **Arquitectura de referencia** | Solución documentada y reutilizable para una clase de problema, con sus componentes, relaciones y razones. |
| **Marco de buena arquitectura** | Conjunto estructurado de preguntas de evaluación organizadas por pilares: fiabilidad, seguridad, costos, operación, desempeño y sostenibilidad. |
| **Patrón** | Solución conocida a un problema recurrente en un contexto, **con sus consecuencias**. |
| **API Gateway** | Punto único de entrada que enruta, autentica y normaliza errores, dejando los servicios internos sin exponer. |
| **Backend for Frontend (BFF)** | Una puerta de entrada por tipo de cliente, adaptada a sus necesidades. |
| **Descubrimiento de servicios** | Mecanismo que traduce un nombre estable a las direcciones vivas de las réplicas. |
| **Mamparo** (*bulkhead*) | Aislamiento de recursos por dependencia, para que la saturación de una no agote las demás. |
| **Interruptor de circuito** | Mecanismo que deja de llamar a una dependencia caída tras N fallos y la reintenta pasado un intervalo. |
| **Composición por API** | Resolver una consulta que cruza servicios llamándolos y combinando sus respuestas. |
| **Bandeja de salida transaccional** | Escribir el evento en una tabla propia dentro de la misma transacción que el dato, y publicarlo después desde ahí. |
| **CQRS** | Separación del modelo de escritura y el de lectura, sincronizados de forma asíncrona. |
| **Abastecimiento de eventos** (*event sourcing*) | Almacenar la secuencia de eventos como fuente de verdad y derivar el estado reproduciéndolos. |
| **Proyección** | Vista derivada del estado, construida a partir de los eventos. |
| **RTO** | Objetivo de tiempo de recuperación: cuánto puede tardar el servicio en volver. |
| **RPO** | Objetivo de punto de recuperación: cuántos datos, medidos en tiempo, se puede perder. |
| **Disponibilidad en serie** | Disponibilidad de una cadena de dependencias; se multiplica y por tanto disminuye. |
| **Disponibilidad en paralelo** | Disponibilidad con réplicas independientes; se compensa y por tanto aumenta. |
| **Mínimo privilegio** | Cada componente tiene exactamente los permisos que necesita y ninguno más. |
| **Defensa en profundidad** | Varios controles independientes, de modo que el fallo de uno no abra el sistema. |
| **Costo total de propiedad (TCO)** | Costo completo de una opción, incluidas las horas de ingeniería y el costo de salida. |
| **Análisis de sensibilidad** | Comprobación de si la decisión cambia al variar los pesos de los criterios. |
| **ADR** | Registro de decisión arquitectónica: documento corto con contexto, decisión y consecuencias. |

---

## 11. Ejercicio del eje 2 (trabajo independiente, 2 h)

Es el ensayo directo de la Actividad 4. Conviene hacerlo con el caso del propio equipo.

**Parte A — Del síntoma al patrón.** Para cada síntoma, nombre el patrón que corresponde y
**lo que cuesta aplicarlo**:

1. La aplicación móvil recibe cincuenta campos y usa seis.
2. Cuando el servicio de inventario se degrada, el de pedidos deja de responder también a
   consultas que no necesitan inventario.
3. Al crear un pedido se guarda en la base y se publica un evento; a veces el evento no
   aparece.
4. El informe gerencial necesita cruzar datos de cuatro servicios y tarda minutos.
5. Auditoría interna exige poder reconstruir el estado de cualquier pedido en cualquier fecha
   pasada.

**Parte B — Aritmética.** Una operación requiere que respondan tres servicios, cada uno con
disponibilidad del 99,5 %.

1. ¿Cuál es la disponibilidad de la operación? Exprésela también en horas al año.
2. Si uno de los tres se replica en dos instancias independientes y basta con que responda
   una, ¿cuál es la nueva disponibilidad de la operación?
3. ¿Qué habría que verificar para que el cálculo del punto 2 sea válido?

**Parte C — Matriz.** Para el caso de su equipo:

1. Defina cuatro criterios **derivados de los requerimientos del caso**, con pesos y una frase
   de justificación por cada peso.
2. Defina la escala de puntuación.
3. Plantee dos alternativas realistas y puntúelas.
4. Calcule los totales ponderados.
5. Haga el análisis de sensibilidad: ¿qué peso tendría que cambiar, y cuánto, para que ganara
   la otra alternativa?
6. Enuncie **tres limitaciones** de la alternativa que gana.

> El punto 6 es el que más cuesta y el que más puntúa. Si no se le ocurren tres limitaciones,
> probablemente la alternativa no se analizó lo suficiente.

---

## 12. Referencias

### Obligatorias

Richardson, C. *Microservices Patterns* — catálogo en línea.
<https://microservices.io/patterns/>

> Referencia de consulta, no de lectura lineal. Para esta semana: los patrones de
> descomposición, los de datos y los de comunicación externa. Cada ficha trae su apartado de
> *resulting context*, que es la parte de las consecuencias.

Amazon Web Services. *AWS Well-Architected Framework* — los seis pilares.
<https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html>

Nygard, M. (2011). *Documenting Architecture Decisions*.
<https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions>

### Complementarias

Richardson, C. (2018). *Microservices Patterns*. Manning. — La versión extensa del catálogo,
con el código.

Nygard, M. (2018). *Release It!* (2.ª ed.). Pragmatic Bookshelf. — Origen del interruptor de
circuito y del mamparo, con casos reales de producción.

Microsoft. *Azure Architecture Center — Cloud Design Patterns*.
<https://learn.microsoft.com/azure/architecture/patterns/>

Microsoft. *Azure Well-Architected Framework*.
<https://learn.microsoft.com/azure/well-architected/>

Google Cloud. *Architecture Framework*.
<https://cloud.google.com/architecture/framework>

Giraldo-Mejia, J. C., *et al.* (2025). Arquitectura de microservicios en Azure para la
recuperación automatizada de incidentes. *Salud, Ciencia y Tecnología, 5*, 1–8. — Caso
aplicado, útil como modelo de redacción para la Actividad 4.

---

| ← | Semana 5 | → |
|---|---|---|
| [Eje 1 · Modelos](01-modelos-de-servicio-y-despliegue.md) | **Eje 2 · Arquitecturas y criterios** | [Recursos](04-recursos.md) |
