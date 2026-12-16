# Laboratorio 03 — Mide el consumo real frente a lo reservado (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\medir.ps1  [rondas]
#
#   .\medir.ps1        mide el consumo tal como está ahora
#   .\medir.ps1 200    genera 200 rondas de peticiones y después mide
#
# Produce la tabla de consumo que va en el informe de la Actividad 6. No
# inventa nada: todo sale de `kubectl top` y de los manifiestos.
#
# REQUISITO: metrics-server instalado en el clúster. Si `kubectl top pods`
# responde "Metrics API not available", vea el paso 13 del laboratorio.

param([int]$Rondas = 0)

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta

# --- Comprobaciones que PUEDEN fallar, y eso es normal ------------------------
# PowerShell 5.1 convierte en error mortal cualquier cosa que un programa
# externo escriba en su salida de errores cuando $ErrorActionPreference vale
# "Stop", y lo hace AUNQUE la salida se redirija con *> $null. Por eso una
# comprobación tan inocente como "¿existe este Service?" abortaba el guion
# cuando el Service no existía, que es justo el caso que se quería detectar.
# Esta función aísla esas comprobaciones: silencia la salida, relaja la
# preferencia solo mientras dura la llamada y devuelve el código de salida.
function Probar {
    param([scriptblock]$Comando)
    $Previo = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $Comando 2>&1 | Out-Null
    $Codigo = $LASTEXITCODE
    $ErrorActionPreference = $Previo
    return $Codigo
}

if ((Probar { kubectl get deployment catalogo }) -ne 0) {
    Write-Host "El sistema no esta desplegado. Ejecute primero:  .\desplegar.ps1" -ForegroundColor Red
    exit 1
}

if ((Probar { kubectl top pods }) -ne 0) {
    Write-Host "No hay metricas disponibles. Falta metrics-server." -ForegroundColor Red
    Write-Host "  Docker Desktop:  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
    Write-Host "  y despues:       kubectl patch deployment metrics-server -n kube-system --type=json -p='[{\"op\":\"add\",\"path\":\"/spec/template/spec/containers/0/args/-\",\"value\":\"--kubelet-insecure-tls\"}]'"
    exit 1
}

# ---------------------------------------------------------------- 1. carga
if ($Rondas -gt 0) {
    Write-Host "==> generando $Rondas rondas de peticiones (tarda un poco)" -ForegroundColor Cyan
    $guion = @"
i=0
while [ `$i -lt $Rondas ]; do
  curl -s -o /dev/null http://puerta:8080/api/productos
  curl -s -o /dev/null http://puerta:8080/api/visitas
  curl -s -o /dev/null -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
  i=`$((i+1))
done
"@
    Probar { kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c $guion } | Out-Null
    Write-Host "    hecho"
    Write-Host ""
}

# -------------------------------------------------- 2. consumo real por pod
Write-Host "================================================================"
Write-Host " CONSUMO REAL   (kubectl top pods)"
Write-Host "================================================================"
kubectl top pods
Write-Host ""

# ------------------------------------------------- 3. lo que se reservo
Write-Host "================================================================"
Write-Host " LO RESERVADO   (requests y limits de cada Deployment)"
Write-Host "================================================================"
Write-Host ""
Write-Host "SERVICIO      req.CPU   req.MEM   lim.CPU   lim.MEM"
Write-Host "------------  --------  --------  --------  --------"
foreach ($d in @("contador", "catalogo", "pedidos", "puerta")) {
    $r = kubectl get deployment $d -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu} {.spec.template.spec.containers[0].resources.requests.memory} {.spec.template.spec.containers[0].resources.limits.cpu} {.spec.template.spec.containers[0].resources.limits.memory}'
    $c = $r -split ' '
    Write-Host ("{0,-12}  {1,-8}  {2,-8}  {3,-8}  {4,-8}" -f $d, $c[0], $c[1], $c[2], $c[3])
}
Write-Host ""
Write-Host "================================================================"
Write-Host "QUE HACER CON ESTO"
Write-Host ""
Write-Host "  1. Compare, servicio por servicio, el consumo real con lo reservado."
Write-Host "  2. Anote el PICO de memoria, no el promedio: el nucleo mata por un"
Write-Host "     instante de exceso, no por una media alta."
Write-Host "  3. Ajuste:  requests ~ el pico medido   ·   limits ~ el doble"
Write-Host "  4. Lleve las dos tablas al informe. Son la evidencia del apartado"
Write-Host "     de uso responsable de recursos."
Write-Host ""
Write-Host "  Siguiente paso del laboratorio:  costos.md"
