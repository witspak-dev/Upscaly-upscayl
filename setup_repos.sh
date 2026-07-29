#!/usr/bin/env bash
#
# Clones and does basic setup for:
#   - Stirling-Tools/Stirling-PDF
#   - immich-app/immich
#   - upscayl/upscayl
#   - openai/whisper
#   - localsend/localsend
#
# Run this on a machine with internet access, git, docker, node/npm,
# python3/pip, and (optionally) flutter installed.
#
# Usage:
#   chmod +x setup_repos.sh
#   ./setup_repos.sh [target_dir]

set -e

TARGET_DIR="${1:-$HOME/repos}"
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

echo "==> Cloning into $TARGET_DIR"

clone_if_missing() {
  local url="$1"
  local dir="$2"
  if [ -d "$dir" ]; then
    echo "  - $dir already exists, skipping clone"
  else
    git clone "$url" "$dir"
  fi
}

# 1. Stirling-PDF (Java/Spring Boot, Docker recommended)
clone_if_missing "https://github.com/Stirling-Tools/Stirling-PDF.git" "Stirling-PDF"
echo "==> Stirling-PDF: run via Docker (recommended):"
echo "    cd $TARGET_DIR/Stirling-PDF && docker compose up -d"

# 2. immich (multi-container self-hosted photo backup)
clone_if_missing "https://github.com/immich-app/immich.git" "immich"
echo "==> immich: needs docker-compose.yml + .env setup:"
echo "    cd $TARGET_DIR/immich && cp docker-compose.yml .env docker-compose.yml.example 2>/dev/null || true"
echo "    (see https://immich.app/docs/install/docker-compose for required .env values)"

# 3. upscayl (Electron desktop app, needs Node)
clone_if_missing "https://github.com/upscayl/upscayl.git" "upscayl"
if command -v npm >/dev/null 2>&1; then
  echo "==> upscayl: installing npm deps..."
  (cd upscayl && npm install)
  echo "    run dev with: cd $TARGET_DIR/upscayl && npm run dev"
else
  echo "==> upscayl: npm not found, skipping install. Install Node.js then run 'npm install'."
fi

# 4. whisper (Python package, needs ffmpeg)
clone_if_missing "https://github.com/openai/whisper.git" "whisper"
if command -v pip >/dev/null 2>&1 || command -v pip3 >/dev/null 2>&1; then
  echo "==> whisper: installing in editable mode..."
  (cd whisper && (pip install -e . || pip3 install -e .))
  echo "    NOTE: also requires ffmpeg installed on your system (brew/apt/choco install ffmpeg)"
else
  echo "==> whisper: pip not found, skipping install."
fi

# 5. localsend (Flutter app)
clone_if_missing "https://github.com/localsend/localsend.git" "localsend"
if command -v flutter >/dev/null 2>&1; then
  echo "==> localsend: running flutter pub get..."
  (cd localsend/app && flutter pub get)
  echo "    run with: cd $TARGET_DIR/localsend/app && flutter run"
else
  echo "==> localsend: flutter not found, skipping. Install Flutter SDK first."
fi

echo "==> Done. Repos are in $TARGET_DIR"
