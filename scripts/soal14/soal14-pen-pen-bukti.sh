#!/bin/bash
# Soal 14 | Node: Pen-Pen | Jenis: BUKTI
# Tampilkan waktu, counter jadwal, dan listener.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "pen-pen" ] || {
    echo "Script ini untuk Pen-Pen, node sekarang: $(hostname)"; exit 1;
}

date -u
TZ=Asia/Jakarta date
iptables -vnL PEN_VISIT --line-numbers
iptables -vnL PEN_PILOT --line-numbers
iptables -vnL PEN_STAF --line-numbers
ss -lntp
