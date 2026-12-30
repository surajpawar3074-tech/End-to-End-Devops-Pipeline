FROM ubuntu:24.04
RUN apt-get update -y && apt-get upgrade -y && apt-get install -y --no-install-recommends apache2 && rm -rf /var/lib/apt/lists/*
COPY index.html project-detail.html /var/www/html/
COPY css/ /var/www/html/css/
COPY fonts/ /var/www/html/fonts/
COPY images/ /var/www/html/images/
COPY js/ /var/www/html/js/
CMD ["/usr/sbin/apache2ctl", "-D", "FOREGROUND"]
