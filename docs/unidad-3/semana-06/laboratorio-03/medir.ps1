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
    Write-Host "  y despues:       kubectl patch deployment metrics-server -n kube-system --type=json --patch-file parche-metrics-server.json"
    exit 1
}

# ------------------------------------------------- 1. muestreo del consumo
# POR QUE SE MIDE MIENTRAS Y NO DESPUES
# metrics-server no observa el consumo instantaneo: recoge muestras del nodo
# cada quince segundos y publica la ultima ventana cerrada. Una version
# anterior de este guion generaba la carga, esperaba a que terminara y medIa
# una sola vez: para entonces la ventana vigente era la de ANTES de la carga,
# asi que la tabla mostraba 1m en todos los servicios y el paso entero
# quedaba sin demostrar. Ahora se muestrea durante la carga y un poco
# despues, y se guarda el PICO de cada pod, que es ademas lo que hay que
# llevar al informe: el nucleo mata un contenedor por un instante de exceso,
# no por una media alta.
$script:Picos = @{}

function Muestrear {
    $Previo = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $Lineas = & kubectl top pods --no-headers 2>&1 |
              Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }
    $ErrorActionPreference = $Previo
    foreach ($L in $Lineas) {
        $C = @(($L -split "\s+") | Where-Object { $_ -ne "" })
        if ($C.Count -lt 3) { continue }
        $Nombre = $C[0]
        $Cpu = 0; $Mem = 0
        [void][int]::TryParse(($C[1] -replace "m$", ""), [ref]$Cpu)
        [void][int]::TryParse(($C[2] -replace "Mi$", ""), [ref]$Mem)
        if (-not $script:Picos.ContainsKey($Nombre)) {
            $script:Picos[$Nombre] = @{ cpu = 0; mem = 0 }
        }
        if ($Cpu -gt $script:Picos[$Nombre].cpu) { $script:Picos[$Nombre].cpu = $Cpu }
        if ($Mem -gt $script:Picos[$Nombre].mem) { $script:Picos[$Nombre].mem = $Mem }
    }
}

if ($Rondas -gt 0) {
    Write-Host "==> generando $Rondas rondas de peticiones y midiendo mientras" -ForegroundColor Cyan
    Write-Host "    (metrics-server refresca cada ~15 s, asi que esto tarda)"
    $guion = @"
i=0
while [ `$i -lt $Rondas ]; do
  curl -s -o /dev/null http://puerta:8080/api/productos
  curl -s -o /dev/null http://puerta:8080/api/visitas
  curl -s -o /dev/null -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
  i=`$((i+1))
done
"@
    $Trabajo = Start-Job -ScriptBlock {
        param($G)
        kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c $G 2>&1 | Out-Null
    } -ArgumentList $guion

    $Limite = (Get-Date).AddMinutes(10)
    while ($Trabajo.State -eq "Running" -and (Get-Date) -lt $Limite) {
        Muestrear
        Write-Host "    ." -NoNewline
        Start-Sleep -Seconds 15
    }
    Receive-Job $Trabajo -ErrorAction SilentlyContinue | Out-Null
    Remove-Job $Trabajo -Force -ErrorAction SilentlyContinue
    Write-Host ""
    Write-Host "    carga terminada; dos muestras mas, porque metrics-server va por detras"
    foreach ($i in 1..2) { Start-Sleep -Seconds 15; Muestrear; Write-Host "    ." -NoNewline }
    Write-Host ""
    Write-Host ""
}
else {
    Muestrear
}

# -------------------------------------------------- 2. consumo real por pod
Write-Host "================================================================"
if ($Rondas -gt 0) {
    Write-Host " CONSUMO REAL   (pico observado durante la carga)"
} else {
    Write-Host " CONSUMO REAL   (una sola muestra, el sistema como este ahora)"
}
Write-Host "================================================================"
Write-Host ""
Write-Host "NAME                          CPU(cores)   MEMORY(bytes)"
foreach ($N in ($script:Picos.Keys | Sort-Object)) {
    Write-Host ("{0,-28}  {1,-11}  {2}" -f $N,
                ("" + $script:Picos[$N].cpu + "m"),
                ("" + $script:Picos[$N].mem + "Mi"))
}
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
