#!/bin/bash
# Konfigurasi Router Asuka (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.118/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.4.97/30 dev eth1  # Gateway Switch-Archive
ip link set eth1 up
ip addr replace 10.83.4.153/30 dev eth2  # Link ke Kensuke
ip link set eth2 up
ip addr replace 10.83.4.157/30 dev eth3  # Link ke Ritsuko
ip link set eth3 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.117  # Default ke Gendou
ip route replace 10.83.3.128/26 via 10.83.4.154  # Cabang Kensuke
ip route replace 10.83.4.48/29 via 10.83.4.158  # Cabang Ritsuko

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Asuka

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.118
	netmask 255.255.255.252
	gateway 10.83.4.117
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Archive (10.83.4.96/30)
auto eth1
iface eth1 inet static
	address 10.83.4.97
	netmask 255.255.255.252

# Downstream ke Kensuke (10.83.4.152/30)
auto eth2
iface eth2 inet static
	address 10.83.4.153
	netmask 255.255.255.252
	up ip route replace 10.83.3.128/26 via 10.83.4.154

# Downstream ke Ritsuko (10.83.4.156/30)
auto eth3
iface eth3 inet static
	address 10.83.4.157
	netmask 255.255.255.252
	up ip route replace 10.83.4.48/29 via 10.83.4.158
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/asuka.sh ] && bash /root/asuka.sh || true
IFEOF
