#!/bin/bash
# Soal 12 | Node: Magi-Casper | Jenis: PEMULIHAN
# INPUT tetap DROP; buka balasan koneksi dan TCP 5000; echo-request tetap ditolak.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

# Soal 12. Firewall final Casper, menggantikan filter soal 11.
iptables-restore <<'RULES'
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -p icmp --icmp-type echo-request -j DROP
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp --dport 5000 -m conntrack --ctstate NEW -j ACCEPT
COMMIT
RULES
