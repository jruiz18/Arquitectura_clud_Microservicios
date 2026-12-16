# Laboratorio 03 — Construye las cuatro imágenes (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\construir.ps1
#
# Si Windows se niega a ejecutar el script ("no se puede cargar porque la
# ejecución de scripts está deshabilitada"), ejecútelo así:
#     powershell -ExecutionPolicy Bypass -File .\construir.ps1
#
# Se puede invocar desde cualquier carpeta: el script se sitúa solo.

$ErrorActionPreference = "Stop"

# --- El script se sitúa en su propia carpeta ---------------------------------
$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta
Write-Host "Carpeta de trabajo: $Carpeta"
Write-Host ""

# --- Arregla extensiones .txt ------------------------------------------------
# El Bloc de notas de Windows añade .txt al guardar. Docker entonces no
# encuentra el Dockerfile y falla con "no such file or directory".
foreach ($servicio in @("contador", "catalogo", "pedidos", "puerta")) {
    foreach ($par in @(@("Dockerfile.txt","Dockerfile"), @("app.py.txt","app.py"))) {
        $origen = Join-Path $servicio $par[0]
        if (Test-Path $origen) {
            Rename-Item -Path $origen -NewName $par[1] -Force
            Write-Host "  corregido: $origen -> $($par[1])"
        }
    }
}
if (Test-Path "puerta\nginx.conf.txt") {
    Rename-Item -Path "puerta\nginx.conf.txt" -NewName "nginx.conf" -Force
    Write-Host "  corregido: puerta\nginx.conf.txt -> nginx.conf"
}

# --- Comprueba que está todo -------------------------------------------------
$Requeridos = @(
    "contador\app.py", "contador\Dockerfile",
    "catalogo\app.py", "catalogo\Dockerfile",
    "pedidos\app.py",  "pedidos\Dockerfile",
    "puerta\nginx.conf", "puerta\Dockerfile"
)
$Falta = $false
foreach ($archivo in $Requeridos) {
    if (-not (Test-Path $archivo)) {
        Write-Host "  FALTA: $archivo" -ForegroundColor Red
        $Falta = $true
    }
}
if ($Falta) {
    Write-Host ""
    Write-Host "No se puede construir: faltan archivos. Vuelva a descargar la carpeta completa." -ForegroundColor Red
    exit 1
}

# --- Construye ---------------------------------------------------------------
function Construir($Carpeta, $Etiqueta) {
    Write-Host "==> construyendo $Etiqueta" -ForegroundColor Cyan
    docker build -t $Etiqueta $Carpeta
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Falló la construcción de $Etiqueta" -ForegroundColor Red
        exit 1
    }
    Write-Host ""
}

Construir "contador" "servicio-contador:1.0"
Construir "catalogo" "servicio-catalogo:2.0"   # 2.0: el catálogo cambió
Construir "pedidos"  "servicio-pedidos:2.0"   # 2.0: pedidos ahora exige token
Construir "puerta"   "puerta:1.0"

# --- Resultado ---------------------------------------------------------------
Write-Host "================================================================"
Write-Host "Imágenes construidas:"
docker images --filter "reference=servicio-*" --format "  {{.Repository}}:{{.Tag}}  {{.Size}}"
docker images --filter "reference=puerta" --format "  {{.Repository}}:{{.Tag}}  {{.Size}}"
Write-Host ""
Write-Host "Siguiente paso:  .\desplegar.ps1"
