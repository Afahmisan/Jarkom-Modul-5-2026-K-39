#!/bin/bash
# Konfigurasi Router Kensuke (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.154/30 dev eth0  # Link ke Asuka
ip link set eth0 up
ip addr replace 10.83.3.129/26 dev eth1  # Gateway Switch-Bunker
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.153  # Default ke Asuka

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Kensuke

# Upstream ke Asuka
auto eth0
iface eth0 inet static
	address 10.83.4.154
	netmask 255.255.255.252
	gateway 10.83.4.153
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Bunker (10.83.3.128/26)
auto eth1
iface eth1 inet static
	address 10.83.3.129
	netmask 255.255.255.192
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/kensuke.sh ] && bash /root/kensuke.sh || true
IFEOF
