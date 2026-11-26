#!/bin/bash
# SOAL 7 - Magi-Balthasar (install iptables & netcat-traditional + listener TCP 5000 & 5001)
apt-get update && apt-get install -y iptables netcat-traditional

pkill -f "nc.traditional -l -p 5000" 2>/dev/null || true
pkill -f "nc.traditional -l -p 5001" 2>/dev/null || true
nohup bash -c 'while true; do nc.traditional -l -p 5000 >> /tmp/nc_5000.log 2>&1; done' >/dev/null 2>&1 &
nohup bash -c 'while true; do nc.traditional -l -p 5001 >> /tmp/nc_5001.log 2>&1; done' >/dev/null 2>&1 &
echo "Magi-Balthasar listener TCP 5000 & 5001 aktif (log: /tmp/nc_5000.log & /tmp/nc_5001.log)"
