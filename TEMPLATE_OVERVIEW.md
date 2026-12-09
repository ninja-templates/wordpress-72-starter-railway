## Deploy and Host WordPress 7.2 on Railway

WordPress 7.2 "Vince" (released December 8, 2026) on PHP 8.5, backed by MySQL 8.4 LTS. One click gives you a production WordPress with persistent storage, a private database connection, and automatic HTTPS.

## About Hosting WordPress

WordPress powers more than 40% of the web, from personal blogs to WooCommerce stores. This template runs the official WordPress Docker image (7.2 on PHP 8.5, digest-pinned so every deploy is identical) with Apache, and MySQL 8.4 LTS as a separate private service. Your whole site lives on a persistent volume: core files, themes, plugins, uploads, and configuration survive restarts and redeploys. The database is reachable only over Railway private networking, never from the public internet.

Version 7.2 brings the new Ipsum default theme, Notes collaboration with emoji reactions, a refreshed admin interface, browser-side image processing in the Media Library, and PHP 8.6 support.

## Why Deploy WordPress on Railway

You get a real WordPress with none of the shared-hosting compromises: a dedicated MySQL 8.4 LTS database, PHP 8.5, persistent volumes, automatic HTTPS on your Railway domain, and resource-based pricing instead of a fixed hosting plan. Deploys take about a minute, and the database password and salts are generated for you.

## Common Use Cases

- Blogs and personal sites with the new Ipsum theme
- Business and portfolio sites
- WooCommerce stores
- Membership and community sites
- Headless WordPress backends for a separate frontend

## Dependencies for WordPress Hosting

- MySQL 8.4 LTS (included in this template as a private service)
- A Railway volume for the WordPress service and one for MySQL (created automatically)
- No external accounts or API keys required

## What is included

| Service | Image | Role |
| --- | --- | --- |
| WordPress | WordPress 7.2.0 on PHP 8.5 (digest-pinned) | Apache, OPcache, WP-CLI, 128 MB uploads |
| MySQL | mysql:8.4 (digest-pinned) | MySQL 8.4 LTS database, private networking only |

- Persistent volume on `/var/www/html`: core, themes, plugins, uploads, and wp-config survive restarts and redeploys
- Persistent MySQL volume on `/var/lib/mysql`
- Database credentials generated automatically and wired between services
- Healthcheck on `/readme.html` with a 600 second timeout, so deploys report healthy only when WordPress files are in place
- PHP tuned for real sites: 128 MB uploads, 256 MB memory, OPcache on
- WP-CLI installed for maintenance from the service shell
- Login salts generated as template secrets, so sessions stay valid across redeploys
- Site address managed by one variable (WP_PUBLIC_URL), so custom domains need no database edits
- HTTPS through Railway's edge, with WordPress aware of the forwarded protocol

## After you deploy

1. Open your Railway domain as soon as the deploy finishes and complete the WordPress install wizard (site title, admin username, password, email). Do this immediately: until you finish, the first visitor could claim the admin account.
2. Log in at `/wp-admin` and pick a theme. Ipsum, the new 7.2 default, is active out of the box.
3. Add your custom domain in the WordPress service settings and point your DNS as Railway shows. Then set the WP_PUBLIC_URL variable to https://your-domain and redeploy. WordPress uses WP_PUBLIC_URL as its site address, so no database edits are needed.
4. Install plugins from the admin as usual. Everything you add persists on the volume.

## Configuration

| Variable | Value | Notes |
| --- | --- | --- |
| WORDPRESS_DB_HOST | private MySQL host and port | Wired automatically |
| WORDPRESS_DB_NAME | wordpress | Wired automatically |
| WORDPRESS_DB_USER | wordpress | Wired automatically |
| WORDPRESS_DB_PASSWORD | generated | Wired automatically |
| WORDPRESS_TABLE_PREFIX | wp_ | Change before first install if you want a custom prefix |
| PORT | 80 | Apache port, pinned for Railway networking |
| WP_PUBLIC_URL | https://your Railway domain | Public site address. Change it to your custom domain and redeploy |

No variables need your input. The site address is managed by WP_PUBLIC_URL, so the WordPress Address fields in Settings, General are locked by design. To tune PHP (upload size, memory), add a `.user.ini` file in `/var/www/html` through a plugin or the theme editor. To add wp-config constants, extend `WORDPRESS_CONFIG_EXTRA` and keep the WP_HOME and WP_SITEURL lines it ships with.

## Honest scope

- Single WordPress instance, no load balancing or object cache. Add Redis later if traffic grows.
- No automatic backups are included. Use a backup plugin (for example UpdraftPlus) with external storage, or export from the admin.
- WordPress core updates: minor security releases apply automatically inside WordPress and persist on the volume. Major version upgrades ship as template image updates; redeploy after updating the image to move PHP or MySQL versions.
- Email: WordPress sends mail through PHP mail(), which Railway does not provide. Install an SMTP plugin with your own provider for password resets and notifications.
- The install wizard claim window in step 1 above is real. Finish setup right after deploying.

## Status

Live-tested on Railway before publishing: fresh deploy, install wizard completed, admin login, post published, media uploaded, restart persistence verified for content, uploads, and database rows. The WP_PUBLIC_URL site-address override was verified live on December 9, 2026: changing the variable and redeploying moved every WordPress-generated URL to the new address with no database edit, and restoring it brought the site back.

## WordPress Resources

- [WordPress Documentation](https://wordpress.org/documentation/)
- [Learn WordPress](https://learn.wordpress.org/)
- [Theme Directory](https://wordpress.org/themes/)
- [Plugin Directory](https://wordpress.org/plugins/)
- [WordPress Releases](https://wordpress.org/download/releases/)

## FAQ

**How much does it cost to run?**
Railway bills for the resources you use. A small WordPress with MySQL typically runs about $5 to $10 per month on the Hobby plan, which includes $5 of usage. Traffic and media storage move the number.

**Is the database exposed to the internet?**
No. MySQL has no public domain and no TCP proxy in this template. Only the WordPress service can reach it, over private networking.

**Can I use my own domain?**
Yes. Add it in the WordPress service settings, point your DNS as Railway shows, then set WP_PUBLIC_URL to https://your-domain and redeploy. WordPress picks the new address up from that variable; there is nothing to change in the database.

**How do I update WordPress?**
Minor updates apply automatically. For a new major version, this template's image is updated and tested; redeploy your WordPress service to pick it up. Your content and settings stay on the volume.

**Can I run WooCommerce?**
Yes. Install WooCommerce from the plugin directory. For a busy store, consider adding Redis object caching and a backup plugin.

**Where are my uploads stored?**
On the WordPress volume under `wp-content/uploads`. They persist across restarts and redeploys. For very large media libraries, an S3 offload plugin keeps the volume small.
