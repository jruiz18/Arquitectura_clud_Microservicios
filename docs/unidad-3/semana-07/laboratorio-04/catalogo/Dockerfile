# servicio-catalogo v2 — Laboratorio 04
# Arquitecturas cloud y microservicios · IBERO
#
# ATENCION: EL CONTEXTO DE CONSTRUCCION CAMBIA RESPECTO AL LABORATORIO 03
# ----------------------------------------------------------------------
# En el Laboratorio 03 se construia asi, con la carpeta del servicio como
# contexto:
#     docker build -t servicio-catalogo:1.0 catalogo
#
# Ahora hay que construir asi, desde la carpeta laboratorio-04:
#     docker build -t servicio-catalogo:2.0 -f catalogo/Dockerfile .
#
# El punto final es el contexto; el -f dice donde esta el Dockerfile.
#
# POR QUE. Docker solo puede copiar archivos que esten DENTRO del contexto de
# construccion. Este servicio necesita `comun/observabilidad.py`, que esta
# fuera de su carpeta. Con el contexto puesto en `catalogo`, ese COPY fallaria
# con "file not found", por mas que el archivo exista en el disco.
#
# Es la razon de ser del archivo .dockerignore que acompana a este laboratorio:
# con un contexto mas amplio, hay que excluir lo que no debe entrar en la imagen.

FROM python:3.12-slim

LABEL org.opencontainers.image.title="servicio-catalogo"
LABEL org.opencontainers.image.version="2.0"
LABEL org.opencontainers.image.description="Laboratorio 04 · con observabilidad"

WORKDIR /app

RUN useradd --create-home --shell /bin/bash appuser

# La biblioteca compartida PRIMERO. Cambia menos a menudo que el codigo del
# servicio, asi que puesta antes aprovecha mejor la cache de capas de Docker:
# al modificar app.py, esta capa no se reconstruye.
COPY comun/observabilidad.py /app/observabilidad.py
COPY catalogo/app.py /app/app.py

ENV PUERTO=8000
ENV PYTHONUNBUFFERED=1

EXPOSE 8000

USER appuser

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request,os,sys; u='http://127.0.0.1:'+os.environ.get('PUERTO','8000')+'/health'; sys.exit(0 if urllib.request.urlopen(u).status==200 else 1)"

CMD ["python", "-u", "app.py"]
