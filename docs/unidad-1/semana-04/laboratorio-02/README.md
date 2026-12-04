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
kubectl port-forward service/catalogo 8000:8000
```

```bash
kubectl delete -f deployment.yaml -f service.yaml
```

## Qué demuestra

| Paso | Qué se observa |
|---|---|
| Borrar un pod | Reaparece otro con nombre distinto: el **bucle de estado deseado** |
| `kubectl scale` | Elasticidad en ambos sentidos con un solo comando |
| Consultar `/health` varias veces | El campo `instancia` cambia: el Service **reparte** |
| Consultar `/api/visitas` | El contador **sigue fragmentado**: Kubernetes no arregla el diseño |
