#!/bin/bash
# Konfigurasi Host Quarters (Switch-Quarters / Gateway Rei) - Idempotent & Persistent

ip addr replace 10.83.0.2/23 dev eth0
ip link set eth0 up
ip route replace default via 10.83.0.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.0.2
	netmask 255.255.254.0
	gateway 10.83.0.1
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
