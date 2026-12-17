# Laboratorio 03 — Despliega el sistema completo (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\desplegar.ps1
#
# Si Windows se niega a ejecutarlo:
#     powershell -ExecutionPolicy Bypass -File .\desplegar.ps1
#
# Antes hay que haber construido las imágenes con .\construir.ps1

$ErrorActionPreference = "Stop"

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

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta
Write-Host "Carpeta de trabajo: $Carpeta"
Write-Host ""

$Imagenes = @("servicio-contador:1.0", "servicio-catalogo:2.0",
              "servicio-pedidos:2.0",  "puerta:1.0")

# --- 1. ¿Están las imágenes? -------------------------------------------------
foreach ($img in $Imagenes) {
    if ((Probar { docker image inspect $img }) -ne 0) {
        Write-Host "FALTA la imagen $img." -ForegroundColor Red
        Write-Host "Ejecute primero:  .\construir.ps1"
        exit 1
    }
}
Write-Host "Las cuatro imágenes están construidas."

# --- 2. ¿Hay clúster? --------------------------------------------------------
if ((Probar { kubectl get nodes }) -ne 0) {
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
# El clúster NO ve las imágenes de su Docker local: son dos almacenes distintos.
if ($Contexto -eq "minikube") {
    Write-Host "==> cargando imágenes en minikube (puede tardar un minuto)" -ForegroundColor Cyan
    foreach ($img in $Imagenes) {
        Write-Host "    $img"
        minikube image load $img
    }
}
elseif ($Contexto -like "kind-*") {
    $Nombre = $Contexto.Substring(5)
    Write-Host "==> cargando imágenes en kind (clúster: $Nombre)" -ForegroundColor Cyan
    foreach ($img in $Imagenes) {
        Write-Host "    $img"
        kind load docker-image $img --name $Nombre
    }
}
elseif ($Contexto -eq "docker-desktop") {
    Write-Host "==> Docker Desktop comparte el almacén de imágenes: no hay que cargar nada."
}
else {
    Write-Host "==> Contexto '$Contexto' no reconocido."
    Write-Host "    Si los pods quedan en ErrImagePull, cargue las imágenes a mano."
}
Write-Host ""

# --- 4. Quitar el Service del Laboratorio 02 ---------------------------------
# Usaba el mismo NodePort 30080 que ahora necesita la puerta.
if ((Probar { kubectl get service catalogo }) -eq 0) {
    $Tipo = (kubectl get service catalogo -o jsonpath='{.spec.type}')
    if ($Tipo -eq "NodePort") {
        Write-Host "==> borrando el Service NodePort del Laboratorio 02 (ocupaba el 30080)" -ForegroundColor Cyan
        kubectl delete service catalogo
        Write-Host ""
    }
}

# --- 5. Aplicar los manifiestos ----------------------------------------------
Write-Host "==> aplicando manifiestos" -ForegroundColor Cyan
kubectl apply -f k8s\00-secreto.yaml
kubectl apply -f k8s\00-ajustes.yaml
kubectl apply -f k8s\01-contador.yaml
kubectl apply -f k8s\02-catalogo.yaml
kubectl apply -f k8s\03-pedidos.yaml
kubectl apply -f k8s\04-puerta.yaml
Write-Host ""

# --- 6. Esperar a que todo esté listo ----------------------------------------
Write-Host "==> esperando a que los cuatro servicios estén listos" -ForegroundColor Cyan
foreach ($d in @("contador", "catalogo", "pedidos", "puerta")) {
    Write-Host -NoNewline "    $d ... "
    if ((Probar { kubectl rollout status "deployment/$d" --timeout=120s }) -eq 0) {
        Write-Host "listo"
    } else {
        Write-Host "NO llegó a estar listo" -ForegroundColor Yellow
        Write-Host "       diagnostique con:  kubectl describe deployment/$d"
    }
}
Write-Host ""

# --- 7. Estado y cómo entrar -------------------------------------------------
Write-Host "================================================================"
kubectl get pods -o wide
Write-Host ""
kubectl get services
Write-Host ""
Write-Host "================================================================"
Write-Host "CÓMO ENTRAR AL SISTEMA"
Write-Host ""
if ($Contexto -eq "docker-desktop") {
    Write-Host "  curl.exe http://localhost:30080/health"
    Write-Host "  curl.exe http://localhost:30080/api/productos"
    Write-Host ""
    Write-Host "  (escriba curl.exe, no curl: en PowerShell 'curl' es otro comando)"
    Write-Host ""
    # Hay instalaciones de Docker Desktop que NO publican los NodePort en
    # Windows. El Service existe, los pods responden dentro del clúster y, aun
    # así, curl devuelve 000 contra localhost. Comprobarlo cuesta un segundo y
    # ahorra una hora de buscar el fallo donde no está.
    Write-Host "  Si eso devuelve 000 o 'Failed to connect', su Docker Desktop" -ForegroundColor Yellow
    Write-Host "  no publica los NodePort. No es un fallo suyo. Abra un túnel" -ForegroundColor Yellow
    Write-Host "  en OTRA ventana de PowerShell y déjela abierta:" -ForegroundColor Yellow
    Write-Host "      kubectl port-forward service/puerta 30080:8080" -ForegroundColor Yellow
    Write-Host "  (paso 3.3 del laboratorio)" -ForegroundColor Yellow
}
elseif ($Contexto -eq "minikube") {
    Write-Host "  minikube no publica el NodePort en localhost. Pida la dirección:"
    Write-Host "      minikube service puerta --url"
    Write-Host "  y use la que le devuelva."
}
else {
    Write-Host "  Pruebe:  curl.exe http://localhost:30080/health"
}
Write-Host ""
Write-Host "  Método universal, funciona en cualquier clúster:"
Write-Host "      kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh"
Write-Host "      # y dentro:"
Write-Host "      curl http://puerta:8080/api/productos"
Write-Host ""
Write-Host "Para borrar todo:   kubectl delete -f k8s\"
Write-Host "Para empezar de cero: .\reiniciar.ps1   (borra además restos de otros intentos)"
