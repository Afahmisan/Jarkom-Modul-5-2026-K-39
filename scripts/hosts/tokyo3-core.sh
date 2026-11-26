#!/bin/bash
# Konfigurasi Host Tokyo3-Core (Switch-Cmd / Gateway Gendou) - Idempotent & Persistent

ip addr replace 10.83.4.106/30 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.105
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.106
	netmask 255.255.255.252
	gateway 10.83.4.105
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
