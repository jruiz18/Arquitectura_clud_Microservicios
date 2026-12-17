#!/usr/bin/env bash
# Laboratorio 03 — Genera carga sostenida y vigila el autoescalador
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  ./cargar.sh              240 segundos, 6 clientes
#       ./cargar.sh 120 4
#
# Ver cargar.ps1 para la explicacion de por que medir.sh no sirve para esto:
# produce un pico y el autoescalador necesita una meseta.

set -uo pipefail

SEGUNDOS="${1:-240}"
CLIENTES="${2:-6}"

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"

if ! kubectl get service puerta >/dev/null 2>&1; then
  echo "El sistema no esta desplegado. Ejecute primero:  ./desplegar.sh" >&2
  exit 1
fi

GUION="
fin=\$(( \$(date +%s) + $SEGUNDOS ))
i=0
while [ \$i -lt $CLIENTES ]; do
  ( while [ \$(date +%s) -lt \$fin ]; do curl -s -o /dev/null http://puerta:8080/api/productos; done ) &
  i=\$((i+1))
done
wait
"

echo "==> $CLIENTES clientes en paralelo durante $SEGUNDOS segundos"
echo "    destino: http://puerta:8080/api/productos"
echo

kubectl run cargador --rm -i --image=curlimages/curl --restart=Never -- sh -c "$GUION" >/dev/null 2>&1 &
CARGA=$!

printf "%-8s  %-11s  %-3s  %-3s  %s\n" "HORA" "TARGETS" "MIN" "MAX" "REPLICAS"
printf -- "--------  -----------  ---  ---  --------\n"

FIN_CARGA=""
LIMITE=$(( $(date +%s) + SEGUNDOS + 540 ))
while [ "$(date +%s)" -lt "$LIMITE" ]; do
  LINEA=$(kubectl get hpa catalogo --no-headers 2>/dev/null | head -1)
  if [ -n "$LINEA" ]; then
    echo "$LINEA" | awk -v h="$(date +%H:%M:%S)" '
      { d = ($3 == "cpu:") ? 1 : 0
        printf "%-8s  %-11s  %-3s  %-3s  %s\n", h, $(3+d), $(4+d), $(5+d), $(6+d) }'
  fi
  sleep 20
  if ! kill -0 "$CARGA" 2>/dev/null; then
    if [ -z "$FIN_CARGA" ]; then
      FIN_CARGA=$(date +%s)
      echo "--- carga terminada; se vigila el descenso durante 8 minutos ---"
      echo "    (scaleDown toma la recomendacion MAS ALTA de los ultimos 300 s)"
    fi
    [ $(( $(date +%s) - FIN_CARGA )) -gt 480 ] && break
  fi
done

wait "$CARGA" 2>/dev/null || true
echo
echo "Si nunca subio, suba los clientes:  ./cargar.sh 240 12"
