#!/bin/bash
# Konfigurasi Router Makoto (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.170/30 dev eth0  # Link ke Shigeru
ip link set eth0 up
ip addr replace 10.83.4.89/29 dev eth1  # Gateway Switch-Radar
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.169  # Default ke Shigeru

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Makoto

# Upstream ke Shigeru
auto eth0
iface eth0 inet static
	address 10.83.4.170
	netmask 255.255.255.252
	gateway 10.83.4.169
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Radar (10.83.4.88/29)
auto eth1
iface eth1 inet static
	address 10.83.4.89
	netmask 255.255.255.248
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/makoto.sh ] && bash /root/makoto.sh || true
IFEOF
