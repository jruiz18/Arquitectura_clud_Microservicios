#!/usr/bin/env bash
# Laboratorio 04 — Recoge métricas y consumo real del sistema
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash medir.sh [peticiones]
#
#   bash medir.sh        solo mide lo que ya ocurrió
#   bash medir.sh 200    genera 200 peticiones y después mide
#
# Produce la tabla que va en el informe de la Actividad 6. No inventa nada:
# todo lo que imprime sale de /metrics y de `kubectl top`.

set -uo pipefail

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"

CARGA="${1:-0}"

if ! kubectl get deployment catalogo >/dev/null 2>&1; then
  echo "El sistema no está desplegado. Ejecute primero:  bash desplegar.sh"
  exit 1
fi

# Un pod del catálogo nos sirve de puente: tiene Python y está dentro de la red
# del clúster, así que puede consultar /metrics de los demás. Así no hace falta
# lanzar un pod auxiliar para cada consulta.
PUENTE="$(kubectl get pods -l app=catalogo -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)"
if [ -z "$PUENTE" ]; then
  echo "No hay ningún pod del catálogo listo. Compruebe:  kubectl get pods"
  exit 1
fi

traer() {   # traer <servicio> <ruta>
  kubectl exec "$PUENTE" -- python -c "
import urllib.request, sys
try:
    print(urllib.request.urlopen('http://$1:8000$2', timeout=5).read().decode())
except Exception as e:
    print('ERROR', e, file=sys.stderr)
" 2>/dev/null
}

# ---------------------------------------------------------------- 1. carga
if [ "$CARGA" -gt 0 ]; then
  echo "==> generando $CARGA peticiones (esto tarda un poco)"
  kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c "
    i=0
    while [ \$i -lt $CARGA ]; do
      curl -s -o /dev/null http://puerta:8080/api/productos
      curl -s -o /dev/null http://puerta:8080/api/visitas
      curl -s -o /dev/null -X POST -H 'Content-Type: application/json' \
        -d '{\"producto_id\":1}' http://puerta:8080/api/pedidos
      i=\$((i+1))
    done
    echo listo
  " >/dev/null 2>&1
  echo "    hecho"
  echo
fi

# ---------------------------------------------- 2. métricas de la aplicación
echo "================================================================"
echo " MÉTRICAS DE LA APLICACIÓN   (de /metrics de cada servicio)"
echo "================================================================"
for s in contador catalogo pedidos; do
  traer "$s" /metrics
done | python3 -c '
import sys, re
from collections import defaultdict

pet = defaultdict(int)          # (servicio, ruta, codigo) -> n
suma = {}                       # (servicio, ruta) -> segundos
cuenta = {}                     # (servicio, ruta) -> n
fallos = {}                     # (servicio, dep) -> n
propias = {}                    # (servicio, metrica) -> valor

def etq(linea):
    return dict(re.findall(r"(\w+)=\"([^\"]*)\"", linea))

for l in sys.stdin:
    l = l.strip()
    if not l or l.startswith("#"):
        continue
    try:
        nombre = l.split("{")[0]
        valor = float(l.rsplit(" ", 1)[1])
    except (IndexError, ValueError):
        continue
    e = etq(l)
    srv = e.get("servicio", "?")
    if nombre == "peticiones_total":
        pet[(srv, e.get("ruta", "?"), e.get("codigo", "?"))] += int(valor)
    elif nombre == "duracion_segundos_suma":
        suma[(srv, e.get("ruta", "?"))] = valor
    elif nombre == "duracion_segundos_cuenta":
        cuenta[(srv, e.get("ruta", "?"))] = valor
    elif nombre == "dependencia_fallos_total":
        if e.get("dependencia") != "ninguna" or valor > 0:
            fallos[(srv, e.get("dependencia", "?"))] = int(valor)
    elif nombre not in ("tiempo_en_pie_segundos",):
        propias[(srv, nombre)] = valor

print()
print(f'  {"servicio":10} {"ruta":24} {"peticiones":>10}  {"media":>9}')
print("  " + "-" * 58)
vistas = set()
for (srv, ruta), n in sorted(cuenta.items()):
    if not n:
        continue
    media = suma.get((srv, ruta), 0) / n * 1000
    print(f"  {srv:10} {ruta:24} {int(n):10}  {media:7.2f} ms")
    vistas.add((srv, ruta))

print()
print("  Peticiones por código de estado:")
for (srv, ruta, cod), n in sorted(pet.items()):
    marca = "  <-- revisar" if cod.startswith("5") else ""
    print(f"    {srv:10} {ruta:24} {cod}  {n:6}{marca}")

if fallos:
    print()
    print("  Fallos al llamar a otros servicios:")
    for (srv, dep), n in sorted(fallos.items()):
        print(f"    {srv:10} -> {dep:12} {n:6}")

if propias:
    print()
    print("  Métricas propias de cada servicio:")
    for (srv, m), v in sorted(propias.items()):
        print(f"    {srv:10} {m:28} {v:,.0f}")
print()
'

# -------------------------------------------------- 3. consumo real de recursos
echo "================================================================"
echo " CONSUMO REAL   (de kubectl top)"
echo "================================================================"
echo
if kubectl top pods --no-headers >/dev/null 2>&1; then
  printf '  %-30s %10s %12s\n' "POD" "CPU" "MEMORIA"
  echo "  $(printf '%.0s-' {1..54})"
  kubectl top pods --no-headers 2>/dev/null | sort | while read -r pod cpu mem; do
    printf '  %-30s %10s %12s\n' "$pod" "$cpu" "$mem"
  done
  echo
  echo "  Lo declarado en los manifiestos, para comparar:"
  echo
  printf '  %-12s %12s %12s %12s %12s\n' "SERVICIO" "req CPU" "lim CPU" "req MEM" "lim MEM"
  echo "  $(printf '%.0s-' {1..64})"
  for d in contador catalogo pedidos puerta; do
    r="$(kubectl get deployment "$d" -o jsonpath='{.spec.template.spec.containers[0].resources}' 2>/dev/null)"
    rc=$(echo "$r" | grep -o '"requests":{[^}]*"cpu":"[^"]*"' | grep -o '"cpu":"[^"]*"' | cut -d'"' -f4)
    lc=$(echo "$r" | grep -o '"limits":{[^}]*"cpu":"[^"]*"' | grep -o '"cpu":"[^"]*"' | cut -d'"' -f4)
    rm_=$(echo "$r" | grep -o '"requests":{[^}]*"memory":"[^"]*"' | grep -o '"memory":"[^"]*"' | cut -d'"' -f4)
    lm=$(echo "$r" | grep -o '"limits":{[^}]*"memory":"[^"]*"' | grep -o '"memory":"[^"]*"' | cut -d'"' -f4)
    printf '  %-12s %12s %12s %12s %12s\n' "$d" "${rc:-?}" "${lc:-?}" "${rm_:-?}" "${lm:-?}"
  done
  echo
  echo "  QUÉ HACER CON ESTO:"
  echo "    - Si el consumo real es muy inferior a las 'requests', está"
  echo "      reservando capacidad que nadie usa. El nodo la cuenta como"
  echo "      ocupada y no la puede dar a otro. Es desperdicio que se paga."
  echo "    - Si el consumo roza el 'limit' de memoria, el pod morirá por"
  echo "      OOMKilled. Compruébelo:  kubectl get pods"
  echo "    - Regla práctica: 'requests' cerca del consumo habitual,"
  echo "      'limits' con margen para los picos."
else
  echo "  kubectl top no está disponible: falta metrics-server."
  echo
  echo "    minikube:  minikube addons enable metrics-server"
  echo "    otros:     kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
  echo
  echo "  Sin esto no se puede medir el consumo real, y por tanto no se puede"
  echo "  ajustar 'requests' con datos ni usar el autoescalado."
fi

# ---------------------------------------------------------- 4. autoescalado
echo
echo "================================================================"
echo " AUTOESCALADO"
echo "================================================================"
echo
kubectl get hpa 2>/dev/null || echo "  No hay HorizontalPodAutoscaler desplegado."
echo
echo "  Si la columna TARGETS muestra <unknown>, falta metrics-server."
echo
echo "================================================================"
echo "Siguiente paso: estime el costo con la plantilla de costos.md"
