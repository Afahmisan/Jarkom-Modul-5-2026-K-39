#!/bin/bash
# Soal 18 | Node: Shigeru | Jenis: BUKTI
# Tampilkan arah eth0 dan counter ketiga keputusan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "shigeru" ] || {
    echo "Script ini untuk Shigeru, node sekarang: $(hostname)"; exit 1;
}

iptables -vnL FORWARD --line-numbers
iptables -vnL ZONA_NERV --line-numbers
