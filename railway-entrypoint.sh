#!/bin/sh
set -e
# Self-heal Apache MPM state on every start. Live test 2026-12-09: first
# start was clean, later starts in the same container died with AH00534
# "More than one MPM loaded". Force exactly mpm_prefork before Apache runs.
rm -f /etc/apache2/mods-enabled/mpm_event.load /etc/apache2/mods-enabled/mpm_event.conf \
      /etc/apache2/mods-enabled/mpm_worker.load /etc/apache2/mods-enabled/mpm_worker.conf
a2enmod mpm_prefork >/dev/null 2>&1 || true
echo "MPM state: $(ls /etc/apache2/mods-enabled | grep -i mpm | tr '\n' ' ')"
apache2ctl configtest
exec docker-entrypoint.sh "$@"
