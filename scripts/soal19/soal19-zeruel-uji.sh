#!/bin/bash
# Soal 19 | Node: Zeruel | Jenis: UJI
# Kontrol Zeruel tetap normal; pengujian terakhir membuktikan isolasi arah masuk.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -u
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "zeruel" ] || {
    echo "Script ini untuk Zeruel, node sekarang: $(hostname)"; exit 1;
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

MODE=${1:-sesudah}
case "$MODE" in sebelum|sesudah) ;; *) echo 'Gunakan sebelum|sesudah'; exit 2 ;; esac
echo "Kondisi: $MODE isolasi"
echo 'Kontrol: internet dan Lilith harus tetap berhasil'
uji_ping 8.8.8.8
uji_tcp 8.8.8.8 53
uji_ping 10.83.4.74
uji_tcp 10.83.4.74 9000
if [ "$MODE" = sebelum ]; then
    echo 'Sebelum isolasi: akses masuk Armisael harus berhasil'
else
    echo 'Setelah isolasi: akses masuk Armisael harus gagal'
fi
uji_ping 10.83.4.83
uji_tcp 10.83.4.83 9000
