#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TODAY=$(date +%Y-%m-%d)
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

RAW_DIR="$BASE_DIR/data/raw/$TODAY"
CLEAN_DIR="$BASE_DIR/data/clean/$TODAY"
LOG_FILE="$BASE_DIR/logs/pipeline.log"

mkdir -p "$CLEAN_DIR" "$BASE_DIR/logs"

log_msg() {
    echo "[$TIMESTAMP] [TRANSFORM] $1" | tee -a "$LOG_FILE"
}

log_msg "Memulai proses transformasi data (Transformation)..."

if [ ! -f "$RAW_DIR/usd_rates.json" ] || [ ! -f "$RAW_DIR/access.log" ]; then
    log_msg "ERROR: File raw tidak ditemukan di $RAW_DIR. Jalankan 01_ingest.sh terlebih dahulu."
    exit 1
fi

if command -v python3 >/dev/null 2>&1; then
    python3 - "$RAW_DIR/usd_rates.json" "$CLEAN_DIR/usd_rates_clean.csv" "$TODAY" << 'PYEOF'
import json, sys, csv

json_path, csv_path, run_date = sys.argv[1], sys.argv[2], sys.argv[3]
with open(json_path, "r", encoding="utf-8") as f:
    data = json.load(f)

base = data.get("base_code", "USD")
rates = data.get("rates", {})
targets = ["IDR", "EUR", "JPY", "SGD"]

with open(csv_path, "w", newline="", encoding="utf-8") as out:
    writer = csv.writer(out)
    writer.writerow(["date", "base_currency", "target_currency", "rate"])
    for cur in targets:
        if cur in rates:
            writer.writerow([run_date, base, cur, rates[cur]])
PYEOF
    log_msg "BERHASIL: Kurs bersih disimpan ke $CLEAN_DIR/usd_rates_clean.csv"
else
    log_msg "INFO: python3 tidak ditemukan, menyalin raw JSON sebagai cadangan."
    cp "$RAW_DIR/usd_rates.json" "$CLEAN_DIR/usd_rates_raw_copy.json"
fi

awk '{ip=$1; status=$(NF-1); count[ip SUBSEP status]++} END {
    print "ip_address,status_code,request_count"
    for (k in count) {
        split(k, parts, SUBSEP)
        print parts[1] "," parts[2] "," count[k]
    }
}' "$RAW_DIR/access.log" | sort> "$CLEAN_DIR/access_summary.csv"

log_msg "BERHASIL: Ringkasan log disimpan ke $CLEAN_DIR/access_summary.csv"
log_msg "Proses Transformation selesai dengan sukses."
