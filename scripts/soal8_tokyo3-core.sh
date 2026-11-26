#!/bin/bash
# SOAL 8 - Tokyo3-Core (install iptables & netcat-traditional + TCP 80 & 8080 responder)
apt-get update && apt-get install -y iptables netcat-traditional

pkill -f "nc.traditional -l -p 80 " 2>/dev/null || true
pkill -f "nc.traditional -l -p 8080" 2>/dev/null || true
nohup bash -c 'while true; do printf "Welcome to %s\n" "$(hostname)" | nc.traditional -l -p 80 -q 1 >/dev/null 2>&1; done' >/dev/null 2>&1 &
nohup bash -c 'while true; do printf "syifa imutz\n" | nc.traditional -l -p 8080 -q 1 >/dev/null 2>&1; done' >/dev/null 2>&1 &
echo "Tokyo3-Core responder TCP 80 (Welcome to $(hostname)) & 8080 (syifa imutz) aktif"
