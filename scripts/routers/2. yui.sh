#!/bin/bash
# Konfigurasi Router Yui (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.110/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.3.1/25 dev eth1  # Gateway Switch-Hangar
ip link set eth1 up
ip addr replace 10.83.4.137/30 dev eth2  # Link ke Mari
ip link set eth2 up
ip addr replace 10.83.4.141/30 dev eth3  # Link ke Rei
ip link set eth3 up
ip addr replace 10.83.4.145/30 dev eth4  # Link ke Shinji
ip link set eth4 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.109  # Default ke Gendou
ip route replace 10.83.4.32/28 via 10.83.4.138  # Cabang Mari
ip route replace 10.83.0.0/23 via 10.83.4.142  # Cabang Rei
ip route replace 10.83.4.0/27 via 10.83.4.146  # Cabang Shinji

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Yui

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.110
	netmask 255.255.255.252
	gateway 10.83.4.109
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Hangar (10.83.3.0/25)
auto eth1
iface eth1 inet static
	address 10.83.3.1
	netmask 255.255.255.128

# Downstream ke Mari (10.83.4.136/30)
auto eth2
iface eth2 inet static
	address 10.83.4.137
	netmask 255.255.255.252
	up ip route replace 10.83.4.32/28 via 10.83.4.138

# Downstream ke Rei (10.83.4.140/30)
auto eth3
iface eth3 inet static
	address 10.83.4.141
	netmask 255.255.255.252
	up ip route replace 10.83.0.0/23 via 10.83.4.142

# Downstream ke Shinji (10.83.4.144/30)
auto eth4
iface eth4 inet static
	address 10.83.4.145
	netmask 255.255.255.252
	up ip route replace 10.83.4.0/27 via 10.83.4.146
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/yui.sh ] && bash /root/yui.sh || true
IFEOF
