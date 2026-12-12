#!/usr/bin/env bash
# deploy.sh - cai dat, build va dua lancer-briefings len Netlify
#
# Cach dung (trong Git Bash, o thu muc lancer-briefings):
#   ./deploy.sh dev     -> chay server dev (http://127.0.0.1:5173)
#   ./deploy.sh build   -> chi build ra thu muc dist
#   ./deploy.sh cli     -> build + deploy len Netlify bang Netlify CLI (khuyen dung)
#   ./deploy.sh git     -> commit + push len GitHub (Netlify tu build neu da noi Git)
#   ./deploy.sh         -> mac dinh = cli

set -euo pipefail

# Luon chay tu thu muc chua script
cd "$(dirname "${BASH_SOURCE[0]}")"

MODE="${1:-cli}"

log()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
fail() { printf '\n\033[1;31mLoi: %s\033[0m\n' "$*" >&2; exit 1; }

# 1. Kiem tra cong cu
command -v node >/dev/null 2>&1 || fail "Chua cai Node.js (https://nodejs.org)"
command -v npm  >/dev/null 2>&1 || fail "Chua cai npm"

# 2. Cai package neu chua co
install_deps() {
  if [ ! -d node_modules ]; then
    log "Cai package (npm install)"
    npm install --no-audit --no-fund
  fi
}

# 3. Build
build_site() {
  install_deps
  log "Build (npm run build)"
  npm run build
  [ -d dist ] || fail "Build xong nhung khong thay thu muc dist"
}

case "$MODE" in
  dev)
    install_deps
    log "Chay dev server tai http://127.0.0.1:5173"
    npm run dev -- --host 127.0.0.1
    ;;

  build)
    build_site
    log "Xong. Ket qua nam trong thu muc dist/"
    ;;

  cli)
    build_site
    log "Deploy len Netlify bang Netlify CLI"
    # Lan dau se mo trinh duyet de dang nhap, va hoi tao/lien ket site.
    # Cac lan sau se tu deploy luon.
    if [ ! -f .netlify/state.json ]; then
      log "Lan dau: dang nhap Netlify"
      npx --yes netlify-cli login
      log "Tao/lien ket site (chon 'Create & configure a new project' neu chua co)"
      npx --yes netlify-cli link || npx --yes netlify-cli init
    fi
    npx --yes netlify-cli deploy --prod --dir=dist
    log "Xong! Mo link 'Website URL' o tren de kiem tra."
    ;;

  git)
    command -v git >/dev/null 2>&1 || fail "Chua cai git"
    log "Commit va push len GitHub"
    git add -A
    if git diff --cached --quiet; then
      echo "Khong co thay doi nao de commit."
    else
      git commit -m "update briefing $(date '+%Y-%m-%d %H:%M')"
    fi
    git push
    log "Da push. Netlify se tu build neu repo da duoc noi voi site."
    ;;

  *)
    fail "Che do khong hop le: $MODE (dung: dev | build | cli | git)"
    ;;
esac
