#!/bin/bash
# Soal 19 | Node: Armisael | Jenis: LAYANAN
# Menyalakan listener TCP 9000; listener yang sudah aktif dipertahankan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "armisael" ] || {
    echo "Script ini untuk Armisael, node sekarang: $(hostname)"; exit 1;
}

if ! command -v nc.traditional >/dev/null 2>&1; then
    apt-get update
    apt-get install -y netcat-traditional
fi

if ! ss -lnt 'sport = :9000' | grep -q ':9000'; then
    nohup bash -c 'while true; do
        nc.traditional -l -p 9000 >> /tmp/nc_9000.log 2>&1
    done' >/dev/null 2>&1 &
fi

sleep 1
hostname
ss -lntp
