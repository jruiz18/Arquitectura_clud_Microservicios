# Laboratorio 04 — Construye las cuatro imágenes v2 (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\construir.ps1
# Si Windows se niega:  powershell -ExecutionPolicy Bypass -File .\construir.ps1

$ErrorActionPreference = "Stop"

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta
Write-Host "Carpeta de trabajo: $Carpeta"
Write-Host ""

# --- Arregla extensiones .txt ------------------------------------------------
foreach ($servicio in @("contador", "catalogo", "pedidos", "puerta")) {
    foreach ($par in @(@("Dockerfile.txt","Dockerfile"), @("app.py.txt","app.py"))) {
        $origen = Join-Path $servicio $par[0]
        if (Test-Path $origen) {
            Rename-Item -Path $origen -NewName $par[1] -Force
            Write-Host "  corregido: $origen"
        }
    }
}
if (Test-Path "comun\observabilidad.py.txt") {
    Rename-Item "comun\observabilidad.py.txt" "observabilidad.py" -Force
    Write-Host "  corregido: comun\observabilidad.py"
}
if (Test-Path "puerta\nginx.conf.txt") {
    Rename-Item "puerta\nginx.conf.txt" "nginx.conf" -Force
    Write-Host "  corregido: puerta\nginx.conf"
}

# --- Comprueba que está todo -------------------------------------------------
$Requeridos = @("comun\observabilidad.py",
                "contador\app.py", "contador\Dockerfile",
                "catalogo\app.py", "catalogo\Dockerfile",
                "pedidos\app.py",  "pedidos\Dockerfile",
                "puerta\nginx.conf", "puerta\Dockerfile")
$Falta = $false
foreach ($archivo in $Requeridos) {
    if (-not (Test-Path $archivo)) { Write-Host "  FALTA: $archivo" -ForegroundColor Red; $Falta = $true }
}
if ($Falta) {
    Write-Host ""
    Write-Host "No se puede construir: faltan archivos." -ForegroundColor Red
    exit 1
}

# --- Construye ---------------------------------------------------------------
# OJO: el contexto es el punto final (esta carpeta), no la carpeta del servicio.
# Los tres servicios copian comun\observabilidad.py, que está fuera de su
# carpeta, y Docker solo puede copiar lo que esté dentro del contexto.
function Construir($Carpeta, $Etiqueta) {
    Write-Host "==> construyendo $Etiqueta" -ForegroundColor Cyan
    docker build -t $Etiqueta -f "$Carpeta/Dockerfile" .
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Falló la construcción de $Etiqueta" -ForegroundColor Red
        exit 1
    }
    Write-Host ""
}

Construir "contador" "servicio-contador:2.0"
Construir "catalogo" "servicio-catalogo:2.0"
Construir "pedidos"  "servicio-pedidos:2.0"
Construir "puerta"   "puerta:2.0"

Write-Host "================================================================"
Write-Host "Imágenes construidas:"
foreach ($img in @("servicio-contador:2.0","servicio-catalogo:2.0","servicio-pedidos:2.0","puerta:2.0")) {
    docker images $img --format "  {{.Repository}}:{{.Tag}}  {{.Size}}"
}
Write-Host ""
Write-Host "Siguiente paso:  .\desplegar.ps1"
