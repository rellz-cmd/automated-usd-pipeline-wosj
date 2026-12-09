#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TODAY=$(date +%Y-%m-%d)
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

RAW_DIR="$BASE_DIR/data/raw/$TODAY"
CLEAN_DIR="$BASE_DIR/data/clean/$TODAY"
ARCHIVE_DIR="$BASE_DIR/data/archive/$TODAY"
OUTPUT_DIR="$BASE_DIR/data/output"
LOG_FILE="$BASE_DIR/logs/pipeline.log"

mkdir -p "$ARCHIVE_DIR" "$OUTPUT_DIR" "$BASE_DIR/logs"

log_msg() {
    echo "[$TIMESTAMP] [LOAD] $1" | tee -a "$LOG_FILE"
}

log_msg "Memulai proses pemuatan data (Load)..."

if [ ! -f "$CLEAN_DIR/usd_rates_clean.csv" ] || [ ! -f "$CLEAN_DIR/access_summary.csv" ]; then
    log_msg "ERROR: Data clean tidak ditemukan di $CLEAN_DIR. Jalankan 02_transform.sh terlebih dahulu."
    exit 1
fi

cp "$CLEAN_DIR/usd_rates_clean.csv" "$OUTPUT_DIR/latest_usd_rates.csv"
cp "$CLEAN_DIR/access_summary.csv" "$OUTPUT_DIR/latest_access_summary.csv"
log_msg "BERHASIL: Data bersih dimuat ke $OUTPUT_DIR/"

if [ -d "$RAW_DIR" ]; then
    cp -r "$RAW_DIR"/* "$ARCHIVE_DIR/" 2>/dev/null || true
    log_msg "BERHASIL: Data raw diarsipkan ke $ARCHIVE_DIR/"
fi

log_msg "Proses Load selesai dengan sukses."


