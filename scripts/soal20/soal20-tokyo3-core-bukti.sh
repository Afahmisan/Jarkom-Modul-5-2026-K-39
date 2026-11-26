#!/bin/bash
# Soal 20 | Node: Tokyo3-Core | Jenis: BUKTI
# Bandingkan jumlah baris hasil dua putaran dan tampilkan rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "tokyo3-core" ] || {
    echo "Script ini untuk Tokyo3-Core, node sekarang: $(hostname)"; exit 1;
}

wc -l /root/tokyo3-core.r1.filter /root/tokyo3-core.r2.filter
wc -l /root/tokyo3-core.r1.nat /root/tokyo3-core.r2.nat
diff -u /root/tokyo3-core.r1.filter /root/tokyo3-core.r2.filter
diff -u /root/tokyo3-core.r1.nat /root/tokyo3-core.r2.nat
diff -u /root/tokyo3-core.r1.routes /root/tokyo3-core.r2.routes
ip route
