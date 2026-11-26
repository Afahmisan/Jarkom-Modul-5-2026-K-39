#!/bin/bash
# Soal 18 | Node: Shigeru | Jenis: KONFIGURASI
# Periksa FORWARD dari eth0: balasan, pengecualian ping Terminal, lalu DROP.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "shigeru" ] || {
    echo "Script ini untuk Shigeru, node sekarang: $(hostname)"; exit 1;
}

sysctl -w net.ipv4.ip_forward=1
# Soal 18. eth0 = sisi Gendou; berlaku bagi Monolith dan Radar.
iptables -N ZONA_NERV 2>/dev/null || true
iptables -F ZONA_NERV
iptables -A ZONA_NERV -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A ZONA_NERV -s 10.83.4.56/29 -p icmp --icmp-type echo-request -j ACCEPT
iptables -A ZONA_NERV -j DROP
iptables -C FORWARD -i eth0 -j ZONA_NERV 2>/dev/null ||
iptables -I FORWARD 1 -i eth0 -j ZONA_NERV
