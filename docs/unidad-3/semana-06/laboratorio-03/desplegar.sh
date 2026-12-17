#!/usr/bin/env bash
# Laboratorio 03 — Despliega el sistema completo en el clúster
# Arquitecturas cloud y microservicios · IBERO
#
# Uso:  bash desplegar.sh
#
# Se puede invocar desde cualquier carpeta. Antes hay que haber construido las
# imágenes con `bash construir.sh`.

set -euo pipefail

CARPETA="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$CARPETA"
echo "Carpeta de trabajo: $CARPETA"
echo

IMAGENES=(servicio-contador:1.0 servicio-catalogo:2.0 servicio-pedidos:2.0 puerta:1.0)

# --- 1. ¿Están las imágenes? -------------------------------------------------
for img in "${IMAGENES[@]}"; do
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    echo "FALTA la imagen $img."
    echo "Ejecute primero:  bash construir.sh"
    exit 1
  fi
done
echo "Las cuatro imágenes están construidas."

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
# El clúster NO ve las imágenes de su Docker local: son dos almacenes distintos.
# Cómo pasarlas depende del tipo de clúster.
case "$CONTEXTO" in
  minikube)
    echo "==> cargando imágenes en minikube (puede tardar un minuto)"
    for img in "${IMAGENES[@]}"; do
      echo "    $img"
      minikube image load "$img"
    done
    ;;
  kind-*)
    NOMBRE="${CONTEXTO#kind-}"
    echo "==> cargando imágenes en kind (clúster: $NOMBRE)"
    for img in "${IMAGENES[@]}"; do
      echo "    $img"
      kind load docker-image "$img" --name "$NOMBRE"
    done
    ;;
  docker-desktop)
    echo "==> Docker Desktop comparte el almacén de imágenes: no hay que cargar nada."
    ;;
  *)
    echo "==> Contexto '$CONTEXTO' no reconocido."
    echo "    Si los pods quedan en ErrImagePull, cargue las imágenes a mano."
    ;;
esac
echo

# --- 4. Quitar el Service del Laboratorio 02 ---------------------------------
# Usaba el mismo NodePort 30080 que ahora necesita la puerta. Si sigue ahí, el
# despliegue falla con un conflicto de puerto.
if kubectl get service catalogo >/dev/null 2>&1; then
  TIPO="$(kubectl get service catalogo -o jsonpath='{.spec.type}')"
  if [ "$TIPO" = "NodePort" ]; then
    echo "==> borrando el Service NodePort del Laboratorio 02 (ocupaba el 30080)"
    kubectl delete service catalogo
    echo
  fi
fi

# --- 5. Aplicar los manifiestos ----------------------------------------------
# En orden: primero la configuración, después los servicios de los que otros
# dependen, y la puerta al final.
echo "==> aplicando manifiestos"
kubectl apply -f k8s/00-secreto.yaml
kubectl apply -f k8s/00-ajustes.yaml
kubectl apply -f k8s/01-contador.yaml
kubectl apply -f k8s/02-catalogo.yaml
kubectl apply -f k8s/03-pedidos.yaml
kubectl apply -f k8s/04-puerta.yaml
echo

# --- 6. Esperar a que todo esté listo ----------------------------------------
echo "==> esperando a que los cuatro servicios estén listos"
for d in contador catalogo pedidos puerta; do
  echo -n "    $d ... "
  if kubectl rollout status "deployment/$d" --timeout=120s >/dev/null 2>&1; then
    echo "listo"
  else
    echo "NO llegó a estar listo"
    echo "       diagnostique con:  kubectl describe deployment/$d"
  fi
done
echo

# --- 7. Estado y cómo entrar -------------------------------------------------
echo "================================================================"
kubectl get pods -o wide
echo
kubectl get services
echo
echo "================================================================"
echo "CÓMO ENTRAR AL SISTEMA"
echo
case "$CONTEXTO" in
  docker-desktop)
    echo "  curl http://localhost:30080/health"
    echo "  curl http://localhost:30080/api/productos"
    ;;
  minikube)
    echo "  minikube no publica el NodePort en localhost. Pida la dirección:"
    echo "      minikube service puerta --url"
    echo "  y use la que le devuelva."
    ;;
  *)
    echo "  Pruebe:  curl http://localhost:30080/health"
    ;;
esac
echo
echo "  Método universal, funciona en cualquier clúster:"
echo "      kubectl run probador --rm -it --image=curlimages/curl --restart=Never -- sh"
echo "      # y dentro:"
echo "      curl http://puerta:8080/api/productos"
echo
echo "Para borrar todo:   kubectl delete -f k8s/"
echo "Para empezar de cero: ./reiniciar.sh   (borra ademas restos de otros intentos)"
