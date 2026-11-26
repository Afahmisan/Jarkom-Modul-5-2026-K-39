#!/bin/bash
# Konfigurasi Router Maya (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.162/30 dev eth0  # Link ke Fuyutsuki
ip link set eth0 up
ip addr replace 10.83.3.193/27 dev eth1  # Gateway Switch-Medic
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.161  # Default ke Fuyutsuki

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Maya

# Upstream ke Fuyutsuki
auto eth0
iface eth0 inet static
	address 10.83.4.162
	netmask 255.255.255.252
	gateway 10.83.4.161
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Medic (10.83.3.192/27)
auto eth1
iface eth1 inet static
	address 10.83.3.193
	netmask 255.255.255.224
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/maya.sh ] && bash /root/maya.sh || true
IFEOF
