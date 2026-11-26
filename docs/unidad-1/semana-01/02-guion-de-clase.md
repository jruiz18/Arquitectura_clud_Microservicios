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

## Bloque 1 · Encuadre del módulo (30 min)

**Objetivo:** que el grupo sepa qué se va a hacer, cómo se evalúa y de qué depende la nota.

| Tiempo | Contenido |
|---|---|
| 10 min | Presentación del módulo: propósito, lugar en la Línea 1, relación con Arquitectura y Diseño de Software Moderno (anterior) y con Seguridad e Integración (posteriores). |
| 10 min | Los 4 RAE y las 3 unidades. Las 6 actividades y su calendario. Insistir en que **el caso empresarial se elige en la Actividad 2 y se conserva hasta la 6**. |
| 5 min | Metodología ABP y sus cuatro pasos. |
| 5 min | Recorrido del repositorio del curso: dónde está cada cosa. |

**Puntos a dejar explícitos desde el primer día:**

- Los equipos son de 2 a 3 personas y se conforman en la Semana 3; conviene que vayan
  pensándolo desde ya.
- Cada integrante sube su propio archivo, aunque el trabajo sea colaborativo.
- Las conclusiones son individuales.
- El uso de IA está permitido y **debe declararse con bitácora**.
- La Actividad 6 exige desplegar en una nube de práctica: hay que crear la cuenta con
  tiempo, no la última semana.

---

## Bloque 2 · Evaluación diagnóstica (30 min)

Aplicar el instrumento de [05-evaluacion-diagnostica.md](05-evaluacion-diagnostica.md).

**No es calificable.** Decirlo explícitamente: lo que interesa es saber de dónde parte el
grupo, no clasificarlo.

Al recoger, hacer una lectura rápida en voz alta de las respuestas a la pregunta sobre qué
entienden por «la nube». Suele aparecer la definición de *almacenamiento remoto*, y sirve de
entrada perfecta al Bloque 3: la nube no es un disco duro en Internet.

---

## Bloque 3 · Fundamentos de la computación en la nube (90 min)

**Material:** [01-fundamentos-cloud.md](01-fundamentos-cloud.md), secciones 1 a 3.

### 3.1 El problema antes de la solución (15 min)

Pregunta detonadora para abrir:

> «Una tienda en línea vende el 40 % de su año en noviembre y diciembre. ¿Cuántos servidores
> compra?»

Dejar que el grupo discuta 3–4 minutos. Las respuestas típicas —comprar para el pico,
comprar para el promedio, arrendar— son exactamente el espacio de soluciones del que surge
la nube. Conducir hacia el dilema de sobrecapacidad frente a saturación.

### 3.2 Definición NIST (20 min)

Presentar la definición completa y descomponerla. Insistir en que es una **definición
operativa, no un eslogan comercial**: permite decidir si algo es nube o no.

Anunciar que los modelos de servicio y de despliegue se ven en la Unidad 2, para que nadie
espere IaaS/PaaS/SaaS hoy.

### 3.3 Las cinco características esenciales (45 min, ~9 min cada una)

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

### 3.4 Cierre del bloque (10 min)

Aplicar la lista de verificación de la sección 3.6 a dos o tres ejemplos propuestos por el
grupo.

---

## Pausa (20 min)

---

## Bloque 4 · Virtualización y contenedores (60 min)

**Material:** sección 4 de la teoría.

| Tiempo | Contenido |
|---|---|
| 15 min | Evolución: servidor físico → virtualización → contenedores → orquestación. |
| 25 min | VM frente a contenedor. Trabajar sobre el diagrama de pilas: qué comparte cada modelo. Recorrer la tabla comparativa criterio por criterio. |
| 10 min | Que no son excluyentes: en la nube los contenedores corren dentro de VM. |
| 10 min | Las tres propiedades que hacen de los contenedores la unidad natural de los microservicios: portabilidad, inmutabilidad, granularidad. |

**Error conceptual a desmontar activamente:** «un contenedor es una máquina virtual
ligera». No lo es: no hay sistema operativo huésped, se comparte el kernel. De ahí se
derivan el arranque en segundos, la densidad y también el aislamiento más débil.

**Pregunta para el grupo:** «Si el aislamiento del contenedor es más débil, ¿por qué la
industria los usa igual?» → conduce a la respuesta real: se combinan ambas capas.

---

## Bloque 5 · Economía, responsabilidad compartida y efectos en el diseño (60 min)

**Material:** secciones 5, 6 y 7 de la teoría.

| Tiempo | Contenido |
|---|---|
| 15 min | Responsabilidad compartida. Insistir: **datos e identidades son siempre del cliente**. Ejemplo de bucket mal configurado. |
| 15 min | CapEx → OpEx. El costo de un experimento fallido cae, y eso habilita experimentación arquitectónica (RAE 3). |
| 15 min | **Lo que la nube no resuelve.** Recorrer la tabla de desafíos. Es el bloque que forma el criterio crítico que la Actividad 4 evalúa. |
| 15 min | Tabla «qué cambia en el diseño de aplicaciones». Cerrar con el diagrama entorno → aplicación → microservicios + contenedores. |

**Advertencia pedagógica.** Este es el bloque donde es más fácil caer en el discurso
promocional. El PAC pide explícitamente lenguaje «prudente y proporcional». Modelar ese
registro aquí: la nube tiene costos, riesgos y dependencias, y nombrarlos es parte del
trabajo profesional.

---

## Bloque 6 · Laboratorio 01 (70 min)

**Material:** [03-laboratorio-01-entorno.md](03-laboratorio-01-entorno.md).

| Tiempo | Contenido |
|---|---|
| 15 min | Pasos 1 a 3: verificación de herramientas y primer contenedor. Resolver instalaciones fallidas en el momento. |
| 15 min | Pasos 4 y 5: leer `app.py`, construir la imagen, ejecutar, ver logs y capas. |
| 30 min | **Paso 6: el experimento.** Tres réplicas, fragmentación del contador, pérdida al reiniciar. |
| 10 min | Puesta en común de lo observado. |

**Gestión del tiempo.** Si el grupo se atasca en instalaciones, priorizar el paso 6: es el
que tiene valor conceptual. Quien no logre instalar Docker en clase puede seguir la
demostración del docente y completar el laboratorio en el trabajo independiente.

**Momento clave.** Cuando aparezcan los tres contadores en 1 después de tres peticiones,
detener la actividad y preguntar al grupo —antes de explicar— qué está pasando. La
respuesta tiene mucho más valor si la construyen ellos.

---

## Bloque 7 · Cierre (20 min)

| Tiempo | Contenido |
|---|---|
| 8 min | Síntesis: las cinco características, y el encadenamiento elasticidad → horizontal → sin estado. |
| 7 min | Encuadre de la Semana 2: si la aplicación no puede guardar estado local y debe poder replicarse, ¿cómo conviene estructurarla? → microservicios. |
| 5 min | Asignación del trabajo independiente: lecturas, cierre del laboratorio, ejercicio de clasificación. Recordar que el Cuestionario 1 cierra la Semana 2. |

**Pregunta de cierre para dejar abierta:**

> «Si una aplicación monolítica se contenedoriza tal cual y se despliega en la nube,
> ¿se vuelve elástica?»

La respuesta —no necesariamente— es el punto de partida de la Semana 2.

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
