#!/bin/bash
# Soal 19 | Node: Armisael | Jenis: UJI
# Jalankan setelah link Armisael di-Suspend dari GNS3; seluruh akses harus gagal.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "armisael" ] || {
    echo "Script ini untuk Armisael, node sekarang: $(hostname)"; exit 1;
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

uji_ping 8.8.8.8
uji_ping 10.83.4.82
uji_ping 10.83.4.74
uji_ping 10.83.4.81
uji_tcp 8.8.8.8 53
uji_tcp 10.83.4.82 9000
uji_tcp 10.83.4.74 9000
