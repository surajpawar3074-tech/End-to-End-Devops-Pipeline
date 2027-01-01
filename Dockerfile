FROM FROM ghcr.io/nginx/nginx-unprivileged:1.30.7-alpine
USER root
RUN apk upgrade --no-cache
COPY index.html project-detail.html /usr/share/nginx/html/
COPY css/ /usr/share/nginx/html/css/
COPY fonts/ /usr/share/nginx/html/fonts/
COPY images/ /usr/share/nginx/html/images/
COPY js/ /usr/share/nginx/html/js/
USER 101
EXPOSE 8080
