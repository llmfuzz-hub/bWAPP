FROM php:5.6-apache

# Configure APT to use archived repositories for Debian Stretch
RUN echo "deb http://archive.debian.org/debian stretch main" > /etc/apt/sources.list && \
    echo "deb http://archive.debian.org/debian-security stretch/updates main" >> /etc/apt/sources.list && \
    apt-get update && \
    apt-get install -y --force-yes \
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
# Note: libzip-dev is removed as it might be problematic on old Debian. bWAPP doesn't strictly require it.
RUN docker-php-ext-configure gd --with-jpeg-dir=/usr/include/ --with-freetype-dir=/usr/include/ && \
    docker-php-ext-install gd mysql mysqli pdo pdo_mysql && \
    a2enmod rewrite

# Install XDebug 2.5.5 (compatible with PHP 5.6)
RUN pecl install xdebug-2.5.5 && \
    docker-php-ext-enable xdebug

# Configure XDebug 2
# Note: XDebug 2 configuration is different from XDebug 3
RUN echo "xdebug.remote_enable=1" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.remote_autostart=1" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.remote_host=host.docker.internal" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.remote_port=9003" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini && \
    echo "xdebug.remote_log=/tmp/xdebug.log" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

WORKDIR /var/www/html

# Copy application files
COPY bWAPP/ .
COPY entrypoint.sh /entrypoint.sh

# Create logs directory if it doesn't exist and set permissions
RUN mkdir -p logs && \
    chown -R www-data:www-data /var/www/html && \
    chmod 777 passwords/ images/ documents/ logs/ && \
    chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
