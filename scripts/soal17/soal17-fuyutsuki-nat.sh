#!/bin/bash
# Soal 17 | Node: Fuyutsuki | Jenis: KONFIGURASI
# DNAT seluruh TCP Casper -> Zeruel ke Pen-Pen; SNAT khusus koneksi itu.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "fuyutsuki" ] || {
    echo "Script ini untuk Fuyutsuki, node sekarang: $(hostname)"; exit 1;
}

if ! command -v conntrack >/dev/null 2>&1; then
    apt-get update
    apt-get install -y iptables conntrack
fi
ip -br a
ip route get 10.83.3.194
# Soal 17. Seluruh TCP Casper -> Zeruel, port tetap sama.
sysctl -w net.ipv4.ip_forward=1
iptables -t nat -N NERV17_PRE 2>/dev/null || true
iptables -t nat -N NERV17_POST 2>/dev/null || true
iptables -t nat -F NERV17_PRE
iptables -t nat -F NERV17_POST
iptables -t nat -C PREROUTING -j NERV17_PRE 2>/dev/null ||
iptables -t nat -I PREROUTING 1 -j NERV17_PRE
iptables -t nat -C POSTROUTING -j NERV17_POST 2>/dev/null ||
iptables -t nat -I POSTROUTING 1 -j NERV17_POST
iptables -t nat -A NERV17_PRE -i eth1 -s 10.83.4.58 -d 10.83.4.82 -p tcp -j DNAT --to-destination 10.83.3.194
iptables -t nat -A NERV17_POST -o eth2 -s 10.83.4.58 -d 10.83.3.194 -p tcp -m conntrack --ctorigdst 10.83.4.82 -j SNAT --to-source 10.83.4.161
