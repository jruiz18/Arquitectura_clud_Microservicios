# Guion de clase — Semana 1

**Documento para el docente.** Secuencia de la sesión de 6 horas con tiempos, preguntas
detonadoras y puntos de atención.

## Preparación previa

- [ ] Verificar proyector y conexión.
- [ ] Tener Docker funcionando en la máquina del docente para la demostración en vivo.
- [ ] Haber construido previamente la imagen del Laboratorio 01 (la primera descarga de
      `python:3.12-slim` puede tardar y conviene tenerla en caché).
- [ ] Tener abierto el aula virtual para mostrar dónde está la bibliografía de la unidad.
- [ ] Preparar el instrumento de la evaluación diagnóstica.

---

## Bloque 1 · Encuadre del módulo (25 min)

**Objetivo:** que el grupo sepa qué se va a hacer, cómo se evalúa y de qué depende la nota.

| Tiempo | Contenido |
|---|---|
| 8 min | Presentación del módulo: propósito, lugar en la Línea 1, relación con Arquitectura y Diseño de Software Moderno (anterior) y con Seguridad e Integración (posteriores). |
| 7 min | Los 4 RAE y las 3 unidades. Las 6 actividades y su calendario. Insistir en que **el caso empresarial se elige en la Actividad 2 y se conserva hasta la 6**. |
| 5 min | Metodología ABP y sus cuatro pasos. |
| 5 min | Recorrido del repositorio del curso: dónde está cada cosa. |

**Puntos a dejar explícitos desde el primer día:**

- Los equipos son de 2 a 3 personas, se conforman en la **Semana 3** y la primera entrega
  colaborativa cierra en la **Semana 4**; conviene que vayan pensándolo desde ya.
- Cada integrante sube su propio archivo, aunque el trabajo sea colaborativo.
- Las conclusiones son individuales.
- El uso de IA está permitido y **debe declararse con bitácora**.
- La Actividad 6 exige desplegar la aplicación **en un clúster que no sea el del propio
  equipo de desarrollo**. No hace falta una cuenta de pago: el Laboratorio 04 describe un
  camino con clúster local (el de un compañero, o uno recreado desde cero) que es suficiente
  para la entrega, y un camino opcional en nube real para quien tenga cuenta.

---

## Bloque 2 · Evaluación diagnóstica (20 min)

Aplicar el instrumento de [05-evaluacion-diagnostica.md](05-evaluacion-diagnostica.md).

**No es calificable.** Decirlo explícitamente: lo que interesa es saber de dónde parte el
grupo, no clasificarlo.

Al recoger, hacer una lectura rápida en voz alta de las respuestas a la pregunta sobre qué
entienden por «la nube». Suele aparecer la definición de *almacenamiento remoto*, y sirve de
entrada perfecta al Bloque 3: la nube no es un disco duro en Internet.

---

## Bloque 3 · Eje 1 — Fundamentos de la computación en la nube (75 min)

**Material:** [01-fundamentos-cloud.md](01-fundamentos-cloud.md), secciones 1 a 3.

### 3.1 El problema antes de la solución (12 min)

Pregunta detonadora para abrir:

> «Una tienda en línea vende el 40 % de su año en noviembre y diciembre. ¿Cuántos servidores
> compra?»

Dejar que el grupo discuta 3–4 minutos. Las respuestas típicas —comprar para el pico,
comprar para el promedio, arrendar— son exactamente el espacio de soluciones del que surge
la nube. Conducir hacia el dilema de sobrecapacidad frente a saturación.

### 3.2 Definición NIST (15 min)

Presentar la definición completa y descomponerla. Insistir en que es una **definición
operativa, no un eslogan comercial**: permite decidir si algo es nube o no.

Anunciar que los modelos de servicio y de despliegue se ven en la Unidad 2, para que nadie
espere IaaS/PaaS/SaaS hoy.

### 3.3 Las cinco características esenciales (40 min, ~8 min cada una)

Para cada característica: definición, consecuencia arquitectónica y un contraejemplo.

| Característica | Punto de énfasis |
|---|---|
| Autoservicio bajo demanda | *Unilateral*: sin intervención humana del proveedor. Es la raíz de la infraestructura como código. |
| Acceso amplio por red | Protocolos estándar. Todo componente se consume por red → contratos de API. |
| Agrupación de recursos | Multitenencia, independencia de ubicación, regiones. Vecino ruidoso y residencia de datos. |
| **Elasticidad rápida** | **Bloque más importante de la sesión.** Separar escalabilidad de elasticidad, y vertical de horizontal. |
| Servicio medido | El costo como métrica de ingeniería. Enlazar con el RAE 3. |

**En elasticidad, dedicar tiempo al razonamiento clave:**

> elasticidad real → escalamiento horizontal → N copias de la aplicación →
> la aplicación no puede guardar estado local

Este encadenamiento es el que justifica todo el resto del módulo. Si el grupo se lleva una
sola idea de la sesión, debe ser esta. El Laboratorio 01 la demuestra experimentalmente, así
que conviene anunciarlo aquí: «esto lo vamos a comprobar con datos en un rato».

### 3.4 Cierre del bloque (8 min)

Aplicar la lista de verificación de la sección 3.6 a dos o tres ejemplos propuestos por el
grupo.

---

## Pausa (15 min)

---

## Bloque 4 · Eje 1 — Virtualización y contenedores (45 min)

**Material:** sección 4 de la teoría.

| Tiempo | Contenido |
|---|---|
| 10 min | Evolución: servidor físico → virtualización → contenedores → orquestación. |
| 20 min | VM frente a contenedor. Trabajar sobre el diagrama de pilas: qué comparte cada modelo. Recorrer la tabla comparativa criterio por criterio. |
| 7 min | Que no son excluyentes: en la nube los contenedores corren dentro de VM. |
| 8 min | Las tres propiedades que hacen de los contenedores la unidad natural de los microservicios: portabilidad, inmutabilidad, granularidad. |

**Error conceptual a desmontar activamente:** «un contenedor es una máquina virtual
ligera». No lo es: no hay sistema operativo huésped, se comparte el kernel. De ahí se
derivan el arranque en segundos, la densidad y también el aislamiento más débil.

**Pregunta para el grupo:** «Si el aislamiento del contenedor es más débil, ¿por qué la
industria los usa igual?» → conduce a la respuesta real: se combinan ambas capas.

---

## Bloque 5 · Eje 1 — Economía, responsabilidad compartida y efectos en el diseño (40 min)

**Material:** secciones 5, 6 y 7 de la teoría.

| Tiempo | Contenido |
|---|---|
| 10 min | Responsabilidad compartida. Insistir: **datos e identidades son siempre del cliente**. Ejemplo de bucket mal configurado. |
| 8 min | CapEx → OpEx. El costo de un experimento fallido cae, y eso habilita experimentación arquitectónica (RAE 3). |
| 12 min | **Lo que la nube no resuelve.** Recorrer la tabla de desafíos. Es el bloque que forma el criterio crítico que la Actividad 4 evalúa. |
| 10 min | Tabla «qué cambia en el diseño de aplicaciones». Cerrar con el diagrama entorno → aplicación → microservicios + contenedores. **Es la bisagra hacia el Bloque 6.** |

**Advertencia pedagógica.** Este es el bloque donde es más fácil caer en el discurso
promocional. El PAC pide explícitamente lenguaje «prudente y proporcional». Modelar ese
registro aquí: la nube tiene costos, riesgos y dependencias, y nombrarlos es parte del
trabajo profesional.

---

## Bloque 6 · Eje 2 — Principios de arquitectura de microservicios (80 min)

**Material:** [02-microservicios.md](02-microservicios.md), completo.

**Objetivo del bloque:** que el grupo pueda enunciar los principios del estilo **y** calcular
su costo. Un estudiante que termine la sesión convencido de que los microservicios son
siempre mejores no ha aprendido el bloque.

### 6.1 El monolito, y qué se rompe de verdad (12 min)

Pregunta detonadora, antes de cualquier definición:

> «¿Qué ventajas tiene un monolito? Nómbrenme tres.»

Es deliberadamente contraintuitiva: el grupo espera que se ataque al monolito. Si cuesta
arrancar, dar la primera: *una llamada a función no falla por la red.* Las demás suelen salir.

Luego recorrer la tabla de la sección 1.1 —cadencia de despliegue, granularidad de
escalamiento, radio de impacto, coordinación— y detenerse en la última fila: **la modularidad
del monolito es una convención, no una restricción.** Ahí está el argumento real del estilo.

Cerrar con la Ley de Conway. Preguntar: «si cuatro equipos construyen un sistema, ¿cuántas
partes va a tener?»

### 6.2 Definición y delimitación (10 min)

Presentar la definición de Lewis y Fowler y la de Newman, y quedarse con los dos elementos
operativos: **despliegue independiente** y **frontera de dominio**.

Dedicar la mitad del tiempo a la tabla de lo que «pequeño» **no** significa. Es donde está la
confusión real del grupo.

**Pregunta de control:**

> «Tenemos doce servicios en doce contenedores, cada uno en su repositorio, y los desplegamos
> todos los jueves por la noche en un orden establecido. ¿Tenemos microservicios?»

La respuesta —no— abre el camino al bloque 6.5.

### 6.3 Los tres principios constitutivos (18 min)

| Tiempo | Contenido |
|---|---|
| 5 min | **Capacidad de negocio, no capa técnica.** Trabajar el diagrama de la sección 3.1. Pregunta: «con la descomposición por capas, ¿qué pasa si añado un campo a un producto?» |
| 8 min | **Autonomía de despliegue.** Formular la prueba en voz alta: *¿puedo desplegar esto ahora mismo sin tocar nada más?* Insistir en que es un criterio binario. |
| 5 min | **Propiedad exclusiva de los datos.** El diagrama de la base de datos compartida. Nombrar el precio sin adornos: se pierden las uniones entre dominios y las transacciones que los abarcan. |

Los cinco principios restantes (3.4 a 3.8) se enuncian en dos minutos y se remite a la lectura:
cada uno tiene su laboratorio más adelante —contratos en la Semana 6, resiliencia en la 6,
observabilidad en la 7—, así que no hace falta agotarlos hoy.

### 6.4 Dónde va la frontera (15 min) — actividad en grupos

**Es el momento de mayor valor del bloque.** No explicar: hacer.

Plantear al grupo, en parejas y por cinco minutos:

> «Definan qué es un *cliente* en una empresa de comercio electrónico. Una sola definición,
> que sirva para toda la empresa.»

Dejar que discutan. **No van a converger**, y eso es el resultado buscado.

Recoger tres o cuatro definiciones en el tablero y mostrar que son incompatibles entre sí:
para ventas es un contacto con historial; para logística, una dirección con restricciones
horarias; para facturación, un NIT con cupo de crédito. Entonces enunciar la conclusión:

> **No hay una definición. Hay tres contextos acotados, y la frontera del servicio va donde
> cambia el significado de las palabras.**

Cerrar con las dos heurísticas de la sección 4.3 —qué cambia junto en el historial del
repositorio, y dónde está la frontera transaccional— y con los cuatro tipos de acoplamiento.
De los cuatro, subrayar el último: **el acoplamiento de dominio es inevitable y aceptable; el
objetivo no es cero acoplamiento.**

### 6.5 El monolito distribuido (8 min)

Recorrer la tabla de síntomas de la sección 5.1 y volver sobre la pregunta de control del 6.2.

Detenerse en la fila de la biblioteca compartida de modelos de dominio: es el error que el
grupo va a cometer en la Actividad 6 si nadie lo nombra hoy. Formularlo como regla: **compartir
código técnico, sí; compartir código de dominio, no.**

Terminar con la tabla comparativa de 5.2, que es la que deja la idea: el monolito distribuido
paga todos los costos y no cobra ninguno de los beneficios.

### 6.6 El costo de distribuir (12 min)

| Tiempo | Contenido |
|---|---|
| 5 min | Las ocho falacias. No leerlas una por una: proyectarlas y pedir al grupo un ejemplo concreto de dos de ellas. |
| 7 min | **La aritmética de la disponibilidad.** Hacer la cuenta en el tablero, no en la diapositiva. |

La cuenta, escrita a mano:

```
un servicio al 99,9 %, con 9 dependencias sincrónicas al 99,9 %

0,999 ^ 10 = 0,990   →   99,0 %

9 horas de caída al año  →  88 horas
```

**Es el número que cambia la conversación.** De aquí salen las dos decisiones de diseño que el
módulo practica después: reducir las dependencias sincrónicas y diseñar la degradación parcial.

### 6.7 Cuándo no hacer microservicios (5 min)

Recorrer los requisitos previos de la sección 8.1 y la tabla de 8.2. Enunciar la recomendación
de Fowler —**monolito primero**— y el patrón de la higuera estranguladora en una frase.

**Cerrar el bloque con esto, textualmente:**

> «La Actividad 4 les va a pedir decidir una arquitectura y justificarla. Una justificación que
> solo diga por qué los microservicios son buenos no basta. Tienen que decir qué les costó la
> decisión y por qué la tomaron igual.»

**Advertencia pedagógica.** Este es el bloque donde el registro promocional hace más daño. El
PAC pide lenguaje «prudente y proporcional», y aquí eso significa algo concreto: presentar el
estilo con su precio calculado. Si el grupo sale creyendo que distribuir es gratis, la
Actividad 4 saldrá mal y la Actividad 6 peor.

---

## Bloque 7 · Laboratorio 01 (45 min)

**Material:** [03-laboratorio-01-entorno.md](03-laboratorio-01-entorno.md).

| Tiempo | Contenido |
|---|---|
| 10 min | Pasos 1 a 3: verificación de herramientas y primer contenedor. Resolver instalaciones fallidas en el momento. |
| 8 min | Pasos 4 y 5: leer `app.py`, construir la imagen, ejecutar, ver logs y capas. |
| 20 min | **Paso 6: el experimento.** Tres réplicas, fragmentación del contador, pérdida al reiniciar. |
| 7 min | Puesta en común de lo observado. |

**Gestión del tiempo.** Si el grupo se atasca en instalaciones, priorizar el paso 6: es el
que tiene valor conceptual. Quien no logre instalar Docker en clase puede seguir la
demostración del docente y completar el laboratorio en el trabajo independiente.

**Momento clave.** Cuando aparezcan los tres contadores en 1 después de tres peticiones,
detener la actividad y preguntar al grupo —antes de explicar— qué está pasando. La
respuesta tiene mucho más valor si la construyen ellos.

---

## Bloque 8 · Cierre (15 min)

| Tiempo | Contenido |
|---|---|
| 7 min | Síntesis de la sesión: recorrer el diagrama de la sección 10 del eje 2, de elasticidad a descomposición y a su costo. Es la cadena que une los dos ejes. |
| 4 min | Encuadre de la Semana 2: si la instancia debe ser intercambiable y reproducible, el artefacto que se despliega tiene que ser inmutable y traer sus dependencias dentro. De ahí los contenedores. |
| 4 min | Trabajo independiente: las dos lecturas centrales, las dos entradas de Fowler, cierre del laboratorio y los **dos** ejercicios (clasificación de infraestructuras y decisión arquitectónica). Recordar que el Cuestionario 1 cierra la Semana 2 y que evalúa **los dos ejes**. |

**Dos preguntas de cierre para dejar abiertas:**

> «Si una aplicación monolítica se contenedoriza tal cual y se despliega en la nube,
> ¿se vuelve elástica?»

> «¿Qué tendría que ocurrir en su organización para que distribuir fuera una buena idea?»

La primera se responde en la Semana 2, con el experimento del paso 6 del laboratorio. La
segunda es, literalmente, lo que la Actividad 4 pedirá argumentar.

---

## Notas de seguimiento

Espacio para registrar, después de la sesión, qué funcionó y qué ajustar:

| Aspecto | Observación |
|---|---|
| Nivel previo del grupo | |
| Bloques que tomaron más tiempo del previsto | |
| Problemas de instalación encontrados | |
| Dudas recurrentes | |
| Ajustes para la próxima cohorte | |

---

| ← | Semana 1 | → |
|---|---|---|
| [Recursos](04-recursos.md) | **Guion de clase** | [Guía de la semana](README.md) |
