# puerta v2 — Laboratorio 04
# Arquitecturas cloud y microservicios · IBERO
#
# Igual que en el Laboratorio 03, pero con registro en JSON y el estado de
# nginx expuesto solo hacia dentro del cluster.
#
# Se construye desde la carpeta laboratorio-04, por coherencia con los otros
# tres, aunque este no necesite la biblioteca compartida:
#     docker build -t puerta:2.0 -f puerta/Dockerfile .

FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="puerta"
LABEL org.opencontainers.image.version="2.0"
LABEL org.opencontainers.image.description="Laboratorio 04 · puerta con registro en JSON"

COPY puerta/nginx.conf /etc/nginx/nginx.conf

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=3s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://127.0.0.1:8080/health || exit 1
