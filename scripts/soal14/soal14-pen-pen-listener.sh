#!/bin/bash
# Soal 14 | Node: Pen-Pen | Jenis: LAYANAN
# Menyalakan listener TCP 80; listener yang sudah aktif dipertahankan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "pen-pen" ] || {
    echo "Script ini untuk Pen-Pen, node sekarang: $(hostname)"; exit 1;
}

if ! command -v nc.traditional >/dev/null 2>&1; then
    apt-get update
    apt-get install -y netcat-traditional
fi

if ! ss -lnt 'sport = :80' | grep -q ':80'; then
    nohup bash -c 'while true; do
        printf "Welcome to %s\n" "$(hostname)" | nc.traditional -l -p 80 -q 1 >/dev/null 2>&1
    done' >/dev/null 2>&1 &
fi

sleep 1
hostname
ss -lntp
