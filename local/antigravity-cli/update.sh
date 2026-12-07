#!/usr/bin/env bash
set -euo pipefail

log() {
  echo "[antigravity-cli] $*"
}

URL="https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json"
PKGBUILD="PKGBUILD"

meta=$(curl -fsSL "$URL")

download_url=$(jq -r '.url' <<< "$meta")
new_sha=$(jq -r '.sha512' <<< "$meta")
raw_ver=$(sed -nE 's#^https://storage\.googleapis\.com/antigravity-public/antigravity-cli/([^/]+)/linux-x64/cli_linux_x64\.tar\.gz$#\1#p' <<< "$download_url")
new_ver="${raw_ver//-/_}"

[[ "$new_ver" =~ ^[0-9]+(\.[0-9]+)+_[0-9]+$ ]]
[[ "$new_sha" =~ ^[0-9a-f]{128}$ ]]

cur_ver=$(sed -n 's/^pkgver=//p' "$PKGBUILD")
[[ -n "$cur_ver" ]]

if [[ "$cur_ver" == "$new_ver" ]]; then
  log "Version unchanged"
  exit 0
fi

sed -i -E \
  -e "s/^pkgver=.*/pkgver=${new_ver}/" \
  -e "s/^pkgrel=.*/pkgrel=1/" \
  -e "/^sha512sums=\(/ s/'[0-9a-f]{128}'/'${new_sha}'/" \
  "$PKGBUILD"

grep -q "^pkgver=${new_ver}$" "$PKGBUILD"
grep -q "^pkgrel=1$" "$PKGBUILD"
grep -q "'${new_sha}'" "$PKGBUILD"

log "Updated: ${new_ver} (${new_sha})"
