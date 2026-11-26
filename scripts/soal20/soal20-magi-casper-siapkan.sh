#!/bin/bash
# Soal 20 | Node: Magi-Casper | Jenis: PERSIAPAN
# Backup script lama, pasang script rute pada nama yang diminta soal, lalu cek rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

test -f /root/soal20-magi-casper-rute.sh
if [ -f /root/magi-casper.sh ] && [ ! -e /root/magi-casper.sebelum-soal20.sh ]; then
    cp /root/magi-casper.sh /root/magi-casper.sebelum-soal20.sh
fi
cp /root/soal20-magi-casper-rute.sh /root/magi-casper.sh
chmod +x /root/magi-casper.sh
bash /root/magi-casper.sh
ip route
