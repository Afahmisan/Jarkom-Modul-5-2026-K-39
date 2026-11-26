#!/bin/bash
# SOAL 9 - Pemulihan 4 Sabotase Routing di Router Shigeru

# 1. Aktifkan kembali IP forwarding
sysctl -w net.ipv4.ip_forward=1

# 2. Hapus policy routing rule (pref 90: iif eth1 lookup 100) & bersihkan table 100
ip rule del pref 90 2>/dev/null || ip rule del iif eth1 lookup 100 2>/dev/null || true
ip route flush table 100 2>/dev/null || true

# 3. Hapus rute blackhole menuju Switch-Dogma (Lilith: 10.83.4.72/29)
ip route del blackhole 10.83.4.72/29 2>/dev/null || true

# 4. Kembalikan default route ke Gendou (10.83.4.129 dev eth0)
ip route replace default via 10.83.4.129 dev eth0
