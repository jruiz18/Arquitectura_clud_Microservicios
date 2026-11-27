# Laboratorio 01 - Construye la imagen del servicio de catalogo.
# Arquitecturas cloud y microservicios - IBERO
#
# Uso en PowerShell:   .\construir.ps1
#
# Si Windows bloquea la ejecucion de scripts, use una sola vez:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#
# El script se situa solo en su propia carpeta, asi que da igual desde donde
# lo invoque. Comprueba los archivos y corrige el caso mas frecuente en
# Windows: que el archivo se llame "Dockerfile.txt" en vez de "Dockerfile".

$ErrorActionPreference = 'Stop'
$Imagen = 'servicio-catalogo:1.0'

Set-Location $PSScriptRoot
Write-Host "Carpeta de trabajo: $PSScriptRoot"
Write-Host ''

# 1. Corregir extensiones anadidas por el Explorador de Windows.
foreach ($archivo in @('Dockerfile', 'app.py', 'compose.yaml')) {
    $conTxt = "$archivo.txt"
    if (-not (Test-Path -LiteralPath $archivo) -and (Test-Path -LiteralPath $conTxt)) {
        Rename-Item -LiteralPath $conTxt -NewName $archivo
        Write-Host "Corregido: $conTxt  ->  $archivo"
    }
}

# 2. Comprobar que estan los archivos imprescindibles.
$faltan = $false
foreach ($archivo in @('Dockerfile', 'app.py')) {
    if (Test-Path -LiteralPath $archivo) {
        Write-Host "OK      $archivo"
    } else {
        Write-Host "FALTA   $archivo"
        $faltan = $true
    }
}

if ($faltan) {
    Write-Host ''
    Write-Host 'No se puede construir: falta algun archivo.'
    Write-Host 'Descargue el repositorio completo con Git en lugar de crear los archivos a mano:'
    Write-Host '  git clone https://github.com/jruiz18/Arquitectura_clud_Microservicios.git'
    exit 1
}

# 3. Comprobar que el motor de contenedores responde.
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host ''
    Write-Host 'Docker no responde. Abra Docker Desktop y espere a que el indicador quede en verde.'
    exit 1
}

# 4. Construir.
Write-Host ''
Write-Host "Construyendo $Imagen ..."
Write-Host ''
docker build -t $Imagen .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ''
Write-Host "Listo. La imagen $Imagen esta construida."
Write-Host ''
Write-Host 'Para ejecutarla:'
Write-Host "  docker run --rm -d -p 8000:8000 -e INSTANCIA=prueba --name catalogo $Imagen"
Write-Host 'Para comprobarla:'
Write-Host '  curl.exe http://localhost:8000/health'
