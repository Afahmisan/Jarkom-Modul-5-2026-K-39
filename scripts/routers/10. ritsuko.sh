#!/bin/bash
# Konfigurasi Router Ritsuko (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.158/30 dev eth0  # Link ke Asuka
ip link set eth0 up
ip addr replace 10.83.4.49/29 dev eth1  # Gateway Switch-Lab
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.157  # Default ke Asuka

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Ritsuko

# Upstream ke Asuka
auto eth0
iface eth0 inet static
	address 10.83.4.158
	netmask 255.255.255.252
	gateway 10.83.4.157
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Lab (10.83.4.48/29)
auto eth1
iface eth1 inet static
	address 10.83.4.49
	netmask 255.255.255.248
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/ritsuko.sh ] && bash /root/ritsuko.sh || true
IFEOF
