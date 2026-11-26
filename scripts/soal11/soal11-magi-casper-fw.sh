#!/bin/bash
# Soal 11 | Node: Magi-Casper | Jenis: KONFIGURASI
# Blokir echo-request masuk; echo-reply dan TCP 5000 tetap dapat masuk.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

# Soal 11. Jalankan di Magi-Casper.
iptables-restore <<'RULES'
*filter
:INPUT ACCEPT [0:0]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -p icmp --icmp-type echo-request -j DROP
COMMIT
RULES
