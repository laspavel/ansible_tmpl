#!/bin/bash
set -euo pipefail

# === Параметры ===
K6_VERSION="${1:-v1.0.0}"
TMP_DIR="$(mktemp -d)"
ARCHIVE_NAME="k6-${K6_VERSION}-linux-amd64.tar.gz"
DOWNLOAD_URL="https://github.com/grafana/k6/releases/download/${K6_VERSION}/${ARCHIVE_NAME}"

mkdir -p $TMP_DIR
curl -sSL "$DOWNLOAD_URL" -o "$TMP_DIR/$ARCHIVE_NAME"
tar -xzf "$TMP_DIR/$ARCHIVE_NAME" -C "$TMP_DIR"
cp "$TMP_DIR/k6-${K6_VERSION}-linux-amd64/k6" ./k6
chmod 775 ./k6
rm -rf "$TMP_DIR"

echo "OK: k6 $K6_VERSION installed to $(pwd)/k6"
