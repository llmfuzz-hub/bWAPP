FROM php:7.4-apache

# Install dependencies
RUN apt-get update && \
    apt-get install -y \
        zlib1g-dev \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        iputils-ping \
        git \
        curl \
        unzip && \
    rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
# mysql extension is removed in PHP 7.0, so we only install mysqli and pdo_mysql
# gd configuration syntax changed in PHP 7.4
RUN docker-php-ext-configure gd --with-jpeg --with-freetype && \
    docker-php-ext-install gd mysqli pdo pdo_mysql && \
    a2enmod rewrite && \
    echo '<Directory /var/www/html/>' > /etc/apache2/conf-available/override.conf && \
    echo '    AllowOverride All' >> /etc/apache2/conf-available/override.conf && \
    echo '</Directory>' >> /etc/apache2/conf-available/override.conf && \
    a2enconf override

# Install XDebug (latest version compatible with PHP 7.4, which is Xdebug 3)
RUN pecl install xdebug-3.1.6 && \
    docker-php-ext-enable xdebug

# Configure XDebug 3
RUN echo "xdebug.mode=trace,debug" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.start_with_request=yes" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.client_host=host.docker.internal" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.client_port=9003" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.log=/tmp/xdebug.log" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.output_dir=/var/xdebug" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.trace_output_name=trace.%t.%u" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.use_compression=false" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

# Create XDebug output directory and set permissions
RUN mkdir -p /var/xdebug && \
    chmod 777 /var/xdebug

WORKDIR /var/www/html

# Copy application files
COPY bWAPP/ .
COPY entrypoint.sh /entrypoint.sh

# Copy mysql-shim to a system directory to avoid being overwritten by volume mounts
COPY mysql-shim.php /usr/local/lib/php/mysql-shim.php

# Create logs directory if it doesn't exist and set permissions
RUN mkdir -p logs && \
    chown -R www-data:www-data /var/www/html && \
    chmod 777 passwords/ images/ documents/ logs/ && \
    chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
