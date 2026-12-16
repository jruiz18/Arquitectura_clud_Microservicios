# Recursos — Semana 7

**Observabilidad, elasticidad y uso responsable de recursos**

---

## Lecturas obligatorias

| # | Referencia | Qué aporta | Extensión |
|---|---|---|---|
| 1 | Beyer, B. *et al.* (2016). *Site Reliability Engineering*, cap. 6: «Monitoring Distributed Systems». <https://sre.google/sre-book/monitoring-distributed-systems/> | Las cuatro señales de oro y por qué una alarma por síntoma vale más que diez por causa | ~20 pág. |
| 2 | Kubernetes. *Managing Resources for Containers*. <https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/> | `requests` frente a `limits`, y qué pasa al superar cada uno | Documentación |
| 3 | Kubernetes. *Horizontal Pod Autoscaling*. <https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/> | El algoritmo del HPA y el campo `behavior` | Documentación |
| 4 | Prometheus. *Metric and Label Naming*. <https://prometheus.io/docs/practices/naming/> | Convenciones de nombres y el límite de la cardinalidad | ~4 pág. |

> Las cuatro se leen antes de la clase. La primera es la que más cambia la forma de pensar: su
> tesis es que conviene alarmar sobre **síntomas** («los usuarios ven errores») y no sobre
> **causas** («la CPU está al 90 %»), porque las causas posibles son infinitas y los síntomas,
> pocos.

---

## La bibliografía que se cita en la Actividad 6

Las cuatro lecturas de arriba son técnicas y preparan la sesión. **No son las que el informe
tiene que citar.** Para eso está la bibliografía que el PAC designa para la Unidad 3, anotada
en [`../semana-06/04-recursos.md`](../semana-06/04-recursos.md#bibliografía-de-la-unidad-3-que-designa-el-pac).

Cada fuente alimenta un apartado distinto del informe:

| Apartado del informe | Fuente del PAC que lo respalda |
|---|---|
| Descripción de la aplicación y justificación | Santos-Sakurada (2025), pp. 7–9 |
| Arquitectura y comunicación entre servicios | Mamani-Rodríguez *et al.* (2020) |
| Implementación, integración y despliegue | Ortega-Leonato (2024), pp. 7–58 |
| Pruebas de funcionamiento y evidencias | Giraldo-Mejia *et al.* (2025) |
| Contexto de industria y vocabulario | Pragma S.A. (2023) · Smart Data (2024, 2025) |

> **Un informe sin esas referencias pierde puntos aunque el sistema funcione.** La rúbrica
> evalúa la fundamentación, no solo la ejecución; y al revés, citarlas sin que respalden
> ninguna afirmación concreta se nota igual. Formato en la
> [plantilla APA](../../recursos/plantillas/plantilla-informe-apa.md).

---

## Lecturas complementarias

| Referencia | Para quién |
|---|---|
| Majors, C., Fong-Jones, L. y Miranda, G. (2022). *Observability Engineering*. O'Reilly | Quien quiera la distinción entre monitoreo y observabilidad desarrollada en profundidad |
| Nygard, M. (2018). *Release It!* (2.ª ed.), capítulo sobre transparencia | Quien venga del Laboratorio 03 y quiera cerrar el círculo: el mismo autor del circuit breaker |
| Prometheus. *Histograms and Summaries*. <https://prometheus.io/docs/practices/histograms/> | Quien quiera implementar percentiles de verdad, no medias |
| OpenTelemetry. *Observability Primer*. <https://opentelemetry.io/docs/concepts/observability-primer/> | Quien quiera el estándar actual de instrumentación, independiente de proveedor |
| Kubernetes. *Pod Security Standards*. <https://kubernetes.io/docs/concepts/security/pod-security-standards/> | Quien quiera saber de dónde vienen las restricciones del paso 9 |
| Kubernetes. *Vertical Pod Autoscaler*. <https://github.com/kubernetes/autoscaler/tree/master/vertical-pod-autoscaler> | Quien tenga un servicio que no se puede paralelizar |
| Google Cloud. *Kubernetes cost optimization*. <https://cloud.google.com/architecture/best-practices-for-running-cost-effective-kubernetes-applications-on-gke> | Quien vaya a defender un presupuesto |
| Green Software Foundation. *Software Carbon Intensity*. <https://sci.greensoftware.foundation/> | Quien quiera la dimensión ambiental con método de cálculo |

---

## Documentación técnica de consulta

| Tema | Enlace |
|---|---|
| Formato de texto de Prometheus | <https://prometheus.io/docs/instrumenting/exposition_formats/> |
| `metrics-server` | <https://github.com/kubernetes-sigs/metrics-server> |
| Secrets de Kubernetes, con la advertencia sobre el cifrado | <https://kubernetes.io/docs/concepts/configuration/secret/> |
| Cifrado de Secrets en reposo | <https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/> |
| `securityContext` de un pod | <https://kubernetes.io/docs/tasks/configure-pod-container/security-context/> |
| Service de tipo `LoadBalancer` | <https://kubernetes.io/docs/concepts/services-networking/service/#loadbalancer> |
| Registro de nginx | <https://nginx.org/en/docs/http/ngx_http_log_module.html> |
| `stub_status` de nginx | <https://nginx.org/en/docs/http/ngx_http_stub_status_module.html> |
| Imagen nginx sin privilegios | <https://github.com/nginxinc/docker-nginx-unprivileged> |
| `prometheus_client` para Python | <https://github.com/prometheus/client_python> |

---

## Herramientas

### Imprescindibles (ya instaladas desde la Semana 2)

| Herramienta | Comprobación |
|---|---|
| Docker | `docker --version` |
| `kubectl` | `kubectl version --client` |
| Clúster local | `kubectl get nodes` |

### Imprescindible y nueva esta semana

| Herramienta | Qué habilita | Cómo instalarla |
|---|---|---|
| **`metrics-server`** | `kubectl top` y el HPA. **Sin esto, los pasos 6 y 7 del laboratorio no se pueden hacer** | Con minikube: `minikube addons enable metrics-server`. Con kind o Docker Desktop: paso 0.3 del laboratorio |

### Opcionales, pero cómodas

| Herramienta | Para qué | Cómo |
|---|---|---|
| **`jq`** | Consultar el registro JSON sin escribir Python | Windows: `winget install jqlang.jq`. macOS: `brew install jq`. Linux: `sudo apt install jq` |
| **`kubectl-view-utilization`** | Ver de un golpe reservado frente a usado en todo el clúster | <https://github.com/etopeter/kubectl-view-utilization> |
| **Lens** o **k9s** | Interfaz para el clúster, en lugar de comandos | <https://k8slens.dev/> · <https://k9scli.io/> |

> Ninguna de las opcionales es necesaria. El laboratorio da la alternativa en Python y
> PowerShell para cada caso en que `jq` ayudaría.

---

## Material propio del módulo

| Recurso | Dónde |
|---|---|
| Bloque conceptual de la semana | [`01-observabilidad-y-recursos.md`](01-observabilidad-y-recursos.md) |
| Laboratorio de la semana (pasos 13 a 20) | [`../semana-06/03-laboratorio-03-comunicacion.md`](../semana-06/03-laboratorio-03-comunicacion.md#paso-13--medir-el-consumo-real-y-ajustar-los-recursos) |
| Código y manifiestos | [`../semana-06/laboratorio-03/`](../semana-06/laboratorio-03/) |
| Manifiesto del autoescalado, comentado | [`../semana-06/laboratorio-03/k8s/05-autoescalado.yaml`](../semana-06/laboratorio-03/k8s/05-autoescalado.yaml) |
| Plantilla de estimación de costos | [`../semana-06/laboratorio-03/costos.md`](../semana-06/laboratorio-03/costos.md) |
| Herramienta de medición | [`../semana-06/laboratorio-03/medir.sh`](../semana-06/laboratorio-03/medir.sh) |
| Glosario del módulo | [`../../recursos/glosario.md`](../../recursos/glosario.md) |
| Ficha de la Actividad 6 | [`../../actividades/actividad-6-tarea-3.md`](../../actividades/actividad-6-tarea-3.md) |

---

## Lo que esta semana deja fuera, a propósito

Conviene saber qué no se cubre, para no confundir el alcance del laboratorio con el alcance del
tema.

| Tema | Por qué queda fuera | Dónde seguir |
|---|---|---|
| **Instrumentar `/metrics` y montar Prometheus y Grafana** | Son varias horas de código e instalación que no añaden nada a lo que exige la Actividad 6, y el consumo se mide igual con `kubectl top`. El concepto se estudia en la sección 5 del bloque conceptual porque es el vocabulario del oficio | `prometheus_client` y `kube-prometheus-stack` con Helm |
| **Histogramas y percentiles reales** | Implementarlos a mano no aporta; la biblioteca lo hace bien | `prometheus_client`, clase `Histogram` |
| **Rastreo con herramienta** (Jaeger, Zipkin) | El mecanismo se entiende con el identificador de correlación y las restas, que es lo que se practica | OpenTelemetry y Jaeger |
| **Alarmas y guardias** (*on-call*) | Es un tema organizativo tanto como técnico, y requiere un sistema en producción | Alertmanager; *SRE Book*, caps. 11 y 31 |
| **SLI, SLO y presupuesto de error** | Merece una sesión propia; sin datos históricos de producción, el ejercicio sería ficticio | *SRE Book*, cap. 4 |
| **Políticas de red** (`NetworkPolicy`) | El aislamiento se consigue aquí con `ClusterIP`; las políticas de red son el siguiente nivel | Pod Security Standards y `NetworkPolicy` |
| **Autenticación y autorización de verdad** | El token del paso 15 ilustra el mecanismo; OAuth 2.0 y OIDC son un módulo aparte | — |
| **Cifrado de Secrets en reposo** | Es configuración del administrador del clúster, no del equipo de desarrollo | *Encrypting Secret Data at Rest* |
| **CI/CD** | Se menciona en el Cuestionario 3, pero construir una canalización completa excede las 4 h | GitHub Actions, Argo CD |
| **Service mesh** (Istio, Linkerd) | Resuelve en infraestructura lo que aquí se resolvió en código, y conviene haber visto primero el código | Linkerd, por ser el más simple |

> **La última fila merece una nota.** Un service mesh da reintentos, tiempos de espera,
> circuit breaker, métricas y rastreo **sin tocar el código de la aplicación**. Es el camino
> que sigue la industria. Pero quien no haya escrito antes un reintento a mano no entiende qué
> le está dando el mesh, ni qué ocurre cuando se configura mal. El Laboratorio 03
> construye a mano lo que un mesh automatiza, y ese orden es a propósito.

---

| ← | Semana 7 | → |
|---|---|---|
| [Laboratorio 03, paso 13](../semana-06/03-laboratorio-03-comunicacion.md#paso-13--medir-el-consumo-real-y-ajustar-los-recursos) | **Recursos** | [Semana 8 — Cierre](../../cierre/semana-08/README.md) |
