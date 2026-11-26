#!/bin/bash
# Soal 4: Akses Internet via NAT Masquerade di Router Gendou

command -v iptables >/dev/null || (apt-get update && apt-get install -y iptables)

iptables -t nat -F
iptables -t nat -A POSTROUTING -s 10.83.0.0/16 -o eth0 -j MASQUERADE
