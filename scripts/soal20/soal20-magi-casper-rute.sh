#!/bin/bash
# Soal 20 | Node: Magi-Casper | Jenis: PEMULIHAN RUTE
# Menggunakan route replace; dipasang sebagai /root/magi-casper.sh untuk pengujian.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

ip route replace default via 10.83.4.57 dev eth0
