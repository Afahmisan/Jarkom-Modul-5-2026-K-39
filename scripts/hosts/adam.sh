#!/bin/bash
# Konfigurasi Host Adam (Switch-Dogma / Gateway Toji) - Idempotent & Persistent

ip addr replace 10.83.4.75/29 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.73
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.75
	netmask 255.255.255.248
	gateway 10.83.4.73
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
