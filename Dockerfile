FROM debian:bookworm-slim

# Instalar dependencias necesarias
RUN apt-get update && \
    apt-get install -y \
    wget \
    unzip \
    nginx \
    qrencode \
    uuid-runtime \
    ca-certificates && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Descargar e instalar Xray-core (última versión)
RUN wget -O /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip && \
    unzip /tmp/xray.zip -d /usr/local/bin/ && \
    chmod +x /usr/local/bin/xray && \
    rm /tmp/xray.zip

# Crear directorios necesarios
RUN mkdir -p /etc/xray /wwwroot /var/log/xray

# Copiar archivos de configuración
COPY config.json /etc/xray/config.json
COPY nginx.conf /etc/nginx/sites-available/default
COPY entrypoint.sh /entrypoint.sh
COPY index.html /wwwroot/index.html

# Dar permisos de ejecución
RUN chmod +x /entrypoint.sh

# Exponer puerto
EXPOSE 10000

# Comando de inicio
CMD ["/entrypoint.sh"]