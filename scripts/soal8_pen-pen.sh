#!/bin/bash
# SOAL 8 - Pen-Pen (install iptables & netcat-traditional + TCP 80 responder)
apt-get update && apt-get install -y iptables netcat-traditional

pkill -f "nc.traditional -l -p 80" 2>/dev/null || true
nohup bash -c 'while true; do printf "Welcome to %s\n" "$(hostname)" | nc.traditional -l -p 80 -q 1 >/dev/null 2>&1; done' >/dev/null 2>&1 &
echo "Pen-Pen responder TCP 80 aktif: Welcome to $(hostname)"
