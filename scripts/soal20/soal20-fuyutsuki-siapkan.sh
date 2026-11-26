#!/bin/bash
# Soal 20 | Node: Fuyutsuki | Jenis: PERSIAPAN
# Backup script lama, pasang script rute pada nama yang diminta soal, lalu cek rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "fuyutsuki" ] || {
    echo "Script ini untuk Fuyutsuki, node sekarang: $(hostname)"; exit 1;
}

test -f /root/soal20-fuyutsuki-rute.sh
if [ -f /root/fuyutsuki.sh ] && [ ! -e /root/fuyutsuki.sebelum-soal20.sh ]; then
    cp /root/fuyutsuki.sh /root/fuyutsuki.sebelum-soal20.sh
fi
cp /root/soal20-fuyutsuki-rute.sh /root/fuyutsuki.sh
chmod +x /root/fuyutsuki.sh
bash /root/fuyutsuki.sh
ip route
