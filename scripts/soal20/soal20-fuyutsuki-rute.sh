#!/bin/bash
# Soal 20 | Node: Fuyutsuki | Jenis: PEMULIHAN RUTE
# Menggunakan route replace; dipasang sebagai /root/fuyutsuki.sh untuk pengujian.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "fuyutsuki" ] || {
    echo "Script ini untuk Fuyutsuki, node sekarang: $(hostname)"; exit 1;
}

sysctl -w net.ipv4.ip_forward=1
ip route replace default via 10.83.4.133 dev eth0
ip route replace 10.83.3.192/27 via 10.83.4.162 dev eth2
ip route replace 10.83.4.72/29 via 10.83.4.166 dev eth3
