# Laboratorio 04 — Recoge métricas y consumo real (Windows · PowerShell)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  .\medir.ps1  [peticiones]
#
#   .\medir.ps1        solo mide lo que ya ocurrió
#   .\medir.ps1 200    genera 200 rondas de peticiones y después mide
#
# Produce la tabla que va en el informe de la Actividad 6. No inventa nada:
# todo sale de /metrics y de `kubectl top`.

param([int]$Carga = 0)

$Carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Carpeta

kubectl get deployment catalogo *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "El sistema no está desplegado. Ejecute primero:  .\desplegar.ps1" -ForegroundColor Red
    exit 1
}

# Un pod del catálogo hace de puente: tiene Python y está dentro de la red del
# clúster, así que puede consultar /metrics de los demás servicios.
$Puente = (kubectl get pods -l app=catalogo -o jsonpath='{.items[0].metadata.name}')
if (-not $Puente) {
    Write-Host "No hay ningún pod del catálogo listo. Compruebe:  kubectl get pods" -ForegroundColor Red
    exit 1
}

function Traer($Servicio) {
    $py = "import urllib.request;print(urllib.request.urlopen('http://${Servicio}:8000/metrics', timeout=5).read().decode())"
    kubectl exec $Puente -- python -c $py 2>$null
}

# ---------------------------------------------------------------- 1. carga
if ($Carga -gt 0) {
    Write-Host "==> generando $Carga rondas de peticiones (esto tarda un poco)" -ForegroundColor Cyan
    $guion = @"
i=0
while [ `$i -lt $Carga ]; do
  curl -s -o /dev/null http://puerta:8080/api/productos
  curl -s -o /dev/null http://puerta:8080/api/visitas
  curl -s -o /dev/null -X POST -H 'Content-Type: application/json' -d '{"producto_id":1}' http://puerta:8080/api/pedidos
  i=`$((i+1))
done
"@
    kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c $guion *> $null
    Write-Host "    hecho"
    Write-Host ""
}

# ---------------------------------------------- 2. métricas de la aplicación
Write-Host "================================================================"
Write-Host " MÉTRICAS DE LA APLICACIÓN   (de /metrics de cada servicio)"
Write-Host "================================================================"

$lineas = @()
foreach ($s in @("contador", "catalogo", "pedidos")) { $lineas += Traer $s }

$pet = @{}; $suma = @{}; $cuenta = @{}; $fallos = @{}; $propias = @{}

foreach ($l in $lineas) {
    $l = "$l".Trim()
    if (-not $l -or $l.StartsWith("#")) { continue }
    if ($l -notmatch '^(\w+)\{(.*)\}\s+([0-9.eE+-]+)$') { continue }
    $nombre = $Matches[1]; $etqs = $Matches[2]; $valor = [double]$Matches[3]
    $e = @{}
    foreach ($m in [regex]::Matches($etqs, '(\w+)="([^"]*)"')) { $e[$m.Groups[1].Value] = $m.Groups[2].Value }
    $srv = $e["servicio"]; $ruta = $e["ruta"]
    switch ($nombre) {
        "peticiones_total"          { $pet["$srv|$ruta|" + $e["codigo"]] = [int]$valor }
        "duracion_segundos_suma"    { $suma["$srv|$ruta"] = $valor }
        "duracion_segundos_cuenta"  { $cuenta["$srv|$ruta"] = $valor }
        "dependencia_fallos_total"  { if ($e["dependencia"] -ne "ninguna" -or $valor -gt 0) { $fallos["$srv|" + $e["dependencia"]] = [int]$valor } }
        "tiempo_en_pie_segundos"    { }
        default                     { $propias["$srv|$nombre"] = $valor }
    }
}

Write-Host ""
Write-Host ("  {0,-10} {1,-24} {2,10}  {3,9}" -f "servicio", "ruta", "peticiones", "media")
Write-Host ("  " + ("-" * 58))
foreach ($k in ($cuenta.Keys | Sort-Object)) {
    $n = $cuenta[$k]
    if ($n -eq 0) { continue }
    $p = $k.Split("|")
    $media = 0.0
    if ($suma.ContainsKey($k)) { $media = $suma[$k] / $n * 1000 }
    Write-Host ("  {0,-10} {1,-24} {2,10}  {3,7:N2} ms" -f $p[0], $p[1], [int]$n, $media)
}

Write-Host ""
Write-Host "  Peticiones por código de estado:"
foreach ($k in ($pet.Keys | Sort-Object)) {
    $p = $k.Split("|")
    $marca = ""
    if ($p[2].StartsWith("5")) { $marca = "  <-- revisar" }
    Write-Host ("    {0,-10} {1,-24} {2}  {3,6}{4}" -f $p[0], $p[1], $p[2], $pet[$k], $marca)
}

if ($fallos.Count -gt 0) {
    Write-Host ""
    Write-Host "  Fallos al llamar a otros servicios:"
    foreach ($k in ($fallos.Keys | Sort-Object)) {
        $p = $k.Split("|")
        Write-Host ("    {0,-10} -> {1,-12} {2,6}" -f $p[0], $p[1], $fallos[$k])
    }
}

if ($propias.Count -gt 0) {
    Write-Host ""
    Write-Host "  Métricas propias de cada servicio:"
    foreach ($k in ($propias.Keys | Sort-Object)) {
        $p = $k.Split("|")
        Write-Host ("    {0,-10} {1,-28} {2,12:N0}" -f $p[0], $p[1], $propias[$k])
    }
}

# -------------------------------------------------- 3. consumo real
Write-Host ""
Write-Host "================================================================"
Write-Host " CONSUMO REAL   (de kubectl top)"
Write-Host "================================================================"
Write-Host ""
kubectl top pods --no-headers *> $null
if ($LASTEXITCODE -eq 0) {
    kubectl top pods
    Write-Host ""
    Write-Host "  Lo declarado en los manifiestos, para comparar:"
    Write-Host ""
    Write-Host ("  {0,-12} {1,12} {2,12} {3,12} {4,12}" -f "SERVICIO","req CPU","lim CPU","req MEM","lim MEM")
    Write-Host ("  " + ("-" * 64))
    foreach ($d in @("contador","catalogo","pedidos","puerta")) {
        $rc = (kubectl get deployment $d -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}')
        $lc = (kubectl get deployment $d -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}')
        $rm = (kubectl get deployment $d -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}')
        $lm = (kubectl get deployment $d -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')
        Write-Host ("  {0,-12} {1,12} {2,12} {3,12} {4,12}" -f $d, $rc, $lc, $rm, $lm)
    }
    Write-Host ""
    Write-Host "  QUÉ HACER CON ESTO:"
    Write-Host "    - Si el consumo real es muy inferior a las 'requests', está"
    Write-Host "      reservando capacidad que nadie usa. El nodo la cuenta como"
    Write-Host "      ocupada y no la puede dar a otro. Es desperdicio que se paga."
    Write-Host "    - Si el consumo roza el 'limit' de memoria, el pod morirá por"
    Write-Host "      OOMKilled. Compruébelo:  kubectl get pods"
    Write-Host "    - Regla práctica: 'requests' cerca del consumo habitual,"
    Write-Host "      'limits' con margen para los picos."
} else {
    Write-Host "  kubectl top no está disponible: falta metrics-server." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "    minikube:  minikube addons enable metrics-server"
    Write-Host "    otros:     kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
}

# ---------------------------------------------------------- 4. autoescalado
Write-Host ""
Write-Host "================================================================"
Write-Host " AUTOESCALADO"
Write-Host "================================================================"
Write-Host ""
kubectl get hpa
Write-Host ""
Write-Host "  Si la columna TARGETS muestra <unknown>, falta metrics-server."
Write-Host ""
Write-Host "================================================================"
Write-Host "Siguiente paso: estime el costo con la plantilla de costos.md"
