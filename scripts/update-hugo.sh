#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# update-hugo.sh
# Met à jour le binaire Hugo Extended avec la dernière release de
# https://github.com/gohugoio/hugo, synchronise les fichiers de configuration et
# les modules Hugo de drgoulu.com, et résout automatiquement les conflits
# (go.mod/go.sum, directives replace locales, dépréciations de templates Hugo).
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SITE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALL_DIR="${HUGO_INSTALL_DIR:-$HOME/.local/bin}"
HUGO_BIN="$INSTALL_DIR/hugo"
FORCE_INSTALL=false
SKIP_MODULES=false

for arg in "$@"; do
  case "$arg" in
    --force|-f)
      FORCE_INSTALL=true
      ;;
    --no-modules)
      SKIP_MODULES=true
      ;;
    --help|-h)
      echo "Usage: $0 [--force] [--no-modules]"
      echo "  --force, -f     Forcer le téléchargement de la dernière release de Hugo"
      echo "  --no-modules    Ne pas mettre à jour les modules Hugo (go.mod / go.sum)"
      exit 0
      ;;
  esac
done

cd "$SITE_DIR"

echo "==> 1. Recherche de la dernière release sur https://github.com/gohugoio/hugo ..."
RELEASE_JSON="$(curl -fsSL https://api.github.com/repos/gohugoio/hugo/releases/latest)"
LATEST_TAG="$(printf '%s' "$RELEASE_JSON" | python3 -c "import sys, json; print(json.load(sys.stdin)['tag_name'])")"
LATEST_VERSION="${LATEST_TAG#v}"

if [ -z "$LATEST_VERSION" ]; then
  echo "❌ Impossible de récupérer la dernière version de Hugo depuis l'API GitHub."
  exit 1
fi

CURRENT_VERSION=""
if command -v hugo >/dev/null 2>&1; then
  CURRENT_VERSION="$(hugo version | sed -nE 's/^hugo v([0-9]+\.[0-9]+\.[0-9]+).*/\1/p')"
fi

echo "    Version locale actuelle : ${CURRENT_VERSION:-non installée}"
echo "    Dernière release GitHub : $LATEST_VERSION ($LATEST_TAG)"

# ------------------------------------------------------------------------------
# 2. Téléchargement et installation du binaire Hugo Extended
# ------------------------------------------------------------------------------
if [ "$FORCE_INSTALL" = true ] || [ "$CURRENT_VERSION" != "$LATEST_VERSION" ]; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|amd64) HUGO_ARCH="linux-amd64" ;;
    aarch64|arm64) HUGO_ARCH="linux-arm64" ;;
    *)
      echo "❌ Architecture non supportée automatiquement : $ARCH"
      exit 1
      ;;
  esac

  TARBALL="hugo_extended_${LATEST_VERSION}_${HUGO_ARCH}.tar.gz"
  DOWNLOAD_URL="https://github.com/gohugoio/hugo/releases/download/v${LATEST_VERSION}/${TARBALL}"

  echo "==> 2. Téléchargement et installation de Hugo Extended v${LATEST_VERSION} (${HUGO_ARCH})..."
  mkdir -p "$INSTALL_DIR"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  curl -fsSL "$DOWNLOAD_URL" -o "$TMP_DIR/$TARBALL"
  tar -xzf "$TMP_DIR/$TARBALL" -C "$TMP_DIR"

  # Remplacement atomique via mv pour éviter "Text file busy" si hugo tourne
  install -m 0755 "$TMP_DIR/hugo" "$HUGO_BIN.new"
  mv -f "$HUGO_BIN.new" "$HUGO_BIN"
  echo "    ✅ Installé dans $HUGO_BIN : $("$HUGO_BIN" version)"
else
  echo "==> 2. Le binaire Hugo local est déjà à la dernière version (v${LATEST_VERSION})."
fi

# ------------------------------------------------------------------------------
# 3. Mise à jour des références de version Hugo dans drgoulu.com
# ------------------------------------------------------------------------------
echo "==> 3. Synchronisation de la version Hugo (v${LATEST_VERSION}) dans la configuration..."

if [ -f "$SITE_DIR/hugoblox.yaml" ]; then
  sed -i -E "s/^(  hugo_version: )'[0-9]+\.[0-9]+\.[0-9]+'/\1'${LATEST_VERSION}'/" "$SITE_DIR/hugoblox.yaml"
fi

if [ -f "$SITE_DIR/netlify.toml" ]; then
  sed -i -E "s/^([[:space:]]*HUGO_VERSION[[:space:]]*=[[:space:]]*\")[0-9]+\.[0-9]+\.[0-9]+(\")/\1${LATEST_VERSION}\2/" "$SITE_DIR/netlify.toml"
fi

if [ -f "$SITE_DIR/.devcontainer/devcontainer.json" ]; then
  sed -i -E "s/(ghcr\.io\/HugoBlox\/hugo-blox-dev:hugo)[0-9]+\.[0-9]+\.[0-9]+/\1${LATEST_VERSION}/" "$SITE_DIR/.devcontainer/devcontainer.json"
fi

# ------------------------------------------------------------------------------
# 4. Résolution des conflits sur les fichiers en conflit Git ou go.mod/go.sum
# ------------------------------------------------------------------------------
echo "==> 4. Vérification et résolution des conflits potentiels..."

# Vérifier si des fichiers sont en état de conflit Git (UU, AA, etc.)
CONFLICTED_FILES="$(git diff --name-only --diff-filter=U || true)"
if [ -n "$CONFLICTED_FILES" ]; then
  echo "    ⚠️ Fichiers en conflit Git détectés :"
  echo "$CONFLICTED_FILES" | sed 's/^/      - /'

  for file in $CONFLICTED_FILES; do
    case "$file" in
      go.mod|go.sum)
        echo "    🔧 Résolution automatique de $file (conservation de notre base avant hugo mod tidy)..."
        git checkout --ours "$file"
        git add "$file"
        ;;
      hugoblox.yaml|netlify.toml|.devcontainer/devcontainer.json)
        echo "    🔧 Résolution automatique de $file avec Hugo v${LATEST_VERSION}..."
        git checkout --ours "$file"
        git add "$file"
        ;;
      data/backlinks.json)
        echo "    🔧 Régénération de data/backlinks.json..."
        git checkout --ours "$file"
        pnpm run backlinks
        git add "$file"
        ;;
      *)
        echo "    ⚠️ Conflit manuel restant dans : $file"
        ;;
    esac
  done
fi

# Nettoyer d'éventuels marqueurs de conflit ou directives replace locales dans go.mod
if [ -f "$SITE_DIR/go.mod" ]; then
  if grep -qE '^(<<<<<<<|=======|>>>>>>>)' "$SITE_DIR/go.mod"; then
    echo "    🔧 Nettoyage des marqueurs de conflit dans go.mod..."
    git checkout --ours "$SITE_DIR/go.mod" 2>/dev/null || sed -i '/^<<<<<<<\|^=======\|^>>>>>>>/d' "$SITE_DIR/go.mod"
  fi

  if grep -qE '^replace[[:space:]]+' "$SITE_DIR/go.mod"; then
    echo "    🔧 Suppression des directives 'replace' locales dans go.mod (incompatibles avec GitHub Actions)..."
    sed -i -E '/^replace[[:space:]]+.*=>/d' "$SITE_DIR/go.mod"
  fi
fi

# Normaliser les anciens chemins github.com/goulu/* migrés vers github.com/drgoulu/*
if [ -f "$SITE_DIR/config/_default/module.yaml" ] && grep -q 'github\.com/goulu/\(altmetric4hugo\|openbook4hugo\|backlinks4hugo\|3dmol4hugo\|headless-cms\)' "$SITE_DIR/config/_default/module.yaml"; then
  echo "    🔧 Migration du chemin de module github.com/goulu/* -> github.com/drgoulu/* dans config/_default/module.yaml..."
  sed -i -E 's#github\.com/goulu/(altmetric4hugo|openbook4hugo|backlinks4hugo|3dmol4hugo|headless-cms)#github.com/drgoulu/\1#g' "$SITE_DIR/config/_default/module.yaml"
fi

if [ -f "$SITE_DIR/go.mod" ] && grep -qE 'github\.com/d?rgoulu/altmetric4hugo[[:space:]]+v0\.0\.0-20260830|github\.com/goulu/' "$SITE_DIR/go.mod"; then
  echo "    🔧 Nettoyage des anciennes références github.com/goulu/* dans go.mod..."
  sed -i -E '/github\.com\/(goulu\/|drgoulu\/altmetric4hugo[[:space:]]+v0\.0\.0-20260830)/d' "$SITE_DIR/go.mod"
fi

# ------------------------------------------------------------------------------
# 5. Mise à jour des modules Hugo (go.mod / go.sum)
# ------------------------------------------------------------------------------
if [ "$SKIP_MODULES" = false ]; then
  echo "==> 5. Mise à jour des modules Hugo (go.mod / go.sum)..."

  # Attention : si 'hugo server' tourne déjà dans ce dossier, il réécrit/verrouille
  # go.mod et provoque l'erreur : "go: updating go.mod: existing contents have changed since last read"
  HUGO_SERVER_PIDS="$(pgrep -f "hugo server" || true)"
  RESTART_INFO=false
  if [ -n "$HUGO_SERVER_PIDS" ]; then
    echo "    ⚠️ Instance(s) 'hugo server' détectée(s) (PID: $HUGO_SERVER_PIDS)."
    echo "       Arrêt temporaire de 'hugo server' pour éviter le conflit d'écriture concurrente sur go.mod..."
    kill $HUGO_SERVER_PIDS 2>/dev/null || true
    sleep 1
    RESTART_INFO=true
  fi

  # Mettre à jour les modules directs et indirects depuis GitHub sans cache proxy obsolète
  GOPROXY=direct "$HUGO_BIN" mod get -u
  "$HUGO_BIN" mod tidy

  if [ "$RESTART_INFO" = true ]; then
    echo "    ℹ️ 'hugo server' a été arrêté pour permettre la mise à jour de go.mod. Vous pouvez le relancer avec 'pnpm run dev'."
  fi
fi

# ------------------------------------------------------------------------------
# 6. Correction automatique des dépréciations Hugo dans layouts/
# ------------------------------------------------------------------------------
echo "==> 6. Vérification et correction des syntaxes dépréciées dans layouts/..."

if [ -d "$SITE_DIR/layouts" ]; then
  # Hugo >= 0.158 : .Language.LanguageCode est déprécié au profit de .Language.Locale
  while IFS= read -r -d '' tmpl; do
    if grep -q '\.Language\.LanguageCode' "$tmpl"; then
      echo "    🔧 Remplacement de .Language.LanguageCode par .Language.Locale dans ${tmpl#$SITE_DIR/}"
      sed -i -E 's/site\.Language\.Locale \| default \(site\.Language\.LanguageCode \| default "([^"]+)"\)/site.Language.Locale | default "\1"/g' "$tmpl"
      sed -i -E 's/\.Language\.LanguageCode/.Language.Locale/g' "$tmpl"
    fi
  done < <(find "$SITE_DIR/layouts" -type f \( -name "*.html" -o -name "*.xml" \) -print0)
fi

# ------------------------------------------------------------------------------
# 7. Vérification de la configuration avec la nouvelle version de Hugo
# ------------------------------------------------------------------------------
echo "==> 7. Validation de la configuration Hugo..."
"$HUGO_BIN" config >/dev/null

echo ""
echo "✅ drgoulu.com est à jour avec Hugo v${LATEST_VERSION} !"
git status -s hugoblox.yaml netlify.toml .devcontainer/devcontainer.json go.mod go.sum layouts/
