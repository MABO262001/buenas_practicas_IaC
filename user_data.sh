#!/bin/bash
# user_data.sh
yum update -y
yum install -y httpd

# Contraseña segura desde parámetro
echo "DB_PASSWORD=${db_password}" > /etc/webserver.conf
chmod 600 /etc/webserver.conf

systemctl start httpd
systemctl enable httpd

echo "<h1>Web Server $(hostname)</h1>" > /var/www/html/index.html