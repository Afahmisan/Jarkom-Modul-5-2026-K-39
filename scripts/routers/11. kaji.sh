#!/bin/bash
# Konfigurasi Router Kaji (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.122/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.4.101/30 dev eth1  # Gateway Switch-Intel
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.121  # Default ke Gendou

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Kaji

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.122
	netmask 255.255.255.252
	gateway 10.83.4.121
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Intel (10.83.4.100/30)
auto eth1
iface eth1 inet static
	address 10.83.4.101
	netmask 255.255.255.252
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/kaji.sh ] && bash /root/kaji.sh || true
IFEOF
