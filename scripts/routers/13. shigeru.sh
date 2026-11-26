#!/bin/bash
# Konfigurasi Router Shigeru (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.130/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.4.81/29 dev eth1  # Gateway Switch-Monolith
ip link set eth1 up
ip addr replace 10.83.4.169/30 dev eth2  # Link ke Makoto
ip link set eth2 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.129  # Default ke Gendou
ip route replace 10.83.4.88/29 via 10.83.4.170  # Cabang Makoto

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Shigeru

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.130
	netmask 255.255.255.252
	gateway 10.83.4.129
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Monolith (10.83.4.80/29)
auto eth1
iface eth1 inet static
	address 10.83.4.81
	netmask 255.255.255.248

# Downstream ke Makoto (10.83.4.168/30)
auto eth2
iface eth2 inet static
	address 10.83.4.169
	netmask 255.255.255.252
	up ip route replace 10.83.4.88/29 via 10.83.4.170
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/shigeru.sh ] && bash /root/shigeru.sh || true
IFEOF
