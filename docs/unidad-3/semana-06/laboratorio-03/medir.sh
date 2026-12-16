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

if [ "$RONDAS" -gt 0 ]; then
  echo "==> generando $RONDAS rondas de peticiones (tarda un poco)"
  kubectl run generador --rm -i --image=curlimages/curl --restart=Never -- sh -c "
i=0
while [ \$i -lt $RONDAS ]; do
  curl -s -o /dev/null http://puerta:8080/api/productos
  curl -s -o /dev/null http://puerta:8080/api/visitas
  curl -s -o /dev/null -X POST -H 'Content-Type: application/json' -d '{\"producto_id\":1}' http://puerta:8080/api/pedidos
  i=\$((i+1))
done
" >/dev/null 2>&1
  echo "    hecho"
  echo
fi

echo "================================================================"
echo " CONSUMO REAL   (kubectl top pods)"
echo "================================================================"
kubectl top pods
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
