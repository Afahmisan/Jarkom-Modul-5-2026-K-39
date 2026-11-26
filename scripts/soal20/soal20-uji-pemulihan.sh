#!/bin/bash
# Soal20 | Jalankan TERPISAH di Fuyutsuki, Magi-Casper, Tokyo3-Core.
# Penghapusan lalu pemulihan sungguhan dua putaran; lanjutkan uji fungsi.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo 'Harus root'; exit 1; }
NODE=${1:?Gunakan fuyutsuki atau magi-casper atau tokyo3-core}
case "$NODE" in fuyutsuki|magi-casper|tokyo3-core) ;; *) exit 2 ;; esac
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "$NODE" ] || {
    echo 'Argumen tidak cocok dengan hostname'; exit 1;
}
test -f "/root/$NODE.sh"

# Hindari mengambil snapshot firewall kosong dari pengujian yang belum pulih.
case "$NODE" in
    fuyutsuki)
        iptables -t nat -C NERV17_PRE -i eth1 -s 10.83.4.58 -d 10.83.4.82 -p tcp -j DNAT --to-destination 10.83.3.194
        iptables -t nat -C NERV17_POST -o eth2 -s 10.83.4.58 -d 10.83.3.194 -p tcp -m conntrack --ctorigdst 10.83.4.82 -j SNAT --to-source 10.83.4.161
        ;;
    magi-casper)
        iptables -S INPUT | grep -qx -- '-P INPUT DROP'
        iptables -C INPUT -p icmp --icmp-type echo-request -j DROP
        iptables -C INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
        iptables -C INPUT -p tcp --dport 5000 -m conntrack --ctstate NEW -j ACCEPT
        ;;
    tokyo3-core)
        iptables -C INPUT -p icmp --icmp-type echo-request -j PING_NERV
        iptables -C INPUT -s 10.83.4.51 -p tcp -m multiport --dports 22,23,3306 -j SCAN_NERV
        ;;
esac

# Arsipkan snapshot lama sebelum membuat snapshot sesi baru.
RUN_DIR="/root/soal20-${NODE}-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$RUN_DIR"
if [ -f "/root/$NODE.rules" ]; then
    cp "/root/$NODE.rules" "$RUN_DIR/snapshot-sebelumnya.rules"
fi
iptables-save > "/root/$NODE.rules"
cp "/root/$NODE.rules" "$RUN_DIR/awal.rules"
iptables -S > "/root/$NODE.before.filter"
iptables -t nat -S > "/root/$NODE.before.nat"
ip -4 route show table main > "/root/$NODE.before.routes"
for PART in filter nat routes; do
    cp "/root/$NODE.before.$PART" "$RUN_DIR/awal.$PART"
done
echo "Backup: /root/$NODE.rules | Arsip sesi: $RUN_DIR"
echo 'Jika pengujian berhenti: restore file .rules lalu jalankan /root/<nama>.sh.'

for ROUND in 1 2; do
    echo "===== PUTARAN $ROUND: HAPUS ====="
    for TABLE in raw mangle nat filter security; do
        if iptables -t "$TABLE" -S >/dev/null 2>&1; then
            while read -r FLAG CHAIN REST; do
                if [ "$FLAG" = '-P' ]; then
                    iptables -t "$TABLE" -P "$CHAIN" ACCEPT
                fi
            done < <(iptables -t "$TABLE" -S)
            iptables -t "$TABLE" -F
            iptables -t "$TABLE" -X
        fi
    done
    ip route del default
    if [ "$NODE" = fuyutsuki ]; then
        ip route del 10.83.3.192/27
        ip route del 10.83.4.72/29
    fi
    iptables -S
    iptables -t nat -S
    ip route

    echo "===== PUTARAN $ROUND: PULIHKAN ====="
    iptables-restore < "/root/$NODE.rules"
    bash "/root/$NODE.sh"
    iptables -S > "/root/$NODE.r$ROUND.filter"
    iptables -t nat -S > "/root/$NODE.r$ROUND.nat"
    ip -4 route show table main > "/root/$NODE.r$ROUND.routes"
    for PART in filter nat routes; do
        cp "/root/$NODE.r$ROUND.$PART" "$RUN_DIR/r$ROUND.$PART"
    done
    echo "Putaran $ROUND: jumlah baris FILTER"
    wc -l < "/root/$NODE.r$ROUND.filter"
    echo "Putaran $ROUND: jumlah baris NAT"
    wc -l < "/root/$NODE.r$ROUND.nat"
done

for PART in filter nat routes; do
    diff -u "/root/$NODE.before.$PART" "/root/$NODE.r1.$PART"
    diff -u "/root/$NODE.r1.$PART" "/root/$NODE.r2.$PART"
done
echo 'LULUS STRUKTUR: kondisi awal, putaran 1, dan putaran 2 identik.'
echo 'Lanjutkan uji fungsi; pesan ini bukan hasil uji konektivitas.'
