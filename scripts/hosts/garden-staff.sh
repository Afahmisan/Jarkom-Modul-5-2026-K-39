#!/bin/bash
# Konfigurasi Host Garden-Staff (Switch-Garden / Gateway Shinji) - Idempotent & Persistent

ip addr replace 10.83.4.2/27 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.2
	netmask 255.255.255.224
	gateway 10.83.4.1
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
