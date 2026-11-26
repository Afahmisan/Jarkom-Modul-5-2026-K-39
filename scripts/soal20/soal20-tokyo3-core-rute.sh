#!/bin/bash
# Soal 20 | Node: Tokyo3-Core | Jenis: PEMULIHAN RUTE
# Menggunakan route replace; dipasang sebagai /root/tokyo3-core.sh untuk pengujian.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

ip route replace default via 10.83.4.105 dev eth0
