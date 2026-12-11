#!/usr/bin/env bash
# Laboratorio 04 — Despliega el sistema con observabilidad
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash desplegar.sh
# Antes hay que haber construido las imágenes con `bash construir.sh`.

set -euo pipefail

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"
echo "Carpeta de trabajo: $CARPETA"
echo

IMAGENES=(servicio-contador:2.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:2.0)

# --- 1. ¿Están las imágenes? -------------------------------------------------
for img in "${IMAGENES[@]}"; do
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    echo "FALTA la imagen $img."
    echo "Ejecute primero:  bash construir.sh"
    exit 1
  fi
done
echo "Las cuatro imágenes v2 están construidas."

# --- 2. ¿Hay clúster? --------------------------------------------------------
if ! kubectl get nodes >/dev/null 2>&1; then
  echo
  echo "No hay clúster accesible. Arránquelo:"
  echo "  minikube:        minikube start --driver=docker"
  echo "  Docker Desktop:  Settings -> Kubernetes -> Enable Kubernetes"
  exit 1
fi

CONTEXTO="$(kubectl config current-context)"
echo "Contexto de Kubernetes: $CONTEXTO"
echo

# --- 3. Meter las imágenes en el clúster -------------------------------------
case "$CONTEXTO" in
  minikube)
    echo "==> cargando imágenes en minikube (puede tardar un minuto)"
    for img in "${IMAGENES[@]}"; do echo "    $img"; minikube image load "$img"; done
    ;;
  kind-*)
    NOMBRE="${CONTEXTO#kind-}"
    echo "==> cargando imágenes en kind (clúster: $NOMBRE)"
    for img in "${IMAGENES[@]}"; do echo "    $img"; kind load docker-image "$img" --name "$NOMBRE"; done
    ;;
  docker-desktop)
    echo "==> Docker Desktop comparte el almacén de imágenes: no hay que cargar nada."
    ;;
  *)
    echo "==> Contexto '$CONTEXTO' no reconocido. Si los pods quedan en ErrImagePull, cargue las imágenes a mano."
    ;;
esac
echo

# --- 4. Liberar el puerto 30080 si lo ocupa otro Service ---------------------
for svc in catalogo; do
  if kubectl get service "$svc" >/dev/null 2>&1; then
    TIPO="$(kubectl get service "$svc" -o jsonpath='{.spec.type}')"
    if [ "$TIPO" = "NodePort" ]; then
      echo "==> borrando el Service NodePort '$svc' de un laboratorio anterior"
      kubectl delete service "$svc"
      echo
    fi
  fi
done

# --- 5. ¿Está metrics-server? -----------------------------------------------
# El autoescalado no funciona sin él. Se avisa ahora, no cuando falle.
echo "==> comprobando metrics-server (lo necesita el autoescalado)"
if kubectl top nodes >/dev/null 2>&1; then
  echo "    disponible"
  HAY_METRICAS=1
else
  echo "    NO disponible. El HorizontalPodAutoscaler se aplicará pero no actuará."
  echo "    Para habilitarlo:"
  echo "      minikube:  minikube addons enable metrics-server"
  echo "      otros:     kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
  HAY_METRICAS=0
fi
echo

# --- 6. Aplicar los manifiestos ----------------------------------------------
echo "==> aplicando manifiestos"
kubectl apply -f k8s/00-ajustes.yaml
kubectl apply -f k8s/00-secreto.yaml
kubectl apply -f k8s/01-contador.yaml
kubectl apply -f k8s/02-catalogo.yaml
kubectl apply -f k8s/03-pedidos.yaml
kubectl apply -f k8s/04-puerta.yaml
kubectl apply -f k8s/05-autoescalado.yaml
echo

# --- 7. Esperar --------------------------------------------------------------
echo "==> esperando a que los cuatro servicios estén listos"
for d in contador catalogo pedidos puerta; do
  printf '    %-10s ... ' "$d"
  if kubectl rollout status "deployment/$d" --timeout=150s >/dev/null 2>&1; then
    echo "listo"
  else
    echo "NO llegó a estar listo"
    echo "       diagnostique con:  kubectl describe deployment/$d"
  fi
done
echo

# --- 8. Estado ---------------------------------------------------------------
echo "================================================================"
kubectl get pods -o wide
echo
kubectl get services
echo
kubectl get hpa 2>/dev/null || true
echo
echo "================================================================"
echo "CÓMO ENTRAR AL SISTEMA"
echo
case "$CONTEXTO" in
  docker-desktop) echo "  curl http://localhost:30080/health" ;;
  minikube)       echo "  minikube service puerta --url   # y use esa dirección" ;;
  *)              echo "  Pruebe:  curl http://localhost:30080/health" ;;
esac
echo
echo "  Método universal, funciona en cualquier clúster:"
echo "      kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh"
echo "      curl http://puerta:8080/api/productos"
echo
echo "SIGUIENTE PASO"
echo "  bash medir.sh     # recoge métricas y consumo real"
if [ "$HAY_METRICAS" -eq 0 ]; then
  echo
  echo "  (medir.sh funcionará a medias sin metrics-server: dará las métricas"
  echo "   de la aplicación pero no el consumo de CPU y memoria)"
fi
echo
echo "Para borrar todo:  kubectl delete -f k8s/"
