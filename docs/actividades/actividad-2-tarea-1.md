# Actividad 2 — Analizando tecnologías de contenedores y orquestación en arquitecturas de microservicios

| | |
|---|---|
| **Unidad** | 1 |
| **RAE** | 1 — Concluir sobre los fundamentos de la computación en la nube, contenedores, orquestación y principios de microservicios |
| **Instrumento** | Tarea 1 — Informe de análisis |
| **Modalidad** | Colaborativa · equipos de 2 a 3 estudiantes, conformados libremente |
| **Paso ABP** | **Paso 1 — Identificación del problema** |
| **Semana sugerida de entrega** | 3 |
| **Entregable** | Informe en Word o PDF, Normas APA |

## Saberes evaluados

| Dimensión | Descriptor |
|---|---|
| **Cognitivo** | Reconoce los fundamentos de la computación en la nube, contenedores, orquestación y principios de microservicios. |
| **Procedimental** | Analiza el funcionamiento de los contenedores y las herramientas de orquestación. |
| **Actitudinal** | Valora la importancia de seleccionar tecnologías adecuadas. |

## Criterio de desempeño

> Analiza las características y funcionalidades de Docker y Kubernetes, reconociendo su
> utilidad para la contenerización, administración y despliegue de aplicaciones basadas en
> microservicios.

## Descripción

Elaborar un **informe de análisis** a partir de una situación empresarial que requiera
mejorar el despliegue, la escalabilidad y la administración de sus aplicaciones. Es la
primera aplicación de la estrategia ABP: **Paso 1, identificación del problema**.

> ⚠️ **Decisión que condiciona todo el módulo.** La empresa que elija aquí es la misma que
> trabajará en las Actividades 4 y 6. Escoja un caso con un problema de despliegue,
> escalabilidad o administración lo bastante **concreto y acotado** como para que en la
> Actividad 6 pueda implementarse y desplegarse una solución basada en microservicios.

## Desarrollo

1. **Elegir la organización.** Una empresa real o ficticia que presente dificultades
   relacionadas con el despliegue o la administración de aplicaciones.
2. **Describir la organización**, sus necesidades tecnológicas y la problemática
   identificada.
3. **Analizar Docker y Kubernetes**: características y funcionalidades, estableciendo sus
   diferencias y la manera en que pueden complementarse.
4. **Explicar cómo ambas tecnologías contribuyen a solucionar la problemática**
   identificada, considerando portabilidad, escalabilidad, disponibilidad y administración
   de recursos.
5. **Elaborar el informe** con la contextualización del caso, el análisis de las
   tecnologías, su aplicación a la situación seleccionada y las conclusiones del equipo.

## Estructura del entregable

Cada integrante sube al aula, por el enlace de la actividad, un archivo en Word o PDF bajo
Normas APA con esta estructura:

| Apartado | Contenido |
|---|---|
| **Portada** | Datos de cada estudiante e información institucional, del curso y de la actividad. |
| **Introducción** | Presentación del caso y descripción de la estructura del trabajo. |
| **Desarrollo** | 1. Caracterización de la organización.<br/>2. Identificación de la problemática.<br/>3. Análisis de Docker y Kubernetes.<br/>4. Aplicación al contexto empresarial escogido, explicando su contribución para solucionar la problemática. |
| **Conclusión técnica** | Ideas generales y cierre del tema. **Mínimo tres conclusiones personales por cada integrante** del equipo, que reflejen o expliquen la utilidad del tema. |
| **Referencias** | Fuentes citadas, en Normas APA. *No referenciar fuentes no citadas.* |
| **Anexos** | Recursos empleados: evidencias, gráficos, tablas y **bitácora de uso ético de IA**. |

## Consideraciones y criterios

- Redacción clara, argumentos sustentados en los recursos consultados y en el criterio
  académico-científico del equipo, con citas y referencias.
- **Bitácora de uso responsable de IA**: herramienta empleada, prompt proporcionado,
  respuesta obtenida, ajustes realizados y forma de validación. Si no se usó IA, indicarlo
  en una línea del informe. El uso de IA no sustituye el análisis propio, la citación de
  fuentes ni la responsabilidad académica.
- Contrastar el trabajo con la rúbrica **antes** de subirlo: verificar que responde al RAE y
  a los saberes de la actividad, que las evidencias respaldan el problema formulado y que la
  alternativa proyectada responde a esa misma necesidad.
- Seguimiento de Normas APA y de las normas gramaticales: redacción, ortografía, ilación de
  ideas, coherencia y cohesión, argumentación y actitud crítica.
- Lenguaje claro, académico, **prudente y proporcional**, sin exagerar, minimizar ni afirmar
  asuntos que no estén sustentados.

## Orientación para el análisis técnico

El núcleo evaluable es el punto 3: **diferencias y complementariedad entre Docker y
Kubernetes**. Un error frecuente es tratarlos como alternativas. No lo son:

```mermaid
flowchart LR
    D["<b>Docker</b><br/>Empaqueta y ejecuta<br/>un contenedor<br/><i>¿Cómo construyo y corro<br/>un servicio?</i>"]
    K["<b>Kubernetes</b><br/>Gestiona muchos contenedores<br/>sobre un clúster<br/><i>¿Cómo los mantengo corriendo,<br/>escalados y accesibles?</i>"]
    D -->|"produce la imagen<br/>que K8s despliega"| K
```

Ejes sugeridos para estructurar la comparación, alineados con los cuatro aspectos que pide
el enunciado:

| Aspecto | Qué aporta Docker | Qué aporta Kubernetes |
|---|---|---|
| **Portabilidad** | Imagen inmutable con la aplicación y sus dependencias | Abstracción del clúster: el mismo manifiesto corre en distintos proveedores |
| **Escalabilidad** | Arranque rápido y bajo consumo por instancia | Escalado automático de réplicas según demanda |
| **Disponibilidad** | Reinicio del contenedor ante fallo del proceso | Reprogramación en otro nodo, sondas de salud, despliegues sin interrupción |
| **Administración de recursos** | Límites de CPU y memoria por contenedor | Planificación en el clúster, cuotas, prioridades |

Cada afirmación del informe sobre estas capacidades debe quedar **anclada a la problemática
concreta de la empresa elegida**. La rúbrica evalúa la aplicación al caso, no la
descripción genérica de las tecnologías.

## Bibliografía de la actividad

### Revisión básica

- Beltrán-López, C. E. (2025). Cloud computing as an Industry 5.0 enabling technology.
  *Revista Ingeniería e Investigación, 45*(2), 1–10.
- Dziak, M. (2022). Cloud computing. *Cloud Computing-ELL*, 1–4.
- Mamani-Rodríguez, Z., et al. (2020). Arquitectura basada en microservicios y DevOps para
  una ingeniería de software continua. *Industrial Data, 23*(2), 141–149.

### Revisión complementaria

- Guzmán-Valle, E. (2021). *Computación en la nube o Cloud Computing* [Monografía].
  Universidad Nacional de Educación.
- Hernández-Quintero, N. L., y Flórez-Fuente, A. S. (2014). Computación en la nube.
  *Revista Mundo FESC*, (8), 46–51.
- Kim, W. (2009). Cloud computing: Today and tomorrow. *Journal of Object Technology, 8*(1),
  65–72.
- Mamani-Rodríguez, Z., et al. (2020). Arquitectura basada en microservicios y DevOps para
  una ingeniería de software continua. *Industrial Data, 23*(2), 141–149.

## Autocontrol antes de entregar

- [ ] ¿El caso tiene un problema de despliegue, escalabilidad o administración claramente formulado?
- [ ] ¿El análisis distingue Docker de Kubernetes y explica cómo se complementan?
- [ ] ¿Se tratan los cuatro aspectos: portabilidad, escalabilidad, disponibilidad y administración de recursos?
- [ ] ¿La aplicación al caso es específica, no genérica?
- [ ] ¿Hay mínimo tres conclusiones por integrante?
- [ ] ¿Están portada, introducción, desarrollo, conclusiones, referencias, anexos y bitácora?
- [ ] ¿Todas las referencias están citadas en el texto?
- [ ] ¿El caso elegido sirve para las Actividades 4 y 6?
