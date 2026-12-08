#!/usr/bin/env bash
set -euo pipefail

# USB Auto-Stager for Jailbroken Kindles (macOS / Linux)
# Detects mounted Kindle over USB, installs latest KOReader release, and copies e-ink dashboard.

find_kindle() {
  local candidates=(
    "/Volumes/Kindle"
    "/media/${USER:-root}/Kindle"
    "/run/media/${USER:-root}/Kindle"
  )
  for dir in "${candidates[@]}"; do
    if [[ -d "$dir/documents" && -d "$dir/system" ]]; then
      echo "$dir"
      return 0
    fi
  done
  return 1
}

echo "=== Kindle USB Auto-Setup ==="
echo "Waiting for Kindle USB connection (plug in Kindle with a data cable)..."

KINDLE_ROOT=""
while [[ -z "$KINDLE_ROOT" ]]; do
  if KINDLE_ROOT=$(find_kindle); then
    break
  fi
  sleep 2
done

echo "[OK] Kindle detected at: $KINDLE_ROOT"

if [[ "${1:-}" != "--skip-koreader" ]]; then
  echo "Fetching latest KOReader release metadata..."
  ASSET_URL=$(curl -fsSL -H "User-Agent: kindle-jailbreak-guide" \
    "https://api.github.com/repos/koreader/koreader/releases/latest" \
    | grep -Eo '"browser_download_url": *"[^"]*koreader-kindlepw2-[^"]*\.zip"' \
    | head -n1 | cut -d'"' -f4 || true)

  if [[ -z "$ASSET_URL" ]]; then
    ASSET_URL=$(curl -fsSL -H "User-Agent: kindle-jailbreak-guide" \
      "https://api.github.com/repos/koreader/koreader/releases/latest" \
      | grep -Eo '"browser_download_url": *"[^"]*koreader-kindle[^"]*\.zip"' \
      | head -n1 | cut -d'"' -f4 || true)
  fi

  if [[ -n "$ASSET_URL" ]]; then
    TMP_ZIP="$(mktemp -t koreader.XXXXXX).zip"
    echo "Downloading $(basename "$ASSET_URL")..."
    curl -fL "$ASSET_URL" -o "$TMP_ZIP"
    echo "Extracting KOReader to $KINDLE_ROOT..."
    unzip -oq "$TMP_ZIP" -d "$KINDLE_ROOT"
    rm -f "$TMP_ZIP"
    echo "[OK] KOReader installed."
  else
    echo "[WARN] Could not locate Kindle zip in latest KOReader release. Download from koreader.rocks."
  fi
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/dashboard/index.html" ]]; then
  mkdir -p "$KINDLE_ROOT/documents/dashboard"
  cp "$SCRIPT_DIR/dashboard/index.html" "$KINDLE_ROOT/documents/dashboard/index.html"
  echo "[OK] E-Ink Dashboard copied to $KINDLE_ROOT/documents/dashboard/index.html"
fi

echo ""
echo "Next steps on your Kindle:"
echo "  1. Safely eject Kindle."
echo "  2. Keep Airplane Mode ON until OTA blocker is active."
echo "  3. Open KUAL -> KOReader (or load documents/dashboard/index.html)."
