#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
LOG_FILE="$BASE_DIR/logs/pipeline.log"

mkdir -p "$BASE_DIR/logs"

log_msg() {
    echo "[$TIMESTAMP] [PIPELINE] $1" | tee -a "$LOG_FILE"
}

log_msg "=== Menjalankan Automated USD & Log Pipeline ==="

"$BASE_DIR/scripts/01_ingest.sh"
"$BASE_DIR/scripts/02_transform.sh"
"$BASE_DIR/scripts/03_load.sh"

log_msg "=== Seluruh tahapan pipeline selesai dengan sukses ==="

