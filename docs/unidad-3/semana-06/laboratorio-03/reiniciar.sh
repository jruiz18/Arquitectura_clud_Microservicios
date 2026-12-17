#!/usr/bin/env bash
# Laboratorio 03 — Deja el clúster como estaba y vuelve a desplegar
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  ./reiniciar.sh              borra todo y despliega de nuevo
#       ./reiniciar.sh --solo-limpiar
#
# Ver reiniciar.ps1 para la explicación de qué borra y qué no.

set -euo pipefail

SOLO_LIMPIAR=0
[ "${1:-}" = "--solo-limpiar" ] && SOLO_LIMPIAR=1

borrar() {
  salida=$(kubectl delete "$@" --ignore-not-found 2>&1 || true)
  if [ -n "$salida" ]; then echo "  $salida"; else echo "  (no estaba) $*"; fi
}

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"
echo "Carpeta de trabajo: $CARPETA"
echo

echo "=== 1. Se retira el autoescalado (paso 14) ==="
borrar hpa catalogo

echo
echo "=== 2. Se retiran los cuatro servicios ==="
for d in puerta pedidos catalogo contador; do
  borrar deployment "$d"
  borrar service "$d"
done

echo
echo "=== 3. Se retiran la configuracion y las credenciales ==="
borrar configmap ajustes
borrar secret credenciales

echo
echo "=== 4. Restos del Laboratorio 02 ==="
borrar deployment servicio-catalogo
borrar service servicio-catalogo

echo
echo "Esperando a que desaparezcan los pods..."
fin=$(( $(date +%s) + 90 ))
while [ "$(date +%s)" -lt "$fin" ]; do
  vivos=$(kubectl get pods --no-headers 2>/dev/null | wc -l | tr -d ' ')
  [ "$vivos" = "0" ] && break
  echo "  quedan $vivos"
  sleep 5
done
kubectl get pods

echo
echo "Clúster limpio."

if [ "$SOLO_LIMPIAR" = "1" ]; then
  echo "Para volver a desplegar: ./desplegar.sh"
  exit 0
fi

echo
echo "=== 5. Despliegue nuevo ==="
exec "$CARPETA/desplegar.sh"
