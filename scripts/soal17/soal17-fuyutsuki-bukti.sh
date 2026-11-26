#!/bin/bash
# Soal 17 | Node: Fuyutsuki | Jenis: BUKTI
# Periksa segera sesudah pengiriman agar entri conntrack belum kedaluwarsa.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "fuyutsuki" ] || {
    echo "Script ini untuk Fuyutsuki, node sekarang: $(hostname)"; exit 1;
}

conntrack -L -p tcp -s 10.83.4.58 -d 10.83.4.82
iptables -t nat -vnL NERV17_PRE
iptables -t nat -vnL NERV17_POST
