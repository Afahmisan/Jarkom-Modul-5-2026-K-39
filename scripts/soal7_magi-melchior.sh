#!/bin/bash
# SOAL 7 - Magi-Melchior (install iptables & netcat-traditional + listener TCP 5000)
apt-get update && apt-get install -y iptables netcat-traditional

pkill -f "nc.traditional -l -p 5000" 2>/dev/null || true
nohup bash -c 'while true; do nc.traditional -l -p 5000 >> /tmp/nc_5000.log 2>&1; done' >/dev/null 2>&1 &
echo "Magi-Melchior listener TCP 5000 aktif (log: /tmp/nc_5000.log)"
