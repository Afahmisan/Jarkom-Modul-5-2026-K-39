#!/bin/bash
# Konfigurasi Host Sachiel (Switch-Bunker / Gateway Kensuke) - Idempotent & Persistent

ip addr replace 10.83.3.130/26 dev eth0
ip link set eth0 up
ip route replace default via 10.83.3.129
echo "nameserver 8.8.8.8" > /etc/resolv.conf

cat << 'EOF' > /etc/network/interfaces
auto eth0
iface eth0 inet static
	address 10.83.3.130
	netmask 255.255.255.192
	gateway 10.83.3.129
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf
EOF
