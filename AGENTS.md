# WordPress 7.2 Starter — house rules

- Stack: WordPress 7.2.0 on PHP 8.5 (official `wordpress:7.2-php8.5-apache`, digest-pinned), MySQL 8.4 LTS (official `mysql:8.4`, digest-pinned). Two services, private networking only between them.
- Volume: WordPress mounts `/var/www/html` (full site: core, wp-content, wp-config). The image entrypoint seeds WordPress core on first boot; user updates persist on the volume. MySQL mounts `/var/lib/mysql`.
- Never claim a capability the live test did not prove. Version statements must match the pinned digests; update them the same day a pin moves.
- Pins: WordPress `wordpress:7.2-php8.5-apache@sha256:ff285a7f8562c1bbfeb00e1a33353fa86d1608df6cbe45dd6055e65d2afb7594`, MySQL `mysql:8.4@sha256:32e5836cf9530d670b55a27114f647c7d6bca27efacb87b47f83b41e7362c378`. A patch watch covers both (WP 7.2.x, MySQL 8.4.x, PHP 8.5.x).
- MySQL line decision (Ahmed, 2026-12-09): stay on 8.4 LTS. MySQL 9.7.4.1 (Innovation) was considered and declined for this template: Innovation releases carry short support windows and quarterly bump pressure, and WordPress uses no 9.x-only features. Do not move this template to the Innovation track without his explicit call.
- Site address (v2, 2026-12-09): `WP_PUBLIC_URL` defaults to `https://${{RAILWAY_PUBLIC_DOMAIN}}`; `WORDPRESS_CONFIG_EXTRA` defines WP_HOME/WP_SITEURL from it via getenv_docker. Custom domain = set WP_PUBLIC_URL + redeploy; Settings > General URL fields are locked by design. MySQL carries `RAILWAY_DEPLOYMENT_DRAINING_SECONDS=60`.
- Healthcheck: `/readme.html` (static file seeded with core; answers before and after install), `RAILWAY_HEALTHCHECK_TIMEOUT_SEC=600`, networking port 80.
- Apache MPM (learned live 2026-12-09): the PHP 8.5 apache base can enable mpm_event alongside mpm_prefork; Apache then dies with AH00534 "More than one MPM loaded" and the healthcheck never passes. The Dockerfile forces mpm_prefork only and gates the build on `apache2ctl configtest` plus exactly one loaded MPM. Keep that gate on every base bump.
- First-boot claim window: the first visitor completes the WordPress install wizard. The overview must tell deployers to finish setup immediately after deploy.
- Secrets: MySQL passwords are template-generated `secret()` expressions. Never commit real credentials.
- Image-based template: the Composer is the live mechanism. Repo files are the record; keep them in sync after Composer edits.
