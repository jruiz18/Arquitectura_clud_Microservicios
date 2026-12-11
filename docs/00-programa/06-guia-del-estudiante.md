# Guía del estudiante

## 1. Cómo está organizado el módulo

Ocho semanas —siete de contenido y una de cierre—, tres unidades y seis actividades calificables. Cada semana tiene su propia
carpeta con cinco piezas:

| Archivo | Para qué sirve |
|---|---|
| `README.md` | Guía de la semana: objetivos, agenda de la sesión y qué hacer en el trabajo independiente. |
| `01-…` | Contenido teórico de la semana. Es el material de estudio principal. |
| `02-guion-de-clase.md` | Secuencia de la sesión presencial o sincrónica, con tiempos. |
| `03-laboratorio-…` | Tutorial práctico paso a paso. |
| `04-recursos.md` | Lecturas obligatorias y complementarias de la semana. |

## 2. Qué necesita tener listo

Antes de la Semana 3 debe tener funcionando:

| Herramienta | Para qué | Verificación |
|---|---|---|
| **Git** | Control de versiones y entrega de código | `git --version` |
| **Docker Desktop** o **Docker Engine + Compose** | Contenerización (Unidad 1 y 3) | `docker run hello-world` |
| **Editor de código** (VS Code recomendado) | Desarrollo | — |
| **Cliente HTTP** (curl, Postman o Insomnia) | Pruebas de APIs (Unidad 3) | `curl --version` |
| **kubectl + minikube / kind / Docker Desktop K8s** | Orquestación (Semanas 3, 4, 6 y 7) | `kubectl version --client` |
| **Cuenta en una nube de práctica** | Despliegue (Actividad 6) | Capa gratuita de AWS, Azure o GCP |

La [Semana 1](../unidad-1/semana-01/README.md) incluye el laboratorio de preparación del
entorno. No lo deje para la Semana 3.

> **Sobre costos.** Trabaje siempre en la capa gratuita y **apague o elimine los recursos
> al terminar cada sesión**. El uso responsable de la infraestructura no es solo una
> recomendación administrativa: es un criterio evaluado en el RAE 3 y en la Actividad 6.

## 3. Trabajo en equipo

- Los equipos son de **2 a 3 estudiantes**, de conformación libre, y se mantienen desde la
  Actividad 2 hasta la Actividad 6.
- El **caso empresarial** (real o ficticio) se elige en la Actividad 2 y **no se cambia**:
  la Actividad 4 lo analiza y la Actividad 6 lo implementa.
- Aunque el trabajo sea colaborativo, **cada integrante sube el archivo** al aula por el
  enlace de la actividad.
- Las **conclusiones son individuales**: cada integrante aporta su propia reflexión. En la
  Actividad 2 se exige un mínimo de tres conclusiones por integrante.

## 4. Normas de entrega

Todo informe de las Actividades 2, 4 y 6 debe presentar esta estructura:

1. **Portada** — datos de cada estudiante, información institucional, del curso y de la actividad.
2. **Introducción** — presentación del caso o del propósito y descripción de la estructura del trabajo.
3. **Desarrollo** — tratamiento exhaustivo de los elementos que pide el enunciado.
4. **Conclusiones** — reflexión individual de cada integrante.
5. **Referencias** — Normas APA, versión actual. *Solo fuentes efectivamente citadas en el texto.*
6. **Anexos** — evidencias, gráficos, tablas.
7. **Bitácora de uso responsable de IA** — dentro de los anexos.

Formato: **Word o PDF**. La Actividad 6 entrega además **código fuente, archivos de
configuración e instrucciones de reproducción**.

Use la [plantilla de informe](../recursos/plantillas/plantilla-informe-apa.md).

## 5. Uso responsable de inteligencia artificial

El uso de herramientas de IA está permitido y debe declararse. Si las usa, incluya una
bitácora con, para cada uso:

| Campo | Contenido |
|---|---|
| Herramienta empleada | Nombre y versión |
| Prompt proporcionado | Texto literal de la instrucción |
| Respuesta obtenida | Síntesis o fragmento relevante |
| Ajustes realizados | Qué modificó usted sobre la salida |
| Forma de validación | Cómo verificó que lo generado es correcto |

**Si no usó IA, indíquelo explícitamente en una línea dentro del informe.**

El uso de IA **no sustituye** el análisis propio, la citación de fuentes ni la
responsabilidad académica. Una afirmación técnica generada por IA y no verificada que
resulte errónea se evalúa como error del autor.

Use la [plantilla de bitácora](../recursos/plantillas/plantilla-bitacora-ia.md).

## 6. Criterios de redacción técnica

El PAC es explícito en este punto y la rúbrica lo recoge:

> El lenguaje debe ser claro, académico, prudente y proporcional, acorde al campo
> disciplinar, **sin exagerar, minimizar ni afirmar asuntos que no estén sustentados**.

En términos prácticos:

| Evite | Prefiera |
|---|---|
| «Kubernetes resuelve todos los problemas de escalabilidad.» | «Kubernetes permite escalar réplicas de forma automática según métricas de uso, lo que atiende el requerimiento de picos de carga descrito en el caso.» |
| «Es la mejor arquitectura.» | «Es la alternativa con mejor puntuación en la matriz comparativa, por su comportamiento frente a los criterios de disponibilidad y costo.» |
| Afirmaciones sin fuente | Afirmaciones con cita APA o con evidencia propia (captura, medición, prueba) |

## 7. Autocontrol antes de entregar

- [ ] ¿El trabajo responde al **RAE de la actividad** y a sus saberes?
- [ ] ¿Están **todos los apartados** de la estructura exigida?
- [ ] ¿Las evidencias **respaldan el problema formulado**?
- [ ] ¿La alternativa propuesta **responde a esa misma necesidad**?
- [ ] ¿Las citas y referencias siguen **APA** y no hay referencias sin citar?
- [ ] ¿Está la **bitácora de IA** (o la declaración de no uso)?
- [ ] ¿Contrastó el trabajo contra la **rúbrica** de la actividad?
