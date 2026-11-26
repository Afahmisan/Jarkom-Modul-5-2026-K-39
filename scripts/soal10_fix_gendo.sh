#!/bin/bash
# SOAL 10 - Pemulihan Sabotase NAT di Router Gendou
# Menghapus rule RETURN yang membuat Switch-Cage (10.83.4.64/29) melewati MASQUERADE
iptables -t nat -D POSTROUTING -s 10.83.4.64/29 -o eth0 -j RETURN 2>/dev/null || true
