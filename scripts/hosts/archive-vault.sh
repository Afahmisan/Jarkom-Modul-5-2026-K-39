#!/bin/bash
# Konfigurasi Host Archive-Vault (Switch-Archive / Gateway Asuka) - Idempotent & Persistent

ip addr replace 10.83.4.98/30 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.97
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.98
	netmask 255.255.255.252
	gateway 10.83.4.97
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
