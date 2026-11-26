#!/bin/bash
# Soal 15 | Node: Tokyo3-Core | Jenis: KONFIGURASI
# Batasi echo-request masuk menjadi rata-rata 5/detik, burst 1.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

# Soal 15. Soal 16 ditambahkan melalui file terpisah bila sudah ada.
iptables-restore <<'RULES'
*filter
:INPUT ACCEPT [0:0]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]
:PING_NERV - [0:0]
-A INPUT -p icmp --icmp-type echo-request -j PING_NERV
-A PING_NERV -m limit --limit 5/second --limit-burst 1 -j ACCEPT
-A PING_NERV -j DROP
COMMIT
RULES

# Pasang kembali soal16 jika file-nya sudah ada di node ini.
if [ -f /root/soal16-tokyo3-core-scan.sh ]; then
    bash /root/soal16-tokyo3-core-scan.sh
elif [ -f /root/tokyo3-core-scan.sh ]; then
    bash /root/tokyo3-core-scan.sh
fi
