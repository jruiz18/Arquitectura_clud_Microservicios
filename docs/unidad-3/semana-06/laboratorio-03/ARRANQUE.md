# Hoja de arranque — Laboratorio 03

Una página para tener al lado. No sustituye al
[documento del laboratorio](../03-laboratorio-03-comunicacion.md): dice en qué orden
encender las cosas y qué hacer cuando algo se tuerce.

---

## Antes de abrir nada

1. **Docker Desktop corriendo**, y su Kubernetes en **verde**. Si acaba de reiniciar el
   equipo, espere a que lo esté: la mitad de los `connection refused` extraños salen de
   lanzar comandos antes de tiempo.
2. Traer los cambios del repositorio:

```powershell
cd C:\Users\<su-usuario>\docs-git
git pull
cd docs\unidad-3\semana-06\laboratorio-03
```

---

## Ventana 1 — donde trabaja

Lo primero de la sesión, **una vez por ventana**. Sin esto, ningún `.\guion.ps1` arranca:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Comprobar que el clúster es el suyo y que está vacío o con lo del día anterior:

```powershell
kubectl config current-context
kubectl get pods
```

`current-context` debe decir **`docker-desktop`**. Si dice otra cosa, está hablando con otro
clúster y nada de lo que siga tendrá sentido.

### Si las imágenes ya están construidas

```powershell
docker images
```

Deben aparecer las cuatro: `servicio-contador:1.0`, `servicio-catalogo:2.0`,
`servicio-pedidos:2.0`, `puerta:1.0`. Si están, **sáltese el paso 1** y despliegue:

```powershell
.\desplegar.ps1
```

### Si falta alguna

```powershell
.\construir.ps1
.\desplegar.ps1
```

Tarda unos minutos la primera vez. `desplegar.ps1` termina diciendo por dónde se entra.

Antes de seguir, los **siete pods** en `1/1 Running`:

```powershell
kubectl get pods
```

---

## Ventana 2 — el túnel

Docker Desktop en Windows **no publica los NodePort**. Abra una segunda ventana de
PowerShell, déjela ahí y no la cierre:

```powershell
kubectl port-forward service/puerta 30080:8080
```

Debe quedar escribiendo `Forwarding from 127.0.0.1:30080 -> 8080`.

Prueba desde la ventana 1:

```powershell
curl.exe http://localhost:30080/health
```

Esperado: `{"estado":"ok","servicio":"puerta"}`

---

## Las cuatro trampas

| Síntoma | Qué es | Qué hacer |
|---|---|---|
| `.\guion.ps1` responde `UnauthorizedAccess` | No puso la directiva de ejecución en **esta** ventana | El `Set-ExecutionPolicy` de arriba |
| De pronto **todo** devuelve `000` a mitad del laboratorio | El túnel se cortó porque se reemplazó el pod de la puerta. **El sistema sigue bien** | `Ctrl+C` en la ventana 2 y volver a lanzar el `port-forward` |
| `kubectl top` sale vacío justo tras desplegar | `metrics-server` publica ventanas cerradas de 15 s | Esperar un minuto y repetir |
| El contador o los pedidos se comportan raro tras un `set env` | Conviven la versión vieja y la nueva unos segundos | `kubectl get pods -l app=<servicio>` hasta que quede **uno solo** |

**Cómo distinguir «se rompió el sistema» de «se cayó el túnel»**, en una orden:

```powershell
kubectl run probador --rm -i --image=curlimages/curl --restart=Never -- curl -s http://puerta:8080/health
```

Si **esto** responde, el sistema está perfecto y lo único caído es el túnel.

---

## El reparto en dos sesiones

| Sesión | Pasos | Qué queda hecho |
|---|---|---|
| **Semana 6** | 0 – 12 | El sistema distribuido funcionando, integrado y con su contrato |
| **Semana 7** | 13 – 20 | Recursos medidos, autoescalado, seguridad, costos, despliegue y análisis |

Dos avisos de ritmo:

- El **paso 13** instala `metrics-server` la primera vez. Si ya lo instaló en un ensayo
  anterior, sigue ahí y el paso responde de inmediato.
- El **paso 14** tarda: cuatro minutos de carga y hasta ocho de observación del descenso.
  No está trabado. Lance `.\cargar.ps1` y aproveche para explicar la ventana de
  estabilización mientras corre.

---

## Si algo se tuerce y ya no sabe qué viene de dónde

Deja el clúster vacío y vuelve a desplegar desde cero:

```powershell
.\reiniciar.ps1
```

Solo limpiar, sin desplegar:

```powershell
.\reiniciar.ps1 -SoloLimpiar
```

> Después de `reiniciar.ps1`, **el túnel de la ventana 2 está caído**. Vuelva a lanzarlo.

---

## Al terminar

```powershell
kubectl delete -f k8s\
kubectl get pods,services,configmap,secret,hpa
```

Tienen que quedar **solo** el Service `kubernetes` y el ConfigMap `kube-root-ca.crt`, que
son del propio clúster.

Si alguna de las once líneas de borrado falta y aparece un `Error from server (NotFound)` al
final, es que ese objeto ya no estaba. No es un fallo: ver el
[paso 19](../03-laboratorio-03-comunicacion.md#paso-19--limpieza).
