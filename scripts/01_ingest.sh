#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TODAY=$(date +%Y-%m-%d)
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

RAW_DIR="$BASE_DIR/data/raw/$TODAY"
LOG_FILE="$BASE_DIR/logs/pipeline.log"
API_URL="https://open.er-api.com/v6/latest/USD"
APACHE_LOG="/var/log/apache2/access.log"

mkdir -p "$RAW_DIR" "$BASE_DIR/logs"

log_msg() {
    echo "[$TIMESTAMP] [INGEST] $1" | tee -a "$LOG_FILE"
}

log_msg "Memulai proses pengambilan data (Ingestion)..."

if ! ping -c 2 -W 3 8.8.8.8 > /dev/null 2>&1; then
    log_msg "ERROR: Tidak ada koneksi internet. Ingestion dibatalkan."
    exit 1
fi

if curl -sS --fail "$API_URL" -o "$RAW_DIR/usd_rates.json"; then
    log_msg "BERHASIL: Data kurs USD disimpan ke $RAW_DIR/usd_rates.json"
else
    log_msg "ERROR: Gagal mengunduh data dari API $API_URL"
    exit 1
fi

if [ -r "$APACHE_LOG" ]; then
    cp "$APACHE_LOG" "$RAW_DIR/access.log"
    log_msg "BERHASIL: Menyalin access.log asli dari Apache."
else
    cat << 'DUMMY' > "$RAW_DIR/access.log"
192.168.56.101 - - [09/Dec/2026:10:01:12 +0700] "GET / HTTP/1.1" 200 1024
192.168.56.102 - - [09/Dec/2026:10:02:45 +0700] "GET /style.css HTTP/1.1" 200 512
192.168.56.101 - - [09/Dec/2026:10:05:03 +0700] "GET /data.csv HTTP/1.1" 200 2048
192.168.56.105 - - [09/Dec/2026:10:07:19 +0700] "GET /admin HTTP/1.1" 404 289
192.168.56.102 - - [09/Dec/2026:10:10:33 +0700] "GET / HTTP/1.1" 200 1024
DUMMY
    log_msg "INFO: Apache log belum tersedia/terbaca, menggunakan data simulasi access.log."
fi

log_msg "Proses Ingestion selesai dengan sukses."
