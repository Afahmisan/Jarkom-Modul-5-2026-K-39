#!/bin/bash
# Soal 20 | Node: Magi-Casper | Jenis: BUKTI
# Bandingkan jumlah baris hasil dua putaran dan tampilkan rute.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

wc -l /root/magi-casper.r1.filter /root/magi-casper.r2.filter
wc -l /root/magi-casper.r1.nat /root/magi-casper.r2.nat
diff -u /root/magi-casper.r1.filter /root/magi-casper.r2.filter
diff -u /root/magi-casper.r1.nat /root/magi-casper.r2.nat
diff -u /root/magi-casper.r1.routes /root/magi-casper.r2.routes
ip route
