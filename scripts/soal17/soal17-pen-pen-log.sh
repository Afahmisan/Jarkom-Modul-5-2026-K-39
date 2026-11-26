#!/bin/bash
# Soal 17 | Node: Pen-Pen | Jenis: BUKTI
# Argumen reset mengosongkan log sebelum demo; default lihat menampilkan log.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "pen-pen" ] || {
    echo "Script ini untuk Pen-Pen, node sekarang: $(hostname)"; exit 1;
}

MODE=${1:-lihat}
case "$MODE" in
    reset) : > /tmp/nc_9000.log; echo 'Log demo dikosongkan' ;;
    lihat)
        hostname
        if [ -s /tmp/nc_9000.log ]; then cat /tmp/nc_9000.log;
        else echo 'Log kosong: tidak ada pesan'; fi
        ;;
    *) echo 'Gunakan: reset|lihat'; exit 2 ;;
esac
