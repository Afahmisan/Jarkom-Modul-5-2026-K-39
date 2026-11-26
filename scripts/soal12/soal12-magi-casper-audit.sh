#!/bin/bash
# Soal 12 | Node: Magi-Casper | Jenis: AUDIT
# Rekam kondisi rusak sebelum menjalankan perbaikan.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

iptables-save > /root/soal12-rusak.rules
iptables -S
iptables -vnL INPUT --line-numbers
iptables -vnL OUTPUT --line-numbers
iptables -t raw -S
iptables -t mangle -S
iptables -t nat -S
ip route
cat /etc/resolv.conf
ss -lntp
