#!/bin/bash
# Konfigurasi Router Hikari (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.114/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.2.1/24 dev eth1  # Gateway Switch-Comm
ip link set eth1 up
ip addr replace 10.83.4.149/30 dev eth2  # Link ke Kaworu
ip link set eth2 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.113  # Default ke Gendou
ip route replace 10.83.3.224/27 via 10.83.4.150  # Cabang Kaworu

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Hikari

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.114
	netmask 255.255.255.252
	gateway 10.83.4.113
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Comm (10.83.2.0/24)
auto eth1
iface eth1 inet static
	address 10.83.2.1
	netmask 255.255.255.0

# Downstream ke Kaworu (10.83.4.148/30)
auto eth2
iface eth2 inet static
	address 10.83.4.149
	netmask 255.255.255.252
	up ip route replace 10.83.3.224/27 via 10.83.4.150
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/hikari.sh ] && bash /root/hikari.sh || true
IFEOF
