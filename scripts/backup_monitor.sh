#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WAKTU=$(date +"%Y-%m-%d %H:%M:%S")
LOG_FILE="$PROJECT_DIR/logs/pipeline.log"

mkdir -p "$PROJECT_DIR/logs" "$PROJECT_DIR/backup"

# Catat penggunaan CPU & RAM
MEM_INFO=$(free -m | awk 'NR==2{printf "RAM: %s/%sMB (%.2f%%)", $3,$2,$3*100/$2 }')
CPU_INFO=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4"%"}')
echo "[$WAKTU] [MONITOR] CPU Usage = $CPU_INFO | $MEMINFO" >> "$LOG_FILE"

# Backup data bersih via rsync (+ SSH jika key pipeline_user tersedia)
if [ -f "/home/pipeline_user/.ssh/id_ed25519" ]; then
  rsync -avz -e "ssh -i /home/pipeline_user/.ssh/id_ed25519" \
    "$PROJECT_DIR/data/clean/" \
    pipeline_user@localhost:"$PROJECT_DIR/backup/" >> "$LOG_FILE" 2>&1
else
  rsync -avz "$PROJECT_DIR/data/clean/" "$PROJECT_DIR/backup/" >> "$LOG_FILE" 2>&1
fi

echo "[$WAKTU][BACKUP]Sinkronisasidatabersihkefolderbackupselesai." >> "$LOG_FILE"


