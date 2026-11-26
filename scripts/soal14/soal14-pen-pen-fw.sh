#!/bin/bash
# Soal 14 | Node: Pen-Pen | Jenis: KONFIGURASI
# Aturan jadwal ping/TCP 80; argumen asli, cocok, atau tidak.
# Jalankan di console node GNS3 sebagai root; simpan file ini di /root.
set -e
[ "$(id -u)" = 0 ] || { echo "Harus dijalankan sebagai root"; exit 1; }
[ "$(hostname | tr '[:upper:]' '[:lower:]')" = "pen-pen" ] || {
    echo "Script ini untuk Pen-Pen, node sekarang: $(hostname)"; exit 1;
}

# Soal 14. Nilai variabel adalah UTC (WIB dikurangi 7 jam).
PILOT_START="01:00:00"
PILOT_STOP="09:00:00"
PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"
STAF_START="10:00:00"
STAF_STOP="16:00:00"

# Mode demo setara dengan mengubah lima variabel; jam sistem tidak diubah.
MODE=${1:-asli}
case "$MODE" in
    asli) ;;
    cocok)
        PILOT_START="00:00:00"
        PILOT_STOP="23:59:59"
        PILOT_DAYS="Mon,Tue,Wed,Thu,Fri,Sat,Sun"
        STAF_START="00:00:00"
        STAF_STOP="23:59:59"
        ;;
    tidak)
        JAM_UJI=$(date -u -d '+12 hours' +%H)
        PILOT_START="${JAM_UJI}:00:00"
        PILOT_STOP="${JAM_UJI}:00:01"
        PILOT_DAYS="Mon,Tue,Wed,Thu,Fri,Sat,Sun"
        STAF_START="$PILOT_START"
        STAF_STOP="$PILOT_STOP"
        ;;
    *) echo "Gunakan: bash $0 asli|cocok|tidak"; exit 2 ;;
esac
printf 'Mode=%s Pilot=%s-%s (%s) Staf=%s-%s UTC\n' "$MODE" "$PILOT_START" "$PILOT_STOP" "$PILOT_DAYS" "$STAF_START" "$STAF_STOP"
date -u
TZ=Asia/Jakarta date

# Script ini mengelola filter Pen-Pen; listener 80/9000 tidak disentuh.
iptables-restore <<RULES
*filter
:INPUT ACCEPT [0:0]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]
:PEN_VISIT - [0:0]
:PEN_PILOT - [0:0]
:PEN_STAF - [0:0]
-A INPUT -p icmp --icmp-type echo-request -j PEN_VISIT
-A INPUT -p tcp --dport 80 -j PEN_VISIT
-A PEN_VISIT -s 10.83.4.50 -j REJECT
-A PEN_VISIT -s 10.83.4.51 -j REJECT
-A PEN_VISIT -s 10.83.4.102 -j REJECT
-A PEN_VISIT -s 10.83.4.66 -j PEN_PILOT
-A PEN_VISIT -s 10.83.4.67 -j PEN_PILOT
-A PEN_VISIT -s 10.83.4.68 -j PEN_PILOT
-A PEN_VISIT -s 10.83.3.130 -j PEN_PILOT
-A PEN_VISIT -s 10.83.4.74 -j PEN_STAF
-A PEN_VISIT -s 10.83.4.75 -j PEN_STAF
-A PEN_VISIT -j ACCEPT
-A PEN_PILOT -m time --timestart $PILOT_START --timestop $PILOT_STOP --weekdays $PILOT_DAYS -j ACCEPT
-A PEN_PILOT -j REJECT
-A PEN_STAF -m time --timestart $STAF_START --timestop $STAF_STOP -j ACCEPT
-A PEN_STAF -j REJECT
COMMIT
RULES
