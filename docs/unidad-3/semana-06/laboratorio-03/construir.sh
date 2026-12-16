#!/usr/bin/env bash
# Laboratorio 03 — Construye las cuatro imágenes
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash construir.sh
#
# Se puede invocar desde cualquier carpeta: el script se sitúa solo donde están
# los archivos. No hace falta hacer `cd` antes.

set -euo pipefail

# --- El script se sitúa en su propia carpeta ---------------------------------
CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"
echo "Carpeta de trabajo: $CARPETA"
echo

# --- Arregla extensiones .txt ------------------------------------------------
# Windows añade .txt al guardar desde el Bloc de notas, y Docker entonces no
# encuentra el Dockerfile. Se corrige antes de empezar.
for servicio in contador catalogo pedidos puerta; do
  if [ -f "$servicio/Dockerfile.txt" ]; then
    mv "$servicio/Dockerfile.txt" "$servicio/Dockerfile"
    echo "  corregido: $servicio/Dockerfile.txt -> Dockerfile"
  fi
  if [ -f "$servicio/app.py.txt" ]; then
    mv "$servicio/app.py.txt" "$servicio/app.py"
    echo "  corregido: $servicio/app.py.txt -> app.py"
  fi
done
if [ -f "puerta/nginx.conf.txt" ]; then
  mv "puerta/nginx.conf.txt" "puerta/nginx.conf"
  echo "  corregido: puerta/nginx.conf.txt -> nginx.conf"
fi

# --- Comprueba que está todo -------------------------------------------------
FALTA=0
for archivo in contador/app.py contador/Dockerfile \
               catalogo/app.py catalogo/Dockerfile \
               pedidos/app.py pedidos/Dockerfile \
               puerta/nginx.conf puerta/Dockerfile; do
  if [ ! -f "$archivo" ]; then
    echo "  FALTA: $archivo"
    FALTA=1
  fi
done
if [ "$FALTA" -eq 1 ]; then
  echo
  echo "No se puede construir: faltan archivos. Vuelva a descargar la carpeta completa."
  exit 1
fi

# --- Construye ---------------------------------------------------------------
# Cada servicio es una imagen independiente. Eso es el punto: se despliegan,
# se versionan y se escalan por separado.
construir() {
  local carpeta="$1" etiqueta="$2"
  echo "==> construyendo $etiqueta"
  docker build -t "$etiqueta" "$carpeta"
  echo
}

construir contador "servicio-contador:1.0"
construir catalogo "servicio-catalogo:2.0"   # 2.0: el catálogo cambió
construir pedidos  "servicio-pedidos:2.0"   # 2.0: pedidos ahora exige token
construir puerta   "puerta:1.0"

# --- Resultado ---------------------------------------------------------------
echo "================================================================"
echo "Imágenes construidas:"
docker images --filter "reference=servicio-*" --filter "reference=puerta" \
  --format "  {{.Repository}}:{{.Tag}}  {{.Size}}"
echo
echo "Siguiente paso:  bash desplegar.sh"
