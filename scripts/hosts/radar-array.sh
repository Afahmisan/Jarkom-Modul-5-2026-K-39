#!/bin/bash
# Konfigurasi Host Radar-Array (Switch-Radar / Gateway Makoto) - Idempotent & Persistent

ip addr replace 10.83.4.90/29 dev eth0
ip link set eth0 up
ip route replace default via 10.83.4.89
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.4.90
	netmask 255.255.255.248
	gateway 10.83.4.89
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
