#!/bin/bash
# Soal 13 | Node: Magi-Balthasar | Jenis: BUKTI
# Tampilkan akses internet, counter ACL dan listener.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-balthasar" ] || {
    echo "Script ini untuk Magi-Balthasar, node sekarang: $(hostname)"; exit 1;
}

ping -c 3 -W 1 8.8.8.8
iptables -vnL MAGI_PORTS --line-numbers
ss -lntp
