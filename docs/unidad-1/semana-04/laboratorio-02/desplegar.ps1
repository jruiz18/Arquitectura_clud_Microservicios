# Laboratorio 02 - Carga la imagen en el cluster y despliega el servicio.
# Arquitecturas cloud y microservicios - IBERO
#
# Uso en PowerShell:   .\desplegar.ps1
# Si Windows bloquea los scripts:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

$ErrorActionPreference = 'Stop'
$Imagen = 'servicio-catalogo:1.0'
Set-Location $PSScriptRoot
Write-Host "Carpeta de trabajo: $PSScriptRoot"
Write-Host ''

# 1. Hay cluster?
kubectl get nodes *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'No hay un cluster accesible.'
    Write-Host '  Docker Desktop: Settings -> Kubernetes -> Enable Kubernetes'
    Write-Host '  minikube:       minikube start --driver=docker'
    exit 1
}
Write-Host 'Cluster accesible:'
kubectl get nodes
Write-Host ''

# 2. Existe la imagen?
docker image inspect $Imagen *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "No existe la imagen $Imagen."
    Write-Host 'Construyala primero con el Laboratorio 01:'
    Write-Host '  ..\..\semana-01\laboratorio-01\construir.ps1'
    exit 1
}
Write-Host "Imagen encontrada: $Imagen"

# 3. Cargarla en el cluster si se usa minikube.
$tieneMinikube = Get-Command minikube -ErrorAction SilentlyContinue
if ($tieneMinikube) {
    minikube status *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host 'Cargando la imagen en minikube ...'
        minikube image load $Imagen
    }
} else {
    Write-Host 'Docker Desktop comparte el almacen de imagenes: no hace falta cargarla.'
}

# 4. Aplicar.
Write-Host ''
Write-Host 'Aplicando los manifiestos ...'
kubectl apply -f deployment.yaml -f service.yaml
Write-Host ''
Write-Host 'Esperando a que las replicas esten listas ...'
kubectl wait --for=condition=available --timeout=120s deployment/catalogo
Write-Host ''
kubectl get pods -l app=catalogo
Write-Host ''
Write-Host 'Listo. Para acceder al servicio a traves del repartidor del cluster:'
if ($tieneMinikube) {
    Write-Host '  minikube service catalogo --url     (y use esa direccion)'
} else {
    Write-Host '  curl.exe http://localhost:30080/health'
}
Write-Host ''
Write-Host 'No use kubectl port-forward para el paso 5: abre un tunel a UN solo pod'
Write-Host 'y no pasa por el repartidor, asi que siempre respondera el mismo.'
