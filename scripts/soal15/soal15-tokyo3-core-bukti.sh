#!/bin/bash
# Soal 15 | Node: Tokyo3-Core | Jenis: BUKTI
# Counter DROP harus naik; ping yang dimulai Tokyo3-Core tetap bekerja.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

iptables -vnL INPUT --line-numbers
iptables -vnL PING_NERV --line-numbers
ping -c 3 -W 1 10.83.4.74
