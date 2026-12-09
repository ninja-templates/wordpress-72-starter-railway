FROM wordpress:7.2-php8.5-apache@sha256:ff285a7f8562c1bbfeb00e1a33353fa86d1608df6cbe45dd6055e65d2afb7594

# PHP tuning for real WordPress use: media uploads, memory, opcache.
COPY php-wordpress.ini /usr/local/etc/php/conf.d/php-wordpress.ini

# Apache must run exactly one MPM. The PHP 8.5 apache base can ship
# mpm_event enabled alongside mpm_prefork, which Apache rejects with
# AH00534 "More than one MPM loaded" (seen live 2026-12-09). Force prefork.
RUN a2dismod mpm_event mpm_worker 2>/dev/null || true; \
    a2enmod mpm_prefork; \
    apache2ctl configtest; \
    test "$(apache2ctl -M 2>/dev/null | grep -c mpm_)" = "1"

# WP-CLI for admin and maintenance tasks.
RUN curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp \
 && wp --info --allow-root | head -n 3

# Runtime entrypoint wrapper: re-forces the single-MPM state on every start.
COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
RUN chmod +x /usr/local/bin/railway-entrypoint.sh
ENTRYPOINT ["railway-entrypoint.sh"]
CMD ["apache2-foreground"]

# Build gate: fail the build if the claimed runtime is absent.
RUN php -v | grep -q "PHP 8.5" \
 && php -m | grep -qi "^Zend OPcache$" \
 && test -f /usr/src/wordpress/wp-includes/version.php \
 && grep -q "wp_version = '7.2" /usr/src/wordpress/wp-includes/version.php
