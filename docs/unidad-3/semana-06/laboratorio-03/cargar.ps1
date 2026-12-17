# Laboratorio 03 — Genera carga sostenida y vigila el autoescalador
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\cargar.ps1                 240 segundos, 6 clientes en paralelo
#       .\cargar.ps1 120 4           120 segundos, 4 clientes
#
# Si Windows se niega a ejecutarlo:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#
# PARA QUE SIRVE Y POR QUE NO VALE medir.ps1
# medir.ps1 lanza un unico cliente que hace peticiones en fila. Eso basta
# para ver cuanto consume cada servicio, pero NO para disparar el
# autoescalador: produce un pico corto, y el HorizontalPodAutoscaler esta
# configurado con stabilizationWindowSeconds: 30, es decir, toma la
# recomendacion MAS BAJA de los ultimos 30 segundos. Un pico de 80% seguido
# de un valle de 26% no le convence, y hace bien: escalar por un instante
# de trafico es como comprar un autobus porque un dia hubo cola.
#
# Este guion mantiene varios clientes a la vez durante el tiempo que se le
# pida, que es lo que produce una MESETA y no un pico.

param([int]$Segundos = 240, [int]$Clientes = 6)

$ErrorActionPreference = "Stop"

function Probar {
    param([scriptblock]$Comando)
    $Previo = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $Comando 2>&1 | Out-Null
    $Codigo = $LASTEXITCODE
    $ErrorActionPreference = $Previo
    return $Codigo
}

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta

if ((Probar { kubectl get service puerta }) -ne 0) {
    Write-Host "El sistema no esta desplegado. Ejecute primero:  .\desplegar.ps1" -ForegroundColor Red
    exit 1
}

# El trafico va contra /api/productos a proposito: es la ruta que atiende el
# catalogo, que es el Deployment que vigila el autoescalador. Mezclar rutas
# repartiria la carga entre tres servicios y diluiria el efecto.
$Guion = @"
fin=`$(( `$(date +%s) + $Segundos ))
i=0
while [ `$i -lt $Clientes ]; do
  ( while [ `$(date +%s) -lt `$fin ]; do curl -s -o /dev/null http://puerta:8080/api/productos; done ) &
  i=`$((i+1))
done
wait
"@

Write-Host "==> $Clientes clientes en paralelo durante $Segundos segundos" -ForegroundColor Cyan
Write-Host "    destino: http://puerta:8080/api/productos (lo que vigila el autoescalador)"
Write-Host ""

$Trabajo = Start-Job -ScriptBlock {
    param($G)
    kubectl run cargador --rm -i --image=curlimages/curl --restart=Never -- sh -c $G 2>&1 | Out-Null
} -ArgumentList $Guion

Write-Host "HORA      TARGETS      MIN  MAX  REPLICAS"
Write-Host "--------  -----------  ---  ---  --------"

$Limite = (Get-Date).AddSeconds($Segundos + 540)
$Previas = ""
$script:FinCarga = $null
while ((Get-Date) -lt $Limite) {
    $Antes = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $Linea = & kubectl get hpa catalogo --no-headers 2>&1 |
             Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } |
             Select-Object -First 1
    $ErrorActionPreference = $Antes

    if ($Linea) {
        $C = @(("$Linea" -split "\s+") | Where-Object { $_ -ne "" })
        # Columnas: NAME REFERENCE TARGETS MINPODS MAXPODS REPLICAS AGE
        # TARGETS puede venir como "cpu: 80%/70%", que son DOS campos.
        $Desp = 0
        if ($C[2] -eq "cpu:") { $Desp = 1 }
        Write-Host ("{0}  {1,-11}  {2,-3}  {3,-3}  {4}" -f (Get-Date -Format "HH:mm:ss"),
                    $C[2 + $Desp], $C[3 + $Desp], $C[4 + $Desp], $C[5 + $Desp])
        $Previas = $C[5 + $Desp]
    }

    Start-Sleep -Seconds 20

    if ($Trabajo.State -ne "Running") {
        # La carga termino. Se sigue mirando 8 minutos mas: la ventana de
        # estabilizacion son 300 s, pero se cuentan desde la ULTIMA lectura
        # alta, no desde aqui. El descenso es la mitad de la leccion.
        if (-not $script:FinCarga) {
            $script:FinCarga = (Get-Date)
            Write-Host "--- carga terminada; se vigila el descenso durante 8 minutos ---" -ForegroundColor Yellow
            Write-Host "    (scaleDown toma la recomendacion MAS ALTA de los ultimos 300 s," -ForegroundColor Yellow
            Write-Host "     contados desde la ultima lectura alta, asi que no baja antes)" -ForegroundColor Yellow
        }
        # 480 y no 330: la ventana de 300 s empieza a contar en la ULTIMA
        # lectura alta, no cuando termina la carga, y ademas el autoescalador
        # revisa cada 15 s. Con 330 el guion dejaba de mirar justo antes de
        # que bajara, y el descenso -que es la mitad de la leccion- no se veia.
        if (((Get-Date) - $script:FinCarga).TotalSeconds -gt 480) { break }
    }
}

Receive-Job $Trabajo -ErrorAction SilentlyContinue | Out-Null
Remove-Job $Trabajo -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Replicas al terminar: $Previas" -ForegroundColor Green
if ($Previas -eq "2") {
    Write-Host "Bajo hasta el minimo: el ciclo completo esta demostrado." -ForegroundColor Green
} else {
    Write-Host "Todavia no ha vuelto al minimo (2). No es un fallo: el descenso es lento"
    Write-Host "a proposito. Vigilelo un rato mas con:  kubectl get hpa catalogo -w"
}
Write-Host "Si nunca paso del 70%, suba los clientes:  .\cargar.ps1 240 12"
Write-Host "Si se fue de golpe al maximo, bajelos:     .\cargar.ps1 240 2"
