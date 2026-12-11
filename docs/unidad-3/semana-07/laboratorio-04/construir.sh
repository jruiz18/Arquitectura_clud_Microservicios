#!/usr/bin/env bash
# Laboratorio 04 — Construye las cuatro imágenes v2
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash construir.sh
# Se puede invocar desde cualquier carpeta: el script se sitúa solo.

set -euo pipefail

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"
echo "Carpeta de trabajo: $CARPETA"
echo

# --- Arregla extensiones .txt que añade Windows al guardar -------------------
for servicio in contador catalogo pedidos puerta; do
  [ -f "$servicio/Dockerfile.txt" ] && { mv "$servicio/Dockerfile.txt" "$servicio/Dockerfile"; echo "  corregido: $servicio/Dockerfile"; }
  [ -f "$servicio/app.py.txt" ] && { mv "$servicio/app.py.txt" "$servicio/app.py"; echo "  corregido: $servicio/app.py"; }
done
[ -f "comun/observabilidad.py.txt" ] && { mv comun/observabilidad.py.txt comun/observabilidad.py; echo "  corregido: comun/observabilidad.py"; }
[ -f "puerta/nginx.conf.txt" ] && { mv puerta/nginx.conf.txt puerta/nginx.conf; echo "  corregido: puerta/nginx.conf"; }

# --- Comprueba que está todo -------------------------------------------------
FALTA=0
for archivo in comun/observabilidad.py \
               contador/app.py contador/Dockerfile \
               catalogo/app.py catalogo/Dockerfile \
               pedidos/app.py  pedidos/Dockerfile \
               puerta/nginx.conf puerta/Dockerfile; do
  [ -f "$archivo" ] || { echo "  FALTA: $archivo"; FALTA=1; }
done
if [ "$FALTA" -eq 1 ]; then
  echo; echo "No se puede construir: faltan archivos. Vuelva a descargar la carpeta completa."
  exit 1
fi

# --- Construye ---------------------------------------------------------------
# ATENCIÓN AL CAMBIO RESPECTO AL LABORATORIO 03.
#
# Antes:  docker build -t servicio-contador:1.0 contador
# Ahora:  docker build -t servicio-contador:2.0 -f contador/Dockerfile .
#
# El punto final es el CONTEXTO (esta carpeta); el -f dice dónde está el
# Dockerfile. Hace falta porque los tres servicios copian
# comun/observabilidad.py, que está fuera de su propia carpeta, y Docker solo
# puede copiar lo que esté dentro del contexto.
construir() {
  local carpeta="$1" etiqueta="$2"
  echo "==> construyendo $etiqueta"
  docker build -t "$etiqueta" -f "$carpeta/Dockerfile" .
  echo
}

construir contador "servicio-contador:2.0"
construir catalogo "servicio-catalogo:2.0"
construir pedidos  "servicio-pedidos:2.0"
construir puerta   "puerta:2.0"

echo "================================================================"
echo "Imágenes construidas:"
for img in servicio-contador:2.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:2.0; do
  docker images "$img" --format "  {{.Repository}}:{{.Tag}}  {{.Size}}"
done
echo
echo "Siguiente paso:  bash desplegar.sh"
