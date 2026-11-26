# Laboratorio 01 — Imagen del servicio de catálogo
# Arquitecturas cloud y microservicios · IBERO

# 1. Imagen base. La etiqueta "slim" reduce el tamaño final.
#    Se fija una versión concreta: una imagen reproducible nunca usa "latest".
FROM python:3.12-slim

# 2. Metadatos de la imagen.
LABEL org.opencontainers.image.title="servicio-catalogo"
LABEL org.opencontainers.image.description="Microservicio de ejemplo del Laboratorio 01"

# 3. Directorio de trabajo dentro del contenedor.
WORKDIR /app

# 4. Usuario sin privilegios. Un contenedor no debe ejecutarse como root.
RUN useradd --create-home --shell /bin/bash appuser

# 5. Código de la aplicación.
#    Se copia después de crear el usuario para aprovechar la caché de capas:
#    si solo cambia app.py, las capas anteriores no se reconstruyen.
COPY app.py /app/app.py

# 6. Configuración por variables de entorno, no incrustada en el código.
ENV PUERTO=8000
ENV PYTHONUNBUFFERED=1

# 7. Puerto que el contenedor expone (documentativo; no publica nada por sí solo).
EXPOSE 8000

USER appuser

# 8. Comprobación de salud que el motor de contenedores usa para saber
#    si el proceso está realmente atendiendo peticiones.
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request,os,sys; u='http://127.0.0.1:'+os.environ.get('PUERTO','8000')+'/health'; sys.exit(0 if urllib.request.urlopen(u).status==200 else 1)"

# 9. Proceso principal. El contenedor vive mientras este proceso viva.
CMD ["python", "-u", "app.py"]
