#!/bin/bash

WAKTU=$(date +"%Y-%m-%d %H:%M:%S")
LOG_FILE="/opt/kurs-pipeline/logs/pipeline.log"

# Catat penggunaan CPU & RAM
MEM_INFO=$(free -m | awk 'NR==2{printf "RAM: %s/%sMB (%.2f%%)", $3,$2,$3*100/$2 }')
CPU_INFO=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4"%"}')
echo "[$WAKTU] MONITOR: CPU Usage = $CPU_INFO | $MEM_INFO">>"$LOG_FILE"

# Backup data bersih via rsync + SSH
rsync -avz -e "ssh -i /home/pipeline_user/.ssh/id_ed25519" \
    /opt/kurs-pipeline/data/clean/ \
    pipeline_user@localhost:/opt/kurs-pipeline/backup/ >> "$LOG_FILE" 2>&1

echo "[$WAKTU] BACKUP: Sinkronisasidatabersihkefolderbackupselesai.">>"$LOG_FILE"
