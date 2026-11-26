#!/bin/bash
# Soal 20 | Node: Tokyo3-Core | Jenis: PERSIAPAN
# Backup script lama, pasang script rute pada nama yang diminta soal, lalu cek rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

test -f /root/soal20-tokyo3-core-rute.sh
if [ -f /root/tokyo3-core.sh ] && [ ! -e /root/tokyo3-core.sebelum-soal20.sh ]; then
    cp /root/tokyo3-core.sh /root/tokyo3-core.sebelum-soal20.sh
fi
cp /root/soal20-tokyo3-core-rute.sh /root/tokyo3-core.sh
chmod +x /root/tokyo3-core.sh
bash /root/tokyo3-core.sh
ip route
