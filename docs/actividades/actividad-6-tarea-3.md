# Actividad 6 — Implementando aplicación basada en microservicios y valorando el uso responsable de recursos cloud

| | |
|---|---|
| **Unidad** | 3 |
| **RAE** | 3 — Compartir apertura a la innovación tecnológica y responsabilidad en el manejo de recursos de infraestructura<br/>4 — Desarrollar aplicaciones distribuidas en plataformas cloud aplicando buenas prácticas de integración y despliegue |
| **Instrumento** | Tarea 3 — Aplicación funcional + informe técnico |
| **Modalidad** | Colaborativa · los mismos equipos de 2 a 3 estudiantes |
| **Paso ABP** | **Paso 3 — Desarrollo de soluciones** y **Paso 4 — Evaluación y reflexión** |
| **Semana sugerida de entrega** | 7 |
| **Entregable** | Aplicación distribuida funcional + informe técnico en PDF + código fuente |

## Saberes evaluados

| Dimensión | Descriptor |
|---|---|
| **Cognitivo** | Conoce los fundamentos del desarrollo de aplicaciones distribuidas en plataformas cloud. |
| **Procedimental** | Configura, adapta y despliega aplicaciones distribuidas en plataformas cloud. |
| **Actitudinal** | Apertura frente al desarrollo de aplicaciones distribuidas en plataformas cloud. |

## Criterio de desempeño

> Configura, adapta y ejecuta una aplicación distribuida a partir de un proyecto base,
> verificando la comunicación entre sus servicios y documentando su funcionamiento y
> despliegue en un entorno cloud de práctica. Asimismo, analiza las decisiones tecnológicas
> adoptadas y propone acciones para el aprovechamiento responsable de los recursos de
> infraestructura, demostrando apertura frente a nuevas alternativas tecnológicas.

## Descripción

Es la actividad de cierre del módulo. Consiste en **implementar una aplicación distribuida
basada en microservicios** a partir de un **proyecto base proporcionado por el docente**,
desplegarla en un entorno cloud de práctica y evaluar el uso responsable de los recursos.

Integra los dos últimos pasos del ABP: **Paso 3**, proponer y evaluar soluciones al problema
identificado, y **Paso 4**, reflexionar sobre el proceso y los resultados obtenidos.

> 🔗 **Cierre del hilo.** Se retoma el proyecto producto de las Actividades 2 y 4: el
> problema identificado y la arquitectura seleccionada.

> 📄 **El enunciado completo, con el escenario de empresa y las seis preguntas que hay que
> saber responder, está en el
> [Laboratorio 03](../unidad-3/semana-06/03-laboratorio-03-comunicacion.md#enunciado--el-problema-a-resolver).
> Ese laboratorio **es** el proyecto base de esta actividad: no hay un proyecto aparte.

## Desarrollo

1. **Retomar y revisar el proyecto base.** Examinar la aplicación proporcionada por el
   docente: identificar los microservicios que la conforman, sus funcionalidades,
   dependencias y mecanismos de comunicación.
2. **Configuración de la aplicación.** Preparar el entorno de desarrollo, configurar las
   dependencias y realizar los ajustes necesarios para ejecutar los microservicios. Utilizar
   **Docker** para contenerizar los componentes, según las características del proyecto base.
3. **Integración de microservicios.** Verificar la comunicación entre los servicios mediante
   las APIs disponibles. Realizar pruebas que comprueben el intercambio de información y el
   funcionamiento de las operaciones principales.
4. **Despliegue en un entorno cloud.** Implementar la aplicación en un entorno cloud de
   práctica. Documentar las configuraciones realizadas y comprobar que los componentes se
   ejecutan correctamente.

   > **Qué cuenta como «entorno cloud de práctica».** Lo que se evalúa es que el despliegue
   > sea **declarativo y reproducible**: que los mismos manifiestos levanten el sistema en
   > cualquier clúster conforme, en una máquina que no es la de desarrollo. **No se exige una
   > cuenta de pago.** El [paso 18 del Laboratorio 03](../unidad-3/semana-06/03-laboratorio-03-comunicacion.md#paso-18--sacar-el-sistema-de-su-portátil)
   > describe los dos caminos admitidos:
   >
   > - **Camino A — clúster que no es el propio** (el de un compañero del equipo, uno recreado
   >   desde cero, o un segundo contexto). **Suficiente para la entrega, sin costo.**
   > - **Camino B — nube real**, publicando las imágenes en un registro y exponiendo con
   >   `LoadBalancer`. **Opcional**, para quien disponga de cuenta o nivel gratuito.
   >
   > Lo que **no** se acepta por ninguno de los dos caminos es un despliegue hecho a mano con
   > `docker run` en un servidor: eso no demuestra reproducibilidad.
5. **Verificación y análisis.** Ejecutar pruebas funcionales y registrar sus resultados.
   Identificar dificultades de integración, disponibilidad, rendimiento y administración de
   los servicios.
6. **Evaluación del uso responsable de recursos.** Analizar las decisiones tecnológicas
   adoptadas considerando consumo de infraestructura, seguridad, costos y posibilidades de
   optimización. **Proponer acciones concretas** para mejorar la eficiencia de la solución.
7. **Producto final.** Preparar el informe técnico con todo lo anterior.

## Estructura del entregable

| Apartado | Contenido |
|---|---|
| **Portada** | Datos de cada estudiante e información institucional, del curso y de la actividad. |
| **Introducción** | Descripción y estructura del trabajo; propósito de la actividad y de la solución tecnológica implementada. |
| **Desarrollo** | 1. **Descripción de la aplicación**: microservicios, funcionalidades y tecnologías utilizadas.<br/>2. **Arquitectura de la solución**: diagrama de los microservicios y sus mecanismos de comunicación.<br/>3. **Implementación e integración**: configuraciones realizadas, contenerización con Docker y pruebas de comunicación mediante APIs.<br/>4. **Despliegue cloud**: entorno utilizado, procedimiento y evidencias de ejecución.<br/>5. **Pruebas de funcionamiento**: capturas que evidencien la ejecución, las respuestas de las APIs y los resultados.<br/>6. **Uso responsable de recursos**: análisis de seguridad, consumo de infraestructura y costos, con propuestas de optimización.<br/>7. **Código fuente**, archivos de configuración e instrucciones para reproducir la implementación. |
| **Conclusiones** | Reflexión personal de cada integrante sobre resultados, dificultades encontradas, aprendizajes y oportunidades de mejora. |
| **Referencias** | Fuentes citadas, en Normas APA. *No referenciar fuentes no citadas.* |
| **Anexos** | Evidencias, gráficos, tablas y **bitácora de uso ético de IA**. |

Formato PDF, con redacción técnica, ortografía adecuada, organización coherente y
**evidencias legibles**.

## Orientación práctica

### Sobre las evidencias

Las capturas son parte sustancial de la calificación y deben ser **legibles**. Para cada
prueba conviene que se vea: la petición enviada, la respuesta recibida y el identificador
del servicio que respondió. Una captura de una terminal diminuta o recortada no sirve como
evidencia.

Mínimo recomendable de evidencias:

| Evidencia | Qué debe mostrar |
|---|---|
| Construcción de imágenes | Salida del `build` concluido correctamente |
| Servicios en ejecución | Listado de contenedores o pods activos y saludables |
| Comunicación entre servicios | Petición y respuesta de una operación que atraviese más de un microservicio |
| Despliegue cloud | **Camino A:** `kubectl get pods` y `kubectl config current-context` en el clúster de destino, más una petición funcionando contra él. **Camino B:** consola del proveedor con el clúster y el balanceador |
| Prueba funcional | Operación principal del caso, de extremo a extremo |
| Consumo y costos | **Camino A:** `kubectl top pods` frente a las `requests` declaradas, con la estimación de [`costos.md`](../unidad-3/semana-06/laboratorio-03/costos.md). **Camino B:** panel de costos del proveedor |

### Sobre la reproducibilidad

El enunciado exige entregar «las instrucciones para reproducir la implementación». En la
práctica, esto significa que **alguien ajeno al equipo debe poder levantar la aplicación
siguiendo el documento**. Un `README` con los pasos exactos, los requisitos previos y las
variables de configuración necesarias es la forma habitual de cumplirlo.

### Sobre el uso responsable de recursos

Es el apartado que materializa el RAE 3 y no debe resolverse con generalidades. Lo que se
espera es un análisis con datos propios y **acciones concretas**:

| Dimensión | Preguntas a responder con evidencia |
|---|---|
| **Consumo** | ¿Qué recursos se aprovisionaron? ¿Qué tamaño tienen? ¿Están dimensionados o sobredimensionados? |
| **Costos** | ¿Cuánto costó el entorno durante la práctica? ¿Qué componente concentra el gasto? |
| **Seguridad** | ¿Hay credenciales en el código? ¿Qué puertos quedaron expuestos? ¿Los contenedores corren como root? |
| **Optimización** | ¿Qué cambiaría para consumir menos sin perder función? Proponga acciones específicas, no principios generales. |

Una conclusión del tipo «se recomienda optimizar los recursos» no evidencia el RAE. Una del
tipo «las tres réplicas del servicio de reportes estuvieron por debajo del 10 % de CPU
durante todas las pruebas; reducirlas a una y activar escalado automático a partir del 70 %
mantendría la función y reduciría el consumo» sí lo hace.

> **Recordatorio operativo.** Elimine o apague los recursos cloud al terminar. Si siguió el
> Camino B, borre además el balanceador y el clúster desde la consola del proveedor: un
> clúster gestionado vacío sigue facturando el plano de control, y un balanceador se factura
> por hora aunque no reciba una sola petición. Documentar
> que se hizo —y mostrarlo— es parte de la gestión responsable que la actividad evalúa.

## Consideraciones y criterios

- Revisar el material de apoyo de la tercera unidad.
- Redacción clara, argumentos sustentados en los recursos consultados y en el criterio
  académico-científico del equipo, con citas y referencias.
- **Bitácora de uso responsable de IA**, o declaración explícita de no uso.
- Contrastar con la rúbrica antes de subir.
- Normas APA y normas gramaticales para trabajos escritos.
- Lenguaje claro, académico, prudente y proporcional.

## Bibliografía de la actividad

### Revisión básica

- Giraldo-Mejia, J. C., et al. (2025). Arquitectura de microservicios en Azure para la
  recuperación automatizada de incidentes. *Salud, Ciencia y Tecnología, 5*, 1–8.
- Mamani-Rodríguez, Z., del Pino-Rodríguez, L., y Gonzales-Suarez, J. C. (2020). Arquitectura
  basada en microservicios y DevOps para una ingeniería de software continua. *Industrial
  Data, 23*(2), 141–149.
- Ortega-Leonato, A. (2024). *Diseño y despliegue de una solución CI/CD y microservicios con
  AWS* [Trabajo de pregrado, pp. 7–58]. Universidad Politécnica de Madrid.
- Santos-Sakurada, D. A. (2025). *Creación de microservicios en Microsoft Azure para
  productos de generación y revisión de informes financieros* [Trabajo de pregrado,
  pp. 7–9]. Universidad de Chile.

### Revisión complementaria

- Pragma S.A. (2023, octubre 13). *Pragma Talk: Arquitectura de Microservicios en AWS y sus
  componentes esenciales* [Video]. YouTube.
- Smart Data. (2025, abril 24). *Microservicios en AWS. Diseño y despliegue* [Video]. YouTube.
- Smart Data. (2024, octubre 31). *Arquitectura de Microservicios en AWS* [Video]. YouTube.

## Autocontrol antes de entregar

- [ ] ¿La aplicación **se ejecuta** y los servicios se comunican entre sí?
- [ ] ¿Hay un diagrama de arquitectura con los mecanismos de comunicación?
- [ ] ¿Las evidencias son legibles y cubren construcción, ejecución, integración y despliegue?
- [ ] ¿Se documentó el procedimiento de despliegue, y se indicó qué camino (A o B) se siguió?
- [ ] ¿Se entregan código fuente, archivos de configuración e instrucciones de reproducción?
- [ ] ¿El análisis de uso responsable tiene **datos propios** y **acciones concretas**?
- [ ] ¿Cada integrante aportó su reflexión personal?
- [ ] ¿Está la bitácora de IA?
- [ ] ¿Se apagaron o eliminaron los recursos cloud al terminar?
