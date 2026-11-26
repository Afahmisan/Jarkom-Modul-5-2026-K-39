#!/bin/bash
# Soal 16 | Node: Tokyo3-Core | Jenis: BUKTI
# Tampilkan prefix LOG, counter REJECT, pembatas ping, dan listener.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

iptables -vnL SCAN_NERV --line-numbers
iptables -vnL PING_NERV --line-numbers
ss -lntp
