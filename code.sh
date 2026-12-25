cat <<'EOF' > /tmp/build-corecms.sh
#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="${HOME}/corecms-release"
OUT_ZIP="${HOME}/corecms-v1.0.0-tole-subarkah.zip"

rm -rf "$PKG_DIR"
mkdir -p "$PKG_DIR/public" "$PKG_DIR/bin" "$PKG_DIR/storage/cache" "$PKG_DIR/storage/logs"

cat > "$PKG_DIR/.env.example" <<'ENVEOF'
APP_NAME=CoreCMS
APP_ENV=production
APP_URL=https://cms.example.com
DB_HOST=127.0.0.1
DB_NAME=corecms
DB_USER=corecms_user
DB_PASS=
ENVEOF

cat > "$PKG_DIR/public/index.php" <<'PHPEOF'
<?php
header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: SAMEORIGIN');
header('Referrer-Policy: strict-origin-when-cross-origin');
echo json_encode(['app' => 'CoreCMS', 'developer' => 'Tole Subarkah', 'status' => 'ok']);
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
curl -fsS "${BASE_URL}/healthz.php" >/dev/null
echo "healthz OK"
SMEOF
chmod +x "$PKG_DIR/bin/smoke-test.sh"

(cd "$PKG_DIR" && zip -qr "$OUT_ZIP" .)
sha256sum "$OUT_ZIP" > "${OUT_ZIP}.sha256"
echo "ZIP siap: $OUT_ZIP"
EOF
bash /tmp/build-corecms.sh
