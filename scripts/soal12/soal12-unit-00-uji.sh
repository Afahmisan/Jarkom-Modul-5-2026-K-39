#!/bin/bash
# Soal 12 | Node: Unit-00 | Jenis: UJI
# Setelah perbaikan: TCP berhasil dan pesan diterima Casper; ping tetap gagal.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "unit-00" ] || {
    echo "Script ini untuk Unit-00, node sekarang: $(hostname)"; exit 1;
}

# Script uji mencetak hasil dan exit code; cocokkan dengan target pada README.
# Gagal menemukan nc bukan bukti pemblokiran firewall.
command -v nc.traditional >/dev/null 2>&1 || {
    echo "netcat belum terpasang; jalankan 00-node-install-tools.sh dahulu"; exit 127;
}
hostname
uji_ping() {
    echo "PING -> $1"
    ping -c 3 -W 1 "$1"
    STATUS=$?
    echo "exit=$STATUS"
}
uji_tcp() {
    echo "TCP -> $1:$2"
    time nc.traditional -nzv -w 3 "$1" "$2"
    STATUS=$?
    echo "exit=$STATUS"
}
lihat_layanan() {
    echo "RESPON -> $1:$2"
    nc.traditional -n -w 2 "$1" "$2" < /dev/null
    STATUS=$?
    echo "exit=$STATUS"
}

uji_tcp 10.83.4.58 5000
printf 'Uji soal12 dari Unit-00\n' | nc.traditional -n -w 2 -q 1 10.83.4.58 5000
echo "exit=$?"
uji_ping 10.83.4.58
