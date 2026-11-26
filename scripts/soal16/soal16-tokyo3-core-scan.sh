#!/bin/bash
# Soal 16 | Node: Tokyo3-Core | Jenis: KONFIGURASI
# LOG SCAN-NERV: lalu REJECT TCP scan Dummy-Plug; pertahankan soal15.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

# Soal 16. Tidak menghapus aturan soal 15.
iptables -N SCAN_NERV 2>/dev/null || true
iptables -F SCAN_NERV
iptables -A SCAN_NERV -j LOG --log-prefix 'SCAN-NERV:'
iptables -A SCAN_NERV -p tcp -j REJECT --reject-with tcp-reset
iptables -C INPUT -s 10.83.4.51 -p tcp -m multiport --dports 22,23,3306 -j SCAN_NERV 2>/dev/null ||
iptables -I INPUT 1 -s 10.83.4.51 -p tcp -m multiport --dports 22,23,3306 -j SCAN_NERV
