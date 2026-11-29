#!/usr/bin/env bash
# Google Search Console MCP sunucusu başlatıcısı (@appsyogi/gsc-mcp-server).
#
# Kimlik bilgisi (service account) şu iki yoldan biriyle verilir:
#   GSC_SERVICE_ACCOUNT_JSON  service account anahtarının JSON içeriği
#   GSC_SERVICE_ACCOUNT_PATH  anahtar dosyasının yolu
# İsteğe bağlı:
#   GSC_SCOPE                 readonly (varsayılan) | full (sitemap gönderme, URL inspection)
#   GSC_DEFAULT_PROPERTY      ör. sc-domain:ornek.com veya https://ornek.com/
#
# Hiçbiri yoksa ve ~/.config/gsc-mcp/config.json zaten varsa (yerelde `gsc-mcp init`
# ile OAuth kurulmuşsa) o yapılandırma olduğu gibi kullanılır.
set -euo pipefail

PKG="@appsyogi/gsc-mcp-server@0.2.4"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gsc-mcp"
SCOPE="${GSC_SCOPE:-readonly}"

key_path=""
if [[ -n "${GSC_SERVICE_ACCOUNT_JSON:-}" ]]; then
  mkdir -p "$CONFIG_DIR"
  chmod 700 "$CONFIG_DIR"
  key_path="$CONFIG_DIR/service-account.json"
  (umask 077; printf '%s' "$GSC_SERVICE_ACCOUNT_JSON" > "$key_path")
elif [[ -n "${GSC_SERVICE_ACCOUNT_PATH:-}" ]]; then
  key_path="$GSC_SERVICE_ACCOUNT_PATH"
fi

if [[ -n "$key_path" ]]; then
  mkdir -p "$CONFIG_DIR"
  node -e '
    const [file, keyPath, scope, prop] = process.argv.slice(1);
    const cfg = { clientId: "", clientSecret: "", scope, authType: "service-account", serviceAccountPath: keyPath };
    if (prop) cfg.defaultProperty = prop;
    require("fs").writeFileSync(file, JSON.stringify(cfg, null, 2), { mode: 0o600 });
  ' "$CONFIG_DIR/config.json" "$key_path" "$SCOPE" "${GSC_DEFAULT_PROPERTY:-}"
elif [[ ! -f "$CONFIG_DIR/config.json" ]]; then
  echo "gsc-mcp: GSC_SERVICE_ACCOUNT_JSON veya GSC_SERVICE_ACCOUNT_PATH tanımlı değil." >&2
fi

exec npx -y "$PKG" run "$@"
