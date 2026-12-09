FROM wordpress:7.2-php8.5-apache@sha256:ff285a7f8562c1bbfeb00e1a33353fa86d1608df6cbe45dd6055e65d2afb7594

# PHP tuning for real WordPress use: media uploads, memory, opcache.
COPY php-wordpress.ini /usr/local/etc/php/conf.d/php-wordpress.ini

# WP-CLI for admin and maintenance tasks.
RUN curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp \
 && wp --info --allow-root | head -n 3

# Build gate: fail the build if the claimed runtime is absent.
RUN php -v | grep -q "PHP 8.5" \
 && php -m | grep -qi "^Zend OPcache$" \
 && test -f /usr/src/wordpress/wp-includes/version.php \
 && grep -q "wp_version = '7.2" /usr/src/wordpress/wp-includes/version.php
