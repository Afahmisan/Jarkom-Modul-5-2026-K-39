#!/bin/bash
# SOAL 10 - Pemulihan Sabotase NAT di Router Misato
# Menghapus rule SNAT palsu (172.31.99.1) untuk Switch-Cage (10.83.4.64/29)
iptables -t nat -D POSTROUTING -s 10.83.4.64/29 ! -d 10.83.0.0/16 -o eth0 -j SNAT --to-source 172.31.99.1 2>/dev/null || iptables -t nat -F POSTROUTING
