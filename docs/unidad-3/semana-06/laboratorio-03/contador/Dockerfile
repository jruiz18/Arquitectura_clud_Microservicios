# servicio-contador — Laboratorio 03
# Arquitecturas cloud y microservicios · IBERO
#
# Mismo patrón que el Dockerfile del Laboratorio 01: imagen base oficial,
# usuario sin privilegios, sin dependencias que instalar.

FROM python:3.12-slim

LABEL org.opencontainers.image.title="servicio-contador"
LABEL org.opencontainers.image.description="Laboratorio 03 · comunicación entre microservicios"

WORKDIR /app

# Un usuario sin privilegios. Si alguien se cuela en el contenedor, no es root.
RUN useradd --create-home --shell /bin/bash appuser

COPY app.py /app/app.py

ENV PUERTO=8000
ENV PYTHONUNBUFFERED=1

EXPOSE 8000

USER appuser

# La sonda interna del contenedor. Kubernetes usa las suyas (readiness y
# liveness, en el manifiesto); esta sirve cuando se corre con docker a secas.
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request,os,sys; u='http://127.0.0.1:'+os.environ.get('PUERTO','8000')+'/health'; sys.exit(0 if urllib.request.urlopen(u).status==200 else 1)"

CMD ["python", "-u", "app.py"]
