#!/bin/bash
# Soal 13 | Node: Magi-Balthasar | Jenis: KONFIGURASI
# Hanya Casper dan empat Pilot boleh mengakses TCP 5000/5001.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-balthasar" ] || {
    echo "Script ini untuk Magi-Balthasar, node sekarang: $(hostname)"; exit 1;
}

# Soal 13. Jalankan di Magi-Balthasar.
iptables-restore <<'RULES'
*filter
:INPUT ACCEPT [0:0]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]
:MAGI_PORTS - [0:0]
-A INPUT -p tcp -m multiport --dports 5000,5001 -j MAGI_PORTS
-A MAGI_PORTS -s 10.83.4.58 -j ACCEPT
-A MAGI_PORTS -s 10.83.4.66 -j ACCEPT
-A MAGI_PORTS -s 10.83.4.67 -j ACCEPT
-A MAGI_PORTS -s 10.83.4.68 -j ACCEPT
-A MAGI_PORTS -s 10.83.3.130 -j ACCEPT
-A MAGI_PORTS -p tcp -j REJECT --reject-with tcp-reset
COMMIT
RULES
