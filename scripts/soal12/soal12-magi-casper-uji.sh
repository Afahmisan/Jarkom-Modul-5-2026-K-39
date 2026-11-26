#!/bin/bash
# Soal 12 | Node: Magi-Casper | Jenis: UJI
# Bandingkan gejala rusak dan keadaan setelah diperbaiki; update harus benar-benar berhasil mengambil indeks.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "magi-casper" ] || {
    echo "Script ini untuk Magi-Casper, node sekarang: $(hostname)"; exit 1;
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

iptables -S
uji_ping 8.8.8.8
getent hosts deb.debian.org
apt-get update
ss -lntp
tail -n 10 /tmp/nc_5000.log
