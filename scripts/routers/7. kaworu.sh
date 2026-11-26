#!/bin/bash
# Konfigurasi Router Kaworu (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.150/30 dev eth0  # Link ke Hikari
ip link set eth0 up
ip addr replace 10.83.3.225/27 dev eth1  # Gateway Switch-Relay
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.149  # Default ke Hikari

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Kaworu

# Upstream ke Hikari
auto eth0
iface eth0 inet static
	address 10.83.4.150
	netmask 255.255.255.252
	gateway 10.83.4.149
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Relay (10.83.3.224/27)
auto eth1
iface eth1 inet static
	address 10.83.3.225
	netmask 255.255.255.224
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/kaworu.sh ] && bash /root/kaworu.sh || true
IFEOF
