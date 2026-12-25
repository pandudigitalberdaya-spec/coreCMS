#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="${PKG_DIR:-${PWD}/dist/corecms-release}"
OUT_ZIP="${OUT_ZIP:-${PWD}/dist/corecms-v1.0.0-tole-subarkah.zip}"

rm -rf "$PKG_DIR"
mkdir -p \
  "$(dirname "$OUT_ZIP")" \
  "$PKG_DIR/public" \
  "$PKG_DIR/bin" \
  "$PKG_DIR/storage/cache" \
  "$PKG_DIR/storage/logs"

cat > "$PKG_DIR/.env.example" <<'ENVEOF'
APP_NAME=CoreCMS
APP_ENV=production
APP_URL=https://cms.example.com
DB_HOST=127.0.0.1
DB_NAME=corecms
DB_USER=corecms_user
DB_PASS=
AUDIT_SPIKE_WEBHOOK_URL=
AUDIT_SPIKE_THRESHOLD=20
ENVEOF

cat > "$PKG_DIR/public/.htaccess" <<'HTEOF'
<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteRule (^|/)\.(?!well-known/) - [F,L]
  RewriteRule ^storage/logs/audit\.log$ - [F,L]
</IfModule>

<FilesMatch "^\.(env|git|htaccess)">
  Require all denied
</FilesMatch>
HTEOF

cat > "$PKG_DIR/public/index.php" <<'PHPEOF'
<?php
header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: SAMEORIGIN');
header('Referrer-Policy: strict-origin-when-cross-origin');
echo json_encode([
    'app' => 'CoreCMS',
    'developer' => 'Tole Subarkah',
    'status' => 'ok',
]);
PHPEOF

cat > "$PKG_DIR/public/healthz.php" <<'HLEOF'
<?php
http_response_code(200);
header('Content-Type: text/plain; charset=utf-8');
echo "OK\n";
HLEOF

cat > "$PKG_DIR/bin/smoke-test.sh" <<'SMEOF'
#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${BASE_URL:-http://127.0.0.1:8080}"

code="$(curl -s -o /dev/null -w '%{http_code}' "${BASE_URL}/healthz.php")"
echo "healthz -> HTTP $code"
test "$code" -eq 200

for path in "/.env" "/storage/logs/audit.log"; do
  pcode="$(curl -s -o /dev/null -w '%{http_code}' "${BASE_URL}${path}")"
  echo "${path} -> HTTP $pcode"
done
SMEOF

chmod +x "$PKG_DIR/bin/smoke-test.sh"
(cd "$PKG_DIR" && zip -qr "$OUT_ZIP" .)
sha256sum "$OUT_ZIP" > "${OUT_ZIP}.sha256"
echo "ZIP siap: $OUT_ZIP"
