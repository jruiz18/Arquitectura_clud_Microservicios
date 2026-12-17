#!/usr/bin/env bash
# Laboratorio 03 — Mide el consumo real frente a lo reservado (Linux · macOS)
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash medir.sh [rondas]
#
#   bash medir.sh        mide el consumo tal como está ahora
#   bash medir.sh 200    genera 200 rondas de peticiones y después mide
#
# REQUISITO: metrics-server instalado. Si `kubectl top pods` responde
# "Metrics API not available", vea el paso 13 del laboratorio.
set -euo pipefail

RONDAS="${1:-0}"
cd "$(dirname "$0")"

if ! kubectl get deployment catalogo >/dev/null 2>&1; then
  echo "El sistema no esta desplegado. Ejecute primero:  bash desplegar.sh" >&2
  exit 1
fi

if ! kubectl top pods >/dev/null 2>&1; then
  echo "No hay metricas disponibles. Falta metrics-server." >&2
  echo "  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml" >&2
  exit 1
fi

# POR QUE SE MIDE MIENTRAS Y NO DESPUES
# metrics-server no observa el consumo instantaneo: recoge muestras del nodo
# cada quince segundos y publica la ultima ventana cerrada. Una version
# anterior generaba la carga, esperaba a que terminara y medIa una sola vez;
# para entonces la ventana vigente era la de ANTES de la carga y la tabla
# salia con 1m en todos los servicios. Ahora se muestrea durante la carga y
# un poco despues, guardando el PICO de cada pod, que es ademas lo que hay
# que llevar al informe.
PICOS=$(mktemp)
trap 'rm -f "$PICOS"' EXIT

muestrear() {
  kubectl top pods --no-headers 2>/dev/null | while read -r nombre cpu mem _; do
    [ -z "$nombre" ] && continue
    echo "$nombre ${cpu%m} ${mem%Mi}"
  done >> "$PICOS"
}

if [ "$RONDAS" -gt 0 ]; then
  echo "==> generando $RONDAS rondas de peticiones y midiendo mientras"
  echo "    (metrics-server refresca cada ~15 s, asi que esto tarda)"
  kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c "
i=0
while [ \$i -lt $RONDAS ]; do
  curl -s -o /dev/null http://puerta:8080/api/productos
  curl -s -o /dev/null http://puerta:8080/api/visitas
  curl -s -o /dev/null -X POST -H 'Content-Type: application/json' -d '{\"producto_id\":1}' http://puerta:8080/api/pedidos
  i=\$((i+1))
done
" >/dev/null 2>&1 &
  GENERADOR=$!
  while kill -0 "$GENERADOR" 2>/dev/null; do
    muestrear
    printf "    .\n"
    sleep 15
  done
  wait "$GENERADOR" 2>/dev/null || true
  echo "    carga terminada; dos muestras mas, porque metrics-server va por detras"
  for _ in 1 2; do sleep 15; muestrear; done
  echo
else
  muestrear
fi

echo "================================================================"
if [ "$RONDAS" -gt 0 ]; then
  echo " CONSUMO REAL   (pico observado durante la carga)"
else
  echo " CONSUMO REAL   (una sola muestra, el sistema como este ahora)"
fi
echo "================================================================"
echo
printf "%-28s  %-11s  %s\n" "NAME" "CPU(cores)" "MEMORY(bytes)"
sort "$PICOS" | awk '
  { if ($2+0 > c[$1]) c[$1] = $2+0; if ($3+0 > m[$1]) m[$1] = $3+0 }
  END { for (n in c) printf "%-28s  %-11s  %s\n", n, c[n] "m", m[n] "Mi" }
' | sort
echo

echo "================================================================"
echo " LO RESERVADO   (requests y limits de cada Deployment)"
echo "================================================================"
echo
printf "%-12s  %-8s  %-8s  %-8s  %-8s\n" SERVICIO req.CPU req.MEM lim.CPU lim.MEM
printf "%-12s  %-8s  %-8s  %-8s  %-8s\n" ------------ -------- -------- -------- --------
for d in contador catalogo pedidos puerta; do
  read -r rc rm lc lm <<<"$(kubectl get deployment "$d" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu} {.spec.template.spec.containers[0].resources.requests.memory} {.spec.template.spec.containers[0].resources.limits.cpu} {.spec.template.spec.containers[0].resources.limits.memory}')"
  printf "%-12s  %-8s  %-8s  %-8s  %-8s\n" "$d" "$rc" "$rm" "$lc" "$lm"
done
echo
echo "================================================================"
echo "QUE HACER CON ESTO"
echo
echo "  1. Compare, servicio por servicio, el consumo real con lo reservado."
echo "  2. Anote el PICO de memoria, no el promedio."
echo "  3. Ajuste:  requests ~ el pico medido   ·   limits ~ el doble"
echo "  4. Lleve las dos tablas al informe."
echo
echo "  Siguiente paso del laboratorio:  costos.md"
