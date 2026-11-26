#!/bin/bash
# Konfigurasi Lengkap Router Gendou (Soal 2, 3, 4, 5 - Idempotent & Persistent)

# --- SOAL 2: IP Forwarding & Interface ---
sysctl -w net.ipv4.ip_forward=1

# eth0: NAT1 (DHCP)
ip link set eth0 up
ip -4 addr show eth0 | grep -q inet || dhclient eth0

ip addr replace 10.83.4.105/30 dev eth1  # Gateway Switch-Cmd
ip link set eth1 up
ip addr replace 10.83.4.109/30 dev eth2  # Link ke Yui
ip link set eth2 up
ip addr replace 10.83.4.113/30 dev eth3  # Link ke Hikari
ip link set eth3 up
ip addr replace 10.83.4.117/30 dev eth4  # Link ke Asuka
ip link set eth4 up
ip addr replace 10.83.4.121/30 dev eth5  # Link ke Kaji
ip link set eth5 up
ip addr replace 10.83.4.125/30 dev eth6  # Link ke Misato
ip link set eth6 up
ip addr replace 10.83.4.129/30 dev eth7  # Link ke Shigeru
ip link set eth7 up
ip addr replace 10.83.4.133/30 dev eth8  # Link ke Fuyutsuki
ip link set eth8 up

# --- SOAL 3: Static Routing (minimal & CIDR summarized) ---
ip route replace 10.83.0.0/23 via 10.83.4.110    # Cabang Yui
ip route replace 10.83.3.0/25 via 10.83.4.110    # Cabang Yui
ip route replace 10.83.4.0/27 via 10.83.4.110    # Cabang Yui
ip route replace 10.83.4.32/28 via 10.83.4.110   # Cabang Yui
ip route replace 10.83.4.136/29 via 10.83.4.110  # Cabang Yui (Summary L8+L9)
ip route replace 10.83.4.144/30 via 10.83.4.110  # Cabang Yui
ip route replace 10.83.2.0/24 via 10.83.4.114    # Cabang Hikari
ip route replace 10.83.3.224/27 via 10.83.4.114  # Cabang Hikari
ip route replace 10.83.4.148/30 via 10.83.4.114  # Cabang Hikari
ip route replace 10.83.3.128/26 via 10.83.4.118  # Cabang Asuka
ip route replace 10.83.4.48/29 via 10.83.4.118   # Cabang Asuka
ip route replace 10.83.4.96/30 via 10.83.4.118   # Cabang Asuka
ip route replace 10.83.4.152/29 via 10.83.4.118  # Cabang Asuka (Summary L12+L13)
ip route replace 10.83.4.100/30 via 10.83.4.122  # Cabang Kaji
ip route replace 10.83.4.64/29 via 10.83.4.126   # Cabang Misato
ip route replace 10.83.4.80/28 via 10.83.4.130   # Cabang Shigeru (Summary Monolith+Radar)
ip route replace 10.83.4.168/30 via 10.83.4.130  # Cabang Shigeru
ip route replace 10.83.3.192/27 via 10.83.4.134  # Cabang Fuyutsuki
ip route replace 10.83.4.56/29 via 10.83.4.134   # Cabang Fuyutsuki
ip route replace 10.83.4.72/29 via 10.83.4.134   # Cabang Fuyutsuki
ip route replace 10.83.4.160/29 via 10.83.4.134  # Cabang Fuyutsuki (Summary L14+L15)

# --- SOAL 4 & 5: NAT Masquerade + Perimeter Firewall (Idempotent) ---
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X

# Policy default: kunci pintu depan (INPUT & FORWARD DROP)
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# INPUT: loopback, balasan koneksi, DHCP dari NAT1, dan traffic internal ke Gendou
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT
iptables -A INPUT ! -i eth0 -s 10.83.0.0/16 -j ACCEPT

# FORWARD: (a) balasan koneksi, (b) internal -> internet, (c) antar-LAN
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD ! -i eth0 -o eth0 -s 10.83.0.0/16 -j ACCEPT
iptables -A FORWARD ! -i eth0 ! -o eth0 -s 10.83.0.0/16 -d 10.83.0.0/16 -j ACCEPT

# NAT (Soal 4): hanya prefix internal keluar lewat NAT1 (eth0) yang di-MASQUERADE
iptables -t nat -A POSTROUTING -s 10.83.0.0/16 -o eth0 -j MASQUERADE

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Gendou

auto eth0
iface eth0 inet dhcp

# LAN lokal Switch-Cmd (10.83.4.104/30)
auto eth1
iface eth1 inet static
	address 10.83.4.105
	netmask 255.255.255.252

# Downstream ke Yui (10.83.4.108/30)
auto eth2
iface eth2 inet static
	address 10.83.4.109
	netmask 255.255.255.252
	up ip route replace 10.83.0.0/23 via 10.83.4.110
	up ip route replace 10.83.3.0/25 via 10.83.4.110
	up ip route replace 10.83.4.0/27 via 10.83.4.110
	up ip route replace 10.83.4.32/28 via 10.83.4.110
	up ip route replace 10.83.4.136/29 via 10.83.4.110
	up ip route replace 10.83.4.144/30 via 10.83.4.110

# Downstream ke Hikari (10.83.4.112/30)
auto eth3
iface eth3 inet static
	address 10.83.4.113
	netmask 255.255.255.252
	up ip route replace 10.83.2.0/24 via 10.83.4.114
	up ip route replace 10.83.3.224/27 via 10.83.4.114
	up ip route replace 10.83.4.148/30 via 10.83.4.114

# Downstream ke Asuka (10.83.4.116/30)
auto eth4
iface eth4 inet static
	address 10.83.4.117
	netmask 255.255.255.252
	up ip route replace 10.83.3.128/26 via 10.83.4.118
	up ip route replace 10.83.4.48/29 via 10.83.4.118
	up ip route replace 10.83.4.96/30 via 10.83.4.118
	up ip route replace 10.83.4.152/29 via 10.83.4.118

# Downstream ke Kaji (10.83.4.120/30)
auto eth5
iface eth5 inet static
	address 10.83.4.121
	netmask 255.255.255.252
	up ip route replace 10.83.4.100/30 via 10.83.4.122

# Downstream ke Misato (10.83.4.124/30)
auto eth6
iface eth6 inet static
	address 10.83.4.125
	netmask 255.255.255.252
	up ip route replace 10.83.4.64/29 via 10.83.4.126

# Downstream ke Shigeru (10.83.4.128/30)
auto eth7
iface eth7 inet static
	address 10.83.4.129
	netmask 255.255.255.252
	up ip route replace 10.83.4.80/28 via 10.83.4.130
	up ip route replace 10.83.4.168/30 via 10.83.4.130

# Downstream ke Fuyutsuki (10.83.4.132/30)
auto eth8
iface eth8 inet static
	address 10.83.4.133
	netmask 255.255.255.252
	up ip route replace 10.83.3.192/27 via 10.83.4.134
	up ip route replace 10.83.4.56/29 via 10.83.4.134
	up ip route replace 10.83.4.72/29 via 10.83.4.134
	up ip route replace 10.83.4.160/29 via 10.83.4.134
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/gendo.sh ] && bash /root/gendo.sh || true
IFEOF
