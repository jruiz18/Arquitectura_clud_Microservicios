# Laboratorio 03 — Deja el clúster como estaba y vuelve a desplegar
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\reiniciar.ps1              borra todo y despliega de nuevo
#       .\reiniciar.ps1 -SoloLimpiar borra todo y se detiene ahí
#
# Si Windows se niega a ejecutarlo:
#     powershell -ExecutionPolicy Bypass -File .\reiniciar.ps1
#
# Para qué sirve: después de varios intentos el clúster acumula objetos de
# todos ellos —un HorizontalPodAutoscaler del paso 14, un Secret vacío de una
# prueba del paso 15, un Service del Laboratorio 02 ocupando el puerto 30080—
# y los síntomas se mezclan. Esto devuelve el punto de partida del paso 2.
#
# Lo que NO borra: las imágenes de Docker (reconstruirlas tarda minutos y no
# hace falta) ni metrics-server, que es infraestructura del clúster, no del
# laboratorio. Para rehacer también las imágenes: .\construir.ps1

param([switch]$SoloLimpiar)

$ErrorActionPreference = "Stop"

# Ver la nota de desplegar.ps1: con $ErrorActionPreference = "Stop", la salida
# de errores de un programa externo se vuelve mortal aunque se redirija. Aquí
# importa el doble, porque borrar algo que no existe ES el caso normal.
function Borrar {
    param([string]$Que)
    $Previo = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    # Las partes se separan ANTES: en la línea de una llamada, PowerShell no
    # evalúa de forma fiable una llamada a un método, la pasaría como texto.
    $Partes = $Que.Split(" ")
    $Salida = & kubectl delete @Partes --ignore-not-found 2>&1 | Out-String
    $ErrorActionPreference = $Previo
    $Salida = $Salida.Trim()
    if ($Salida) { Write-Host "  $Salida" } else { Write-Host "  (no estaba) $Que" }
}

# Cuántos pods quedan vivos. Parece trivial y no lo es: cuando no queda
# ninguno, "kubectl get pods" NO imprime una lista vacía, escribe "No resources
# found in default namespace." en su salida de ERRORES. Con
# $ErrorActionPreference = "Stop", esa línea aborta el guion en cuanto la
# limpieza funciona —es decir, justo cuando todo va bien—. Por eso se relaja la
# preferencia mientras dura la llamada y se descartan los registros de error,
# que en PowerShell llegan por la tubería como objetos de un tipo distinto al
# de las líneas de texto normales.
function ContarPods {
    $Previo = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $Lineas = & kubectl get pods --no-headers 2>&1 |
              Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }
    $ErrorActionPreference = $Previo
    return ($Lineas | Measure-Object).Count
}

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta
Write-Host "Carpeta de trabajo: $Carpeta"
Write-Host ""

Write-Host "=== 1. Se retira el autoescalado (paso 14) ===" -ForegroundColor Cyan
Borrar "hpa catalogo"

Write-Host ""
Write-Host "=== 2. Se retiran los cuatro servicios ===" -ForegroundColor Cyan
foreach ($d in @("puerta", "pedidos", "catalogo", "contador")) {
    Borrar "deployment $d"
    Borrar "service $d"
}

Write-Host ""
Write-Host "=== 3. Se retiran la configuracion y las credenciales ===" -ForegroundColor Cyan
# El Secret se borra SIEMPRE, no solo si cambió: una prueba del paso 15.3 pudo
# dejar uno con el token vacío, y ese caso es invisible hasta que algo
# responde 503 sin motivo aparente.
Borrar "configmap ajustes"
Borrar "secret credenciales"

Write-Host ""
Write-Host "=== 4. Restos del Laboratorio 02 ===" -ForegroundColor Cyan
# Aquel laboratorio dejaba un Service llamado 'catalogo' con el mismo NodePort
# 30080. Si sigue ahí, el Service de la puerta no se puede crear y el error
# que aparece habla de un puerto ya asignado, no del Laboratorio 02.
Borrar "deployment servicio-catalogo"
Borrar "service servicio-catalogo"

Write-Host ""
Write-Host "Esperando a que desaparezcan los pods..." -ForegroundColor Yellow
$Limite = (Get-Date).AddSeconds(90)
while ((Get-Date) -lt $Limite) {
    $Vivos = ContarPods
    if ($Vivos -eq 0) { break }
    Write-Host "  quedan $Vivos"
    Start-Sleep -Seconds 5
}

# No se usa "kubectl get pods" a secas para el resumen: con el clúster vacío
# escribiría su "No resources found" en rojo, y un mensaje rojo al final de una
# limpieza que salió bien es una forma segura de confundir a quien lo lee.
$Quedan = ContarPods
if ($Quedan -eq 0) {
    Write-Host ""
    Write-Host "Clúster limpio: no queda ningún pod." -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "AVISO: todavía quedan $Quedan pods tras 90 segundos." -ForegroundColor Yellow
    kubectl get pods
    Write-Host "Mírelos con: kubectl describe pod <nombre>" -ForegroundColor Yellow
}

if ($SoloLimpiar) {
    Write-Host "Para volver a desplegar: .\desplegar.ps1"
    exit 0
}

Write-Host ""
Write-Host "=== 5. Despliegue nuevo ===" -ForegroundColor Cyan
& "$Carpeta\desplegar.ps1"
