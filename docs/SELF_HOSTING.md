# Private self-hosting · proposed v0.1.0

Preparation only. No host configuration, public DNS, firewall, service
installation or deployment was performed. Keep the proxy closed until the
restore, identity, isolation and browser checks below pass. This is a
single-host demonstration with a maintenance window for upgrades.

## Target and prerequisites

Use a compatible x86-64 Linux host with systemd, an unprivileged local service
account named stockroom, a separately managed PostgreSQL 16 cluster,
matching 16.x client tools, Caddy 2 and a private DNS name with a trusted
TLS certificate. Examples reserve stockroom.example for the private name
and 192.0.2.10 for the private interface address. Replace both consistently
with owner-approved values. No public DNS or Internet-facing listener is
required. Prefer a private VPN or LAN restricted to approved devices.

The build machine needs the [verified SDKs](SETUP.md), native toolchain
and network access to their package sources. The target needs a compatible
glibc and Linux native libraries for the complete Dart CLI bundle, including
Argon2. It does not need Flutter or Dart installed. Check uname -m, ldd
--version and ldd on bin/main and each bundled .so on the target. Build on
a compatible Linux baseline and smoke-test before switching versions.
Do not substitute dart compile exe. [Dart CLI bundles](https://dart.dev/tools/dart-build)
carry native assets. The legacy Dockerfile is outside this tested path.

For planning, start with two CPU cores, 4 GiB available RAM and 10 GiB free
disk plus encrypted backup capacity. These are estimates. The local build
used 19 MiB for the server bundle, 42 MiB for Web and 48 MiB for the tiny
development cluster. Budget for WAL, logs, a second release, a restore copy
and growth. Check df -h, free -h, uptime and thermal behavior under load.
Confirm power availability, suspend settings, network recovery and remote console
access. A reboot can require physical disk unlock before systemd starts.
No unattended boot, availability or capacity guarantee has been tested.

## Build and stage

Use a clean private checkout, the reviewed lockfile and no local runtime
credentials. Run the verification workflow before building. From the root:

```bash
flutter pub get --enforce-lockfile
(cd stockroom_server && serverpod generate)
git status --short
(cd stockroom_server && dart build cli --target bin/main.dart --output build/qa)
(cd stockroom_flutter && flutter build web --release --no-pub --no-web-resources-cdn \
  --dart-define=SERVER_URL=https://stockroom.example/api/)
```

Stage into a new root-owned, read-only version directory, e.g.
`/srv/stockroom/releases/<revision>/`. Keep the old release. Copy only

- the full contents of stockroom_server/build/qa/bundle/ into server/
- stockroom_server/migrations/ and sql/ into server/migrations/ and server/sql/
- scripts/check_schema.sql into server/ and the generated protocol.yaml
  into server/lib/src/generated/protocol.yaml
- the server web/pages, web/static and web/templates under server/web/
- a reviewed copy of [production.yaml](../stockroom_server/config/production.yaml)
  under server/config/production.yaml
- stockroom_flutter/build/web/ into a separate public/ directory.

Serve only public/ through Caddy. Keep application files, backups, logs,
.git, .dart_tool, .serverpod and secrets outside the document root. Record
the revision and checksums. Keep a root-owned current symlink to the
selected release and switch it atomically during maintenance. The build-time
SERVER_URL overrides the localhost asset. Verify actual requests in Chrome.

## Persistent PostgreSQL and secrets

Have the database administrator provision a **new** local cluster or a
dedicated database in an approved cluster with persistent, encrypted storage
owned by postgres, outside the release tree. Do not initialize an existing
data directory. No embedded dataPath in production. Use a private Unix
socket. The tested Dart driver requires the complete socket file path in
production.yaml, whereas psql -h takes its directory. Confirm the path with
SHOW unix_socket_directories and port 5432. Disable TCP on a dedicated
cluster if unused. Restrict local socket access and use peer authentication
for the stockroom OS identity. An example pg_hba.conf rule above broader
rules is `local stockroom stockroom peer`. Preserve administrator access.
See [PostgreSQL peer authentication](https://www.postgresql.org/docs/16/auth-peer.html).

For a new database only, as the database administrator:

```sql
CREATE ROLE stockroom LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE DATABASE stockroom OWNER stockroom TEMPLATE template0;
REVOKE ALL ON DATABASE stockroom FROM PUBLIC;
```

Connect to that database and revoke CREATE on schema public from PUBLIC.
Grant USAGE and CREATE on schema public to stockroom. Its owner privileges
allow migrations, tables, sequences, indexes and trigger functions. This
simple owner arrangement allows DDL at runtime. For more stringent isolation
separate migration and runtime roles after testing Serverpod startup,
sequence privileges and default grants. Never run the server as postgres.
The staging rehearsal used a private disposable socket and dedicated
non-superuser owner. Host peer rules still require verification.

Use a root-only private directory for independent secret material. For example
run this once as an administrator after creating /etc/stockroom mode 0700.
The command refuses to overwrite an existing file. Never paste output values
into documentation, shell history, CI or a Web build.

```bash
python3 - <<'PY'
import os, secrets
os.umask(0o077)
with open('/etc/stockroom/passwords.yaml', 'x') as f:
    print('production:', file=f)
    for key in ('database','serviceSecret','emailSecretHashPepper',
                'jwtRefreshTokenHashPepper','jwtHmacSha512PrivateKey'):
        print(f'  {key}: "{secrets.token_hex(64)}"', file=f)
PY
```

The database setting satisfies the configuration loader. Peer authentication
uses the OS identity. Protect and back up the file separately. Coordinate
rotation of signing keys and peppers with session invalidation and password
recovery. Never reuse the Git history's development values. Avoid inherited
SERVERPOD_* overrides. Use a read-only systemd bind mount for the credentials
file as below. The source file must be readable by the service after the bind
(e.g. root:stockroom mode 0640, parent root-only). Create an empty mount target
in the private release config directory. Never include real values in a bundle.

## Migration and startup order

1. Keep the reverse proxy closed. Back up and test restore first. Stop writes
   and the previous instance. Verify the socket, current_database(), current_user
   and server_version before running SQL. Never run two migrators.
2. Run the proposed service with its normal isolation and the one-time
   ExecStart suffix `--apply-migrations`. Use --mode=production explicitly.
   Serverpod starts listeners during this process. Keep all access blocked.
   Confirm the stockroom row of serverpod_migrations is
   20261218144556982-sales. Stop the migrator, remove that suffix and retain
   the same runtime bundle and credential mapping.
3. From the staged server directory as stockroom, run

```bash
psql -Xw -h /run/postgresql -p 5432 -U stockroom -d stockroom \
  -v ON_ERROR_STOP=1 -f sql/001_catalog_constraints.sql \
  -f sql/002_stock_constraints.sql -f sql/003_sale_constraints.sql \
  -f check_schema.sql
```

4. Compare the result with [expected differences](RELEASE_READINESS.md).
   Stop on unexpected drift. Never use automatic repair to remove the partial
   index or composite foreign keys. Start the normal service and check probes.
5. **Identity gate.** The local provisioning and product seed hooks return
   outside development. There is no approved production bootstrap for an
   owner, workspace, manager and staff. Before any real deployment, implement
   and independently review an operator-only process using Serverpod auth
   administrative APIs, with explicit membership assignment and no plaintext
   passwords in SQL. Never copy the test cluster or run in development mode
   to get accounts. Anonymous registration does not grant membership.

See [Serverpod hosting](https://docs.serverpod.dev/deployments/custom-hosting/hosting-elsewhere)
and [migration semantics](https://docs.serverpod.dev/concepts/database/migrations).
The stock template also includes optional cloud email handlers. The proxy below
excludes registration, password reset, OTP and account discovery. Do not
enable them without a separately reviewed delivery and abuse-control plan.
No cloud storage variables or paid service are needed for the demo.

## Service supervision and private ingress

Example systemd unit for later review. Check actual PostgreSQL unit names.
The server can listen on all interfaces. publicHost is an advertised host,
not a bind restriction. Require working cgroup BPF IP filtering or equivalent
host isolation **before starting**. Verify externally that 8080, 8081, 8082
and 5432 are unreachable. IPAddressDeny with a localhost exception allows the
host proxy to reach loopback. It also blocks outbound nonlocal IP connections.
If host enforcement is uncertain, use a network namespace or isolated VM
and keep ingress closed. Never proxy Insights, management or database ports.

```ini
[Unit]
Description=Stockroom API
After=postgresql.service
Requires=postgresql.service

[Service]
User=stockroom
Group=stockroom
WorkingDirectory=/srv/stockroom/current/server
ExecStart=/srv/stockroom/current/server/bin/main --mode=production --server-id=default
BindReadOnlyPaths=/etc/stockroom/passwords.yaml:/srv/stockroom/current/server/config/passwords.yaml
Restart=on-failure
RestartSec=5
KillSignal=SIGINT
TimeoutStopSec=60
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
UMask=0077
IPAddressDeny=any
IPAddressAllow=localhost

[Install]
WantedBy=multi-user.target
```

Review [systemd resource controls](https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html).
Validate the unit on the target with systemd-analyze verify. Once authorized,
use systemctl daemon-reload, systemctl start stockroom and systemctl status
stockroom. Enable boot startup only after restart checks. Inspect journalctl
-u stockroom for startup errors. Limit retention, restrict readers and exclude
request bodies, cookies, auth headers and tokens. Session logging is disabled
in the production template. Framework warnings can still contain identifiers.

Example Caddyfile for a **dedicated private instance**, using an existing
trusted private certificate. Disable automatic HTTP redirects and public
certificate issuance. Restrict access to the approved interface and users.
Keep the Caddy admin interface local. Preserve the browser Origin, cookie
headers and Serverpod base-path marker. Check both IPv4 and IPv6 behavior.

```caddyfile
{
    auto_https off
}
https://stockroom.example {
    bind 192.0.2.10
    tls /etc/caddy/stockroom.crt /etc/caddy/stockroom.key
    header X-Content-Type-Options nosniff
    header Referrer-Policy no-referrer
    handle_path /api/* {
        @rpc {
            method POST
            path /emailIdp/login /jwtRefresh/refreshAccessToken /serverpod_auth_core.status/isSignedIn /serverpod_auth_core.status/signOutDevice /session/me /dashboard/summary /product/list /product/get /product/create /product/update /product/archive /stock/history /stock/receive /stock/adjust /sale/list /sale/get /sale/create /report/sales /report/exportSales
        }
        route {
            reverse_proxy @rpc 127.0.0.1:8080
            respond 404
        }
    }
    handle {
        root * /srv/stockroom/current/public
        header Cache-Control "no-cache"
        file_server
    }
}
```

Validate with caddy validate and inspect caddy adapt before activation.
Use a route block around the matcher proxy and fallback if necessary to
preserve proxy-before-response ordering. Require the proxy to pass only
the listed RPCs. Confirm route names against generated clients after upgrades.
See [Caddy reverse proxy](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy).
The Flutter client uses hash navigation. No SPA fallback into API paths.
The browser origin is exactly https://stockroom.example, with no trailing
slash or port suffix. The API prefix is /api/. Do not add wildcard CORS.
The production template sets Secure, SameSite=Lax and a host-only cookie.
Serverpod JWT mode keeps the access token in memory and the refresh token
in an HttpOnly cookie scoped to the refresh route. Check the actual cookie
path and rotation after reload. See [Serverpod web authentication](https://docs.serverpod.dev/concepts/authentication/web-authentication)
and [OWASP session guidance](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html).

From the host check GET http://127.0.0.1:8080/livez, /startupz and /readyz
for HTTP 200. Keep these private. From an approved browser verify HTTPS,
no mixed content, login, reload, sign-out, staff denial, report download
and a server restart. Check a disallowed origin and credential-free requests.
Inspect network traffic for external font requests, including rupee glyphs.
The local CanvasKit build works without network access but fallback fonts
can differ. Rate-limit login at the private access layer before wider access.

## Backup, restore and rollback

Keep encrypted daily backups and a pre-upgrade copy on separate storage.
Monitor age, disk usage and failed jobs. A daily schedule alone risks up to
a day of lost work. Agree retention and recovery objectives before use.
Store the role/grants procedure, application revision, checksums, configuration
and protected secrets independently. Database dumps contain auth material.

Use **matching PostgreSQL major-version tools**. Verify pg_dump --version,
pg_restore --version and SHOW server_version. As stockroom, with a private
backup directory outside the release tree:

```bash
set -e
umask 077
export PGHOST=/run/postgresql PGPORT=5432 PGUSER=stockroom
file="/private/backup/stockroom-$(date -u +%Y%m%dT%H%M%SZ).dump"
pg_dump -w -Fc -f "$file" stockroom
pg_restore --list "$file" >/dev/null
sha256sum "$file" >"$file.sha256"
```

For rehearsal, use a separate isolated instance with the owner role recreated.
Have its administrator create an empty stockroom_restore database owned by
stockroom from template0 and authorize peer access there. Verify target and
checksum first. Run from the matching release's server directory:

```bash
sha256sum -c "$file.sha256"
pg_restore -w -e --single-transaction --no-owner --no-acl -d stockroom_restore "$file"
psql -Xw -d stockroom_restore -f check_schema.sql
```

Verify version, grants, row counts and content hashes for workspace,
membership, product, stock_movement, sale and sale_line, plus historical
receipt totals and balances. Check auth in an isolated environment with the
matching secret file. Never restore over the live database. See
[PostgreSQL SQL dumps](https://www.postgresql.org/docs/16/backup-dump.html).

If the previous release supports the new schema, close ingress, stop the
service, revert the release symlink and config, restart and repeat checks.
Otherwise restore the pre-upgrade archive into a **new** database, switch
the prior release to that verified database and reconcile any intervening
writes before reopening. Keep the original database and failed release
intact for investigation. Never blindly roll back schema or remove constraints.
