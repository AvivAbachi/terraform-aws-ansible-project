FROM nginx:latest

COPY index.html styles.css app.js /usr/share/nginx/html/
COPY config.js.template /etc/nginx/templates/config.js.template

ENV API_BASE_URL=http://localhost:8080
ENV NGINX_ENVSUBST_OUTPUT_DIR=/usr/share/nginx/html

EXPOSE 80
