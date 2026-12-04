# Laboratorio 02 — Despliegue y orquestación en Kubernetes

**Semana 4 · Unidad 1 · RAE 1 · 3 h en clase + 4 h de trabajo independiente**

## Propósito

Llevar al clúster el mismo servicio que se contenedorizó en el Laboratorio 01 y comprobar
con datos propios las dos afirmaciones centrales de la Semana 3:

1. Un orquestador **no ejecuta órdenes: sostiene un estado declarado.**
2. Un Service **reparte el tráfico entre las réplicas**, y con ello el problema del estado
   conversacional reaparece —ahora a través de un repartidor real, no simulado a mano.

> **Continuidad.** No se construye nada nuevo: se reutiliza la imagen
> `servicio-catalogo:1.0` del Laboratorio 01. Si no la tiene, vuelva a construirla antes
> de empezar.

## Resultados esperados

Al terminar usted habrá:

- [ ] Levantado un clúster local de un solo nodo.
- [ ] Cargado su imagen en el clúster sin usar un registro remoto.
- [ ] Desplegado el servicio con un **Deployment** de 3 réplicas y un **Service**.
- [ ] Comprobado el **bucle de estado deseado**: borrar un pod y ver que reaparece.
- [ ] Escalado a 5 réplicas y vuelto a 3 con un solo comando.
- [ ] Observado la **fragmentación del contador** a través del Service.
- [ ] Redactado la conclusión que compara ambos laboratorios.

## Archivos

Están en [`laboratorio-02/`](laboratorio-02/):

| Archivo | Contenido |
|---|---|
| `deployment.yaml` | Deployment de 3 réplicas, con sondas y límites de recursos |
| `service.yaml` | Service de tipo NodePort, punto de entrada único |
| `desplegar.sh` · `desplegar.ps1` | Atajo: carga la imagen y aplica los manifiestos |

---

## Paso 0 — Preparar el clúster

No hace falta nube: un clúster de un nodo en su propia máquina basta.

**Opción A · Docker Desktop** (la más simple si ya lo tiene). Settings → Kubernetes →
*Enable Kubernetes* → Apply & Restart. Espere a que el indicador quede en verde.

**Opción B · minikube**

```bash
minikube start --driver=docker
```

Compruebe, con cualquiera de las dos:

```bash
kubectl get nodes
```

Debe aparecer un nodo en estado `Ready`. Si el comando no existe, falta instalar `kubectl`.

---

## Paso 1 — Cargar la imagen en el clúster

Este paso sorprende y conviene entenderlo: **el clúster no ve las imágenes de su Docker
local**. Son dos almacenes distintos. Como no vamos a publicar en un registro remoto, hay
que inyectarla.

Con **minikube**:

```bash
minikube image load servicio-catalogo:1.0
```

Con **Docker Desktop** no hace falta: comparte el almacén de imágenes con el clúster.

> **Si omite este paso**, los pods se quedarán en `ErrImagePull` o `ImagePullBackOff`:
> Kubernetes intentará descargar `servicio-catalogo:1.0` de Docker Hub, donde no existe.
> Por eso el manifiesto lleva `imagePullPolicy: IfNotPresent`, que significa «usa la que ya
> está en el nodo y no intentes descargarla».

---

## Paso 2 — Leer el Deployment antes de aplicarlo

Abra [`laboratorio-02/deployment.yaml`](laboratorio-02/deployment.yaml). Cuatro bloques
merecen atención.

**El estado deseado.**

```yaml
replicas: 3
```

No significa «crea tres pods». Significa **«mantén tres pods»**. Es una afirmación sobre
cómo debe ser el mundo, no una orden puntual. El paso 4 lo demuestra.

**La identidad de cada copia.**

```yaml
- name: INSTANCIA
  valueFrom:
    fieldRef:
      fieldPath: metadata.name
```

En el Laboratorio 01 dábamos el nombre a mano con `-e INSTANCIA=catalogo-1`. Aquí cada pod
toma el suyo del propio clúster. La imagen no cambió: sigue leyendo una variable de entorno.

**Las sondas.**

```yaml
readinessProbe:   # ¿puede recibir tráfico ya?
livenessProbe:    # ¿sigue vivo? si no, reinícialo
```

Son la forma en que el clúster sabe si un contenedor está sano. Sin ellas, Kubernetes solo
sabe si el proceso existe, no si responde.

**Los límites.**

```yaml
resources:
  requests: { cpu: "50m", memory: "64Mi" }
  limits:   { cpu: "200m", memory: "128Mi" }
```

`requests` es lo que el planificador reserva; `limits` es el tope que no puede pasar.
Declararlos es parte de la gestión responsable de recursos que evalúa el RAE 3.

---

## Paso 3 — Desplegar

```bash
kubectl apply -f deployment.yaml -f service.yaml
```

```bash
kubectl get pods -l app=catalogo
```

Espere a que las tres columnas `READY` muestren `1/1`.

```bash
kubectl get service catalogo
```

> **`apply` es declarativo.** No dice «crea esto»: dice «que el clúster se parezca a este
> archivo». Ejecutarlo dos veces no duplica nada; la segunda vez responde `unchanged`.

---

## Paso 4 — El experimento: el bucle de estado deseado

Anote los nombres de los tres pods:

```bash
kubectl get pods -l app=catalogo
```

Borre uno cualquiera, copiando su nombre:

```bash
kubectl delete pod catalogo-XXXXXXXXX-XXXXX
```

Vuelva a mirar inmediatamente:

```bash
kubectl get pods -l app=catalogo
```

**Siguen siendo tres.** Uno tiene un nombre nuevo.

Nadie lo recreó: el Deployment detectó que el estado real (2) ya no coincidía con el
declarado (3) y corrigió la diferencia. Eso es un **bucle de control**, y es lo que
distingue a un orquestador de un script de arranque.

> **Lo que NO ocurrió:** el pod no se «movió» ni se «recuperó». Se creó uno nuevo desde la
> misma imagen. Todo lo que el pod borrado tuviera en memoria se perdió.

### 4.1 · Escalar

```bash
kubectl scale deployment catalogo --replicas=5
```

```bash
kubectl get pods -l app=catalogo
```

Y de vuelta:

```bash
kubectl scale deployment catalogo --replicas=3
```

Un solo comando, en ambos sentidos. Esto es la **elasticidad** de la Semana 1, ya no en
teoría.

---

## Paso 5 — El contador, otra vez

Ahora las peticiones pasan por un repartidor real. En el Laboratorio 01 dirigíamos cada
petición a mano, a tres puertos distintos; aquí hay **una sola dirección**.

Abra el acceso al Service:

```bash
kubectl port-forward service/catalogo 8000:8000
```

En otra terminal, consulte varias veces seguidas:

```bash
curl http://localhost:8000/health
```

```bash
curl http://localhost:8000/health
```

```bash
curl http://localhost:8000/health
```

Observe el campo `instancia`: cambia. Cada petición la atiende un pod distinto, y usted no
eligió cuál.

Ahora repita el experimento del Laboratorio 01, enviando tres incrementos:

```bash
curl -X POST http://localhost:8000/api/visitas
```

```bash
curl -X POST http://localhost:8000/api/visitas
```

```bash
curl -X POST http://localhost:8000/api/visitas
```

Y consulte el total varias veces:

```bash
curl http://localhost:8000/api/visitas
```

**El número que recibe cambia según el pod que responda.** El mismo defecto del Laboratorio
01, ahora a través de un balanceador de verdad y sin que usted haya hecho nada a mano.

> **La conclusión de las dos semanas juntas:** Kubernetes resuelve la disponibilidad, el
> reparto y el escalado. **No resuelve el diseño de la aplicación.** Un servicio que guarda
> estado conversacional en memoria sigue roto en un clúster, y lo está de forma más difícil
> de diagnosticar, porque ahora el reparto es invisible.

---

## Paso 6 — Limpieza

```bash
kubectl delete -f deployment.yaml -f service.yaml
```

Con minikube, si no va a seguir:

```bash
minikube stop
```

---

## Paso 7 — Análisis

Responda por escrito. Estas respuestas alimentan la **Actividad 2**, que pide analizar
Docker y Kubernetes y explicar cómo se complementan.

1. En el paso 4 borró un pod y reapareció otro. Explique el mecanismo en términos de
   **estado real**, **estado declarado** y **bucle de control**.

2. ¿Por qué el pod nuevo tiene un nombre distinto? ¿Qué implica eso para los datos que el
   pod borrado tuviera en memoria?

3. Compare `docker run` con `kubectl apply`: ¿cuál es imperativo y cuál declarativo, y qué
   consecuencia práctica tiene la diferencia cuando una máquina del clúster se apaga?

4. En el paso 5, el contador devuelve valores distintos según la petición. Esto ya ocurría
   en el Laboratorio 01. **¿Qué cambió y qué no cambió** al pasar a Kubernetes?

5. Proponga dos formas concretas de arreglar el contador para que las tres réplicas
   informen el mismo total. Indique qué introduce cada una en la arquitectura.

6. `requests` y `limits` están declarados en el manifiesto. ¿Qué pasaría si se omitieran, y
   qué relación tiene eso con el uso responsable de recursos que evalúa el RAE 3?

**Conclusión (un párrafo).** A partir de los dos laboratorios, argumente qué aporta Docker,
qué aporta Kubernetes y por qué ninguno de los dos sustituye a un buen diseño de la
aplicación.

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `ErrImagePull` / `ImagePullBackOff` | El clúster no tiene la imagen: busca en Docker Hub, donde no existe. | Paso 1: `minikube image load servicio-catalogo:1.0`. Compruebe que el manifiesto lleva `imagePullPolicy: IfNotPresent`. |
| Los pods quedan en `Pending` | El nodo no tiene recursos para las `requests` declaradas. | `kubectl describe pod <nombre>` y leer *Events*. Baje las `requests` o dé más memoria al clúster. |
| `CrashLoopBackOff` | El contenedor arranca y muere. | `kubectl logs <nombre>` para ver el error de la aplicación. |
| `0/1 Running` que nunca llega a `1/1` | La `readinessProbe` falla: el servicio no responde en `/health`. | `kubectl describe pod <nombre>`; compruebe que el puerto del manifiesto coincide con el de la aplicación. |
| `connection refused` en el `port-forward` | El `port-forward` se cerró o el Service no tiene endpoints. | Déjelo corriendo en su terminal. Compruebe con `kubectl get endpoints catalogo` que lista las IP de los pods. |
| `The connection to the server ... was refused` | El clúster no está arrancado. | `minikube start`, o habilitar Kubernetes en Docker Desktop. |

## Comandos de referencia

| Acción | Comando |
|---|---|
| Ver pods con detalle | `kubectl get pods -o wide` |
| Ver por qué un pod no arranca | `kubectl describe pod <nombre>` |
| Ver los registros | `kubectl logs <nombre>` |
| Seguir los registros | `kubectl logs -f <nombre>` |
| Abrir una shell en un pod | `kubectl exec -it <nombre> -- /bin/bash` |
| Ver el estado declarado | `kubectl get deployment catalogo -o yaml` |
| Ver a qué pods apunta un Service | `kubectl get endpoints catalogo` |
| Borrar todo lo del laboratorio | `kubectl delete -f deployment.yaml -f service.yaml` |

---

| ← | Semana 4 | → |
|---|---|---|
| [Guía de la semana](README.md) | **Laboratorio 02** | [Actividad 2](../../actividades/actividad-2-tarea-1.md) |
