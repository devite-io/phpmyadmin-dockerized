FROM phpmyadmin:apache

RUN apt update && apt install -y unzip mariadb-client curl && rm -rf /var/lib/apt/lists/*

RUN curl -O https://files.phpmyadmin.net/themes/darkwolf/5.2/darkwolf-5.2.zip
RUN rm -rf /var/www/html/themes/*/ && unzip darkwolf-5.2.zip -d /var/www/html/themes/ && rm darkwolf-5.2.zip

COPY --chown=www-data:www-data --chmod=644 config.inc.php /etc/phpmyadmin/conf.d/default.php

COPY --chown=www-data:www-data --chmod=644 init-phpmyadmin.sh /docker-entrypoint.d/
RUN sed -i 's|exec "$@"|bash /docker-entrypoint.d/init-phpmyadmin.sh\nexec "$@"|' /docker-entrypoint.sh