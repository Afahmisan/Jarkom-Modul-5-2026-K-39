#!/bin/bash
# Soal 20 | Node: Fuyutsuki | Jenis: BUKTI
# Bandingkan jumlah baris hasil dua putaran dan tampilkan rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "fuyutsuki" ] || {
    echo "Script ini untuk Fuyutsuki, node sekarang: $(hostname)"; exit 1;
}

wc -l /root/fuyutsuki.r1.filter /root/fuyutsuki.r2.filter
wc -l /root/fuyutsuki.r1.nat /root/fuyutsuki.r2.nat
diff -u /root/fuyutsuki.r1.filter /root/fuyutsuki.r2.filter
diff -u /root/fuyutsuki.r1.nat /root/fuyutsuki.r2.nat
diff -u /root/fuyutsuki.r1.routes /root/fuyutsuki.r2.routes
ip route
