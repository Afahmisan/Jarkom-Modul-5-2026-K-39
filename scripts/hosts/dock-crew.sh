#!/bin/bash
# Konfigurasi Host Dock-Crew (Switch-Dock / Gateway Mari) - Idempotent & Persistent

ip addr replace 10.83.4.34/28 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.33
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.34
	netmask 255.255.255.240
	gateway 10.83.4.33
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
