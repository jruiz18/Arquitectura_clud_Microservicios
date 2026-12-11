# Laboratorio 04 — Despliega el sistema con observabilidad (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\desplegar.ps1
# Si Windows se niega:  powershell -ExecutionPolicy Bypass -File .\desplegar.ps1
# Antes hay que haber construido las imágenes con .\construir.ps1

$ErrorActionPreference = "Stop"

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta
Write-Host "Carpeta de trabajo: $Carpeta"
Write-Host ""

$Imagenes = @("servicio-contador:2.0", "servicio-catalogo:2.0",
              "servicio-pedidos:2.0",  "puerta:2.0")

# --- 1. ¿Están las imágenes? -------------------------------------------------
foreach ($img in $Imagenes) {
    docker image inspect $img *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FALTA la imagen $img." -ForegroundColor Red
        Write-Host "Ejecute primero:  .\construir.ps1"
        exit 1
    }
}
Write-Host "Las cuatro imágenes v2 están construidas."

# --- 2. ¿Hay clúster? --------------------------------------------------------
kubectl get nodes *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "No hay clúster accesible. Arránquelo:" -ForegroundColor Red
    Write-Host "  minikube:        minikube start --driver=docker"
    Write-Host "  Docker Desktop:  Settings -> Kubernetes -> Enable Kubernetes"
    exit 1
}

$Contexto = (kubectl config current-context).Trim()
Write-Host "Contexto de Kubernetes: $Contexto"
Write-Host ""

# --- 3. Meter las imágenes en el clúster -------------------------------------
if ($Contexto -eq "minikube") {
    Write-Host "==> cargando imágenes en minikube (puede tardar un minuto)" -ForegroundColor Cyan
    foreach ($img in $Imagenes) { Write-Host "    $img"; minikube image load $img }
}
elseif ($Contexto -like "kind-*") {
    $Nombre = $Contexto.Substring(5)
    Write-Host "==> cargando imágenes en kind (clúster: $Nombre)" -ForegroundColor Cyan
    foreach ($img in $Imagenes) { Write-Host "    $img"; kind load docker-image $img --name $Nombre }
}
elseif ($Contexto -eq "docker-desktop") {
    Write-Host "==> Docker Desktop comparte el almacén de imágenes: no hay que cargar nada."
}
else {
    Write-Host "==> Contexto '$Contexto' no reconocido. Si los pods quedan en ErrImagePull, cargue las imágenes a mano."
}
Write-Host ""

# --- 4. Liberar el puerto 30080 ----------------------------------------------
kubectl get service catalogo *> $null
if ($LASTEXITCODE -eq 0) {
    $Tipo = (kubectl get service catalogo -o jsonpath='{.spec.type}')
    if ($Tipo -eq "NodePort") {
        Write-Host "==> borrando el Service NodePort 'catalogo' de un laboratorio anterior" -ForegroundColor Cyan
        kubectl delete service catalogo
        Write-Host ""
    }
}

# --- 5. ¿Está metrics-server? -----------------------------------------------
Write-Host "==> comprobando metrics-server (lo necesita el autoescalado)" -ForegroundColor Cyan
kubectl top nodes *> $null
$HayMetricas = ($LASTEXITCODE -eq 0)
if ($HayMetricas) {
    Write-Host "    disponible"
} else {
    Write-Host "    NO disponible. El HorizontalPodAutoscaler se aplicará pero no actuará." -ForegroundColor Yellow
    Write-Host "    Para habilitarlo:"
    Write-Host "      minikube:  minikube addons enable metrics-server"
    Write-Host "      otros:     kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
}
Write-Host ""

# --- 6. Aplicar los manifiestos ----------------------------------------------
Write-Host "==> aplicando manifiestos" -ForegroundColor Cyan
kubectl apply -f k8s\00-ajustes.yaml
kubectl apply -f k8s\00-secreto.yaml
kubectl apply -f k8s\01-contador.yaml
kubectl apply -f k8s\02-catalogo.yaml
kubectl apply -f k8s\03-pedidos.yaml
kubectl apply -f k8s\04-puerta.yaml
kubectl apply -f k8s\05-autoescalado.yaml
Write-Host ""

# --- 7. Esperar --------------------------------------------------------------
Write-Host "==> esperando a que los cuatro servicios estén listos" -ForegroundColor Cyan
foreach ($d in @("contador", "catalogo", "pedidos", "puerta")) {
    Write-Host -NoNewline ("    {0,-10} ... " -f $d)
    kubectl rollout status "deployment/$d" --timeout=150s *> $null
    if ($LASTEXITCODE -eq 0) { Write-Host "listo" }
    else {
        Write-Host "NO llegó a estar listo" -ForegroundColor Yellow
        Write-Host "       diagnostique con:  kubectl describe deployment/$d"
    }
}
Write-Host ""

# --- 8. Estado ---------------------------------------------------------------
Write-Host "================================================================"
kubectl get pods -o wide
Write-Host ""
kubectl get services
Write-Host ""
kubectl get hpa
Write-Host ""
Write-Host "================================================================"
Write-Host "CÓMO ENTRAR AL SISTEMA"
Write-Host ""
if ($Contexto -eq "docker-desktop") {
    Write-Host "  curl.exe http://localhost:30080/health"
    Write-Host "  (escriba curl.exe, no curl: en PowerShell 'curl' es otro comando)"
}
elseif ($Contexto -eq "minikube") {
    Write-Host "  minikube service puerta --url   # y use esa dirección"
}
else {
    Write-Host "  Pruebe:  curl.exe http://localhost:30080/health"
}
Write-Host ""
Write-Host "  Método universal, funciona en cualquier clúster:"
Write-Host "      kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh"
Write-Host "      curl http://puerta:8080/api/productos"
Write-Host ""
Write-Host "SIGUIENTE PASO"
Write-Host "  .\medir.ps1     # recoge métricas y consumo real"
Write-Host ""
Write-Host "Para borrar todo:  kubectl delete -f k8s\"
