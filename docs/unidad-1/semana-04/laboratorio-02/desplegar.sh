#!/usr/bin/env bash
# Laboratorio 02 — Carga la imagen en el clúster y despliega el servicio.
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:   bash desplegar.sh

set -euo pipefail
IMAGEN="servicio-catalogo:1.0"
cd "$(dirname "$0")"
echo "Carpeta de trabajo: $(pwd)"
echo

# 1. ¿Hay clúster?
if ! kubectl get nodes >/dev/null 2>&1; then
  echo "No hay un clúster accesible."
  echo "  Docker Desktop: Settings -> Kubernetes -> Enable Kubernetes"
  echo "  minikube:       minikube start --driver=docker"
  exit 1
fi
echo "Clúster accesible:"
kubectl get nodes
echo

# 2. ¿Existe la imagen en el Docker local?
if ! docker image inspect "$IMAGEN" >/dev/null 2>&1; then
  echo "No existe la imagen $IMAGEN."
  echo "Constrúyala primero con el Laboratorio 01:"
  echo "  bash ../../semana-01/laboratorio-01/construir.sh"
  exit 1
fi
echo "Imagen encontrada: $IMAGEN"

# 3. Cargarla en el clúster (minikube la necesita; Docker Desktop no).
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then
  echo "Cargando la imagen en minikube ..."
  minikube image load "$IMAGEN"
else
  echo "Docker Desktop comparte el almacén de imágenes: no hace falta cargarla."
fi

# 4. Aplicar.
echo
echo "Aplicando los manifiestos ..."
kubectl apply -f deployment.yaml -f service.yaml
echo
echo "Esperando a que las réplicas estén listas ..."
kubectl wait --for=condition=available --timeout=120s deployment/catalogo || true
echo
kubectl get pods -l app=catalogo
echo
echo "Listo. Para acceder al servicio a traves del repartidor del cluster:"
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then
  echo "  curl \$(minikube service catalogo --url)/health"
else
  echo "  curl http://localhost:30080/health"
fi
echo
echo "No use kubectl port-forward para el paso 5: abre un tunel a UN solo pod"
echo "y no pasa por el repartidor, asi que siempre respondera el mismo." 
