# Laboratorio 02 — Archivos de trabajo

Manifiestos del [Laboratorio 02](../03-laboratorio-02-kubernetes.md) de la Semana 4.

| Archivo | Descripción |
|---|---|
| `deployment.yaml` | Deployment de 3 réplicas, con sondas de salud y límites de recursos. |
| `service.yaml` | Service de tipo NodePort: un único punto de entrada ante las réplicas. |
| `desplegar.ps1` | Atajo para Windows: comprueba el clúster, carga la imagen y aplica. |
| `desplegar.sh` | Lo mismo para Linux y macOS. |

## Requisito previo

La imagen `servicio-catalogo:1.0` del [Laboratorio 01](../../semana-01/laboratorio-01/).
No se construye nada nuevo aquí: se orquesta lo que ya existe.

## Uso rápido

```bash
.\desplegar.ps1
```

> **Si Windows dice «la ejecución de scripts está deshabilitada en este sistema»**
> (`UnauthorizedAccess`), no le falta ningún permiso: es la directiva de ejecución de
> PowerShell. Escriba esto una vez en esa ventana y vuelva a intentarlo:
>
> ```bash
> Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
> ```
>
> Vale solo para esa ventana; al cerrarla, Windows vuelve a su configuración de siempre.


```bash
bash desplegar.sh
```

## A mano

```bash
kubectl apply -f deployment.yaml -f service.yaml
```

```bash
kubectl get pods -l app=catalogo
```

```bash
curl http://localhost:30080/health
```

```bash
kubectl delete -f deployment.yaml -f service.yaml
```

> ⚠️ **No use `kubectl port-forward` para el paso 5.** Abre un túnel a **un solo pod** y no
> pasa por el repartidor del clúster: siempre respondería el mismo y el experimento no
> mostraría nada. Entre por el NodePort 30080; con minikube, por la dirección que dé
> `minikube service catalogo --url`.

## Qué demuestra

| Paso | Qué se observa |
|---|---|
| Borrar un pod | Reaparece otro con nombre distinto: el **bucle de estado deseado** |
| `kubectl scale` | Elasticidad en ambos sentidos con un solo comando |
| Consultar `/health` varias veces por el NodePort | El campo `instancia` cambia: el Service **reparte** |
| Consultar `/api/visitas` | El contador **sigue fragmentado**: Kubernetes no arregla el diseño |
