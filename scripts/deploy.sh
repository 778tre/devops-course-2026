#!/usr/bin/env bash
# Доставка статического ресурса на devops-vm
# Использование: scripts/deploy.sh [--dry-run]
set -euo pipefail

REMOTE="devops"                     # псевдоним из ~/.ssh/config (ПР № 5, шаг 1.6)
REMOTE_DIR="/var/www/devops-site"
SITE_URL="https://devops.local"
CA_CERT="${HOME}/devops.crt"
LOCAL_DIR="$(git rev-parse --show-toplevel)/site/"

opts=()
if [[ $# -eq 1 && $1 == --dry-run ]]; then opts=(--dry-run)
elif [[ $# -ne 0 ]]; then echo "Usage: deploy.sh [--dry-run]" >&2; exit 1; fi
[[ -f "$LOCAL_DIR/index.html" ]] || { echo "Missing index.html" >&2; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo "Uncommitted changes" >&2; exit 1; }
rsync -avz --delete --chmod=D755,F644 "${opts[@]}" "$LOCAL_DIR" "$REMOTE:$REMOTE_DIR/" || exit 1
if (( ${#opts[@]} )); then exit 0; fi
curl -fsS --cacert "$CA_CERT" "$SITE_URL" >/dev/null || exit 1
git rev-parse --short HEAD
