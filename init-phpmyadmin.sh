#!/bin/bash
cd "$(dirname "$0")"

if [ -f /etc/phpmyadmin/.pma-initialized ]; then
  exit 0
fi

mv /etc/phpmyadmin/conf.d/default.php /etc/phpmyadmin/config.user.inc.php

pma_password=$(LC_ALL=C tr -dc 'A-Za-z0-9!~._*-' </dev/urandom | head -c 128; echo)
sed -i "s/\$cfg\['Servers'\]\[\$i\]\['controlpass'\] = 'pmapass';/\$cfg\['Servers'\]\[\$i\]\['controlpass'\] = '$pma_password';/" /etc/phpmyadmin/config.user.inc.php
mariadb -h $PMA_HOST -u $PMA_USER -p"$PMA_PASSWORD" -e "CREATE USER 'pma'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('$pma_password'); GRANT SELECT, INSERT, UPDATE, DELETE ON \`phpmyadmin\`.* TO 'pma'@'%';"
mariadb -h $PMA_HOST -u $PMA_USER -p"$PMA_PASSWORD" < /var/www/html/sql/create_tables.sql

touch /etc/phpmyadmin/.pma-initialized