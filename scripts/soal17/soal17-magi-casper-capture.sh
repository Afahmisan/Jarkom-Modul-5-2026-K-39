#!/bin/bash
# Soal 17 | Node: Magi-Casper | Jenis: BUKTI OPSIONAL
# Jalankan pada console A; kirim dari console B; hentikan capture dengan Ctrl+C.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
}

if ! command -v tcpdump >/dev/null 2>&1; then
    apt-get update
    apt-get install -y tcpdump
fi
exec tcpdump -ni eth0 'tcp port 9000'
