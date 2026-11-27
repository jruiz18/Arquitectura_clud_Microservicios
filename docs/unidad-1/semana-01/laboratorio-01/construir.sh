#!/usr/bin/env bash
# Laboratorio 01 — Construye la imagen del servicio de catálogo.
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:   bash construir.sh
#
# El script se sitúa solo en su propia carpeta, así que da igual desde dónde
# lo invoque. Comprueba los archivos y corrige el caso más frecuente en
# Windows: que el archivo se llame "Dockerfile.txt" en vez de "Dockerfile".

set -euo pipefail

IMAGEN="servicio-catalogo:1.0"

cd "$(dirname "$0")"
echo "Carpeta de trabajo: $(pwd)"
echo

# 1. Corregir extensiones añadidas por el Explorador de Windows.
for archivo in Dockerfile app.py compose.yaml; do
  if [ ! -f "$archivo" ] && [ -f "${archivo}.txt" ]; then
    mv "${archivo}.txt" "$archivo"
    echo "Corregido: ${archivo}.txt  ->  ${archivo}"
  fi
done

# 2. Comprobar que están los archivos imprescindibles.
faltan=0
for archivo in Dockerfile app.py; do
  if [ -f "$archivo" ]; then
    echo "OK      $archivo"
  else
    echo "FALTA   $archivo"
    faltan=1
  fi
done

if [ "$faltan" -ne 0 ]; then
  echo
  echo "No se puede construir: falta algún archivo."
  echo "Descargue el repositorio completo con Git en lugar de crear los archivos a mano:"
  echo "  git clone https://github.com/jruiz18/Arquitectura_clud_Microservicios.git"
  exit 1
fi

# 3. Comprobar que el motor de contenedores responde.
if ! docker info >/dev/null 2>&1; then
  echo
  echo "Docker no responde. Abra Docker Desktop y espere a que el indicador quede en verde."
  echo "En Linux: sudo systemctl start docker"
  exit 1
fi

# 4. Construir.
echo
echo "Construyendo $IMAGEN ..."
echo
docker build -t "$IMAGEN" .

echo
echo "Listo. La imagen $IMAGEN está construida."
echo
echo "Para ejecutarla:"
echo "  docker run --rm -d -p 8000:8000 -e INSTANCIA=prueba --name catalogo $IMAGEN"
echo "Para comprobarla:"
echo "  curl http://localhost:8000/health"
