# Radiar — Gestão do Espectro
# Imagem leve: Nginx servindo a aplicação web (arquivo único, sem dependências externas)
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="Radiar" \
      org.opencontainers.image.description="Gestão do espectro: rede, mapa, catálogo de antenas, licenciamento e cobrança" \
      org.opencontainers.image.version="1.0.0"

# Configuração do servidor
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/radiar.conf

# Aplicação
COPY app/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/saude || exit 1
