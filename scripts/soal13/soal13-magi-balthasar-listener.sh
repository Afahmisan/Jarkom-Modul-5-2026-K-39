#!/bin/bash
# Soal 13 | Node: Magi-Balthasar | Jenis: LAYANAN
# Menyalakan listener TCP 5000, 5001; listener yang sudah aktif dipertahankan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-balthasar" ] || {
    echo "Script ini untuk Magi-Balthasar, node sekarang: $(hostname)"; exit 1;
}

if ! command -v nc.traditional >/dev/null 2>&1; then
    apt-get update
    apt-get install -y netcat-traditional
fi

if ! ss -lnt 'sport = :5000' | grep -q ':5000'; then
    nohup bash -c 'while true; do
        nc.traditional -l -p 5000 >> /tmp/nc_5000.log 2>&1
    done' >/dev/null 2>&1 &
fi

if ! ss -lnt 'sport = :5001' | grep -q ':5001'; then
    nohup bash -c 'while true; do
        nc.traditional -l -p 5001 >> /tmp/nc_5001.log 2>&1
    done' >/dev/null 2>&1 &
fi

sleep 1
hostname
ss -lntp
