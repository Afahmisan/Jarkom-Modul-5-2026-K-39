#!/bin/bash
# Soal 16 | Node: Tokyo3-Core | Jenis: LAYANAN
# Menyalakan listener TCP 80, 8080; listener yang sudah aktif dipertahankan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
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

if ! ss -lnt 'sport = :8080' | grep -q ':8080'; then
    nohup bash -c 'while true; do
        printf "syifa imutz\n" | nc.traditional -l -p 8080 -q 1 >/dev/null 2>&1
    done' >/dev/null 2>&1 &
fi

sleep 1
hostname
ss -lntp
