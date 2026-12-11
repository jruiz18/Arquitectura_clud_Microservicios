# puerta — Laboratorio 03
# Arquitecturas cloud y microservicios · IBERO
#
# La puerta no tiene código propio: es nginx con una configuración. Ese es el
# punto del patrón: la pieza que encamina no implementa lógica de negocio.
#
# `nginx:1.27-alpine` fija la versión a propósito. Usar `nginx:latest` haría que
# la imagen cambiara bajo sus pies entre una construcción y la siguiente, y que
# el laboratorio de hoy no fuera reproducible mañana.

FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="puerta"
LABEL org.opencontainers.image.description="Laboratorio 03 · puerta de entrada única (API Gateway)"

# Se reemplaza la configuración por omisión por la nuestra.
COPY nginx.conf /etc/nginx/nginx.conf

# 8080 y no 80: un puerto por encima de 1024 no necesita privilegios de root.
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=3s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://127.0.0.1:8080/health || exit 1
