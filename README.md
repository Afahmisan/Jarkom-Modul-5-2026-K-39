# Laporan Resmi Praktikum Modul 5: Operation Geofront (Kelompok K-39)

| Nama | NRP | Pengerjaan | 
|---|---|---|
| Asfia Fahmisan | 5027251043 |1-10 |
| Muhammad Atallah Mas'udi | 5027251071 |11-20| 

## Daftar Isi

- [Ringkasan Arsitektur](#ringkasan-arsitektur)
- [Struktur Repositori](#struktur-repositori)
- [Bagian 1: Soal 1 sampai 10 (Asfia Fahmisan)](#bagian-1-soal-1-sampai-10-asfia-fahmisan)
  - [Soal 1: Perancangan Alamat VLSM dan Pohon IP](#soal-1-perancangan-alamat-vlsm-dan-pohon-ip)
  - [Soal 2: Perakitan Topologi, IP Router, dan IP Forwarding](#soal-2-perakitan-topologi-ip-router-dan-ip-forwarding)
  - [Soal 3: Static Routing Minimal dan CIDR Summarization](#soal-3-static-routing-minimal-dan-cidr-summarization)
  - [Soal 4: Akses Internet melalui NAT Masquerade dan DNS](#soal-4-akses-internet-melalui-nat-masquerade-dan-dns)
  - [Soal 5: Penguncian Perimeter Gendou](#soal-5-penguncian-perimeter-gendou)
  - [Soal 6: IP Statis Permanen Seluruh Host](#soal-6-ip-statis-permanen-seluruh-host)
  - [Soal 7: Aktivasi Layanan MAGI](#soal-7-aktivasi-layanan-magi)
  - [Soal 8: Layanan Normal Pen-Pen dan Tokyo3-Core](#soal-8-layanan-normal-pen-pen-dan-tokyo3-core)
  - [Soal 9: Investigasi Sabotase Routing di Shigeru](#soal-9-investigasi-sabotase-routing-di-shigeru)
  - [Soal 10: Investigasi Sabotase NAT di Misato dan Gendou](#soal-10-investigasi-sabotase-nat-di-misato-dan-gendou)
- [Bagian 2: Soal 11 sampai 20 (Muhammad Atallah Mas'udi)](#bagian-2-soal-11-sampai-20-muhammad-atallah-masudi)

---

## Ringkasan Arsitektur

Jaringan Geofront dibangun di GNS3 menggunakan image Docker `ardhptr21/debinet:latest` untuk seluruh 17 router dan 25 container host, ditambah 17 ethernet switch dan 1 node `NAT1`. Seluruh pengalamatan berasal dari prefix kelompok `10.83.0.0/16` dan seluruh alokasi 33 subnet (17 LAN dan 16 link antar-router) muat rapat di blok `10.83.0.0` sampai `10.83.4.171` (di dalam `10.83.0.0/21`).

Agar pemasangan kabel di 17 router tidak tertukar, kami menerapkan satu konvensi port yang sama di setiap router:

- `eth0` selalu menghadap ke atas (ke router induk; khusus `Gendou` menghadap ke `NAT1` dengan DHCP).
- `eth1` selalu menghadap ke switch LAN lokal milik router tersebut.
- `eth2` dan seterusnya menghadap ke router anak di bawahnya.

Pada setiap link `/30` antar-router, router induk mendapat IP usable pertama dan router anak mendapat IP usable kedua. Semua script konfigurasi router dan host juga menulis ke `/etc/network/interfaces` agar IP, gateway, `ip_forward`, DNS, dan rute tetap aktif saat node di-restart.

---

## Struktur Repositori

```text
Jarkom-Modul-5-2026-K-39/
├── README.md                     # Laporan resmi ini
├── vlsm_blueprint.md             # Tabel lengkap 33 subnet, daftar IP 25 host, dan peta port
├── vlsm_tabel_10.83.csv          # Data VLSM siap impor ke spreadsheet
├── tabel_colok_kabel_gns3.md     # Daftar lengkap 59 kabel per cabang dan per subnet
├── tree_vlsm_10.83.png           # Gambar pohon pembagian IP resolusi penuh
├── configs/
│   ├── routers/                  # 17 file /etc/network/interfaces router
│   └── hosts/                    # 25 file /etc/network/interfaces host
├── scripts/
│   ├── routers/                  # 17 script setup router (1. gendo.sh s.d. 17. toji.sh)
│   ├── hosts/                    # 25 script setup host (IP statis permanen)
│   ├── soal4_nat_gendo.sh        # Aturan NAT Masquerade di Gendou
│   ├── soal5_gendo.sh            # Script lengkap /root/gendo.sh (Soal 2-5, idempotent)
│   ├── soal7_magi-*.sh           # Instalasi dan listener MAGI (port 5000 dan 5001)
│   ├── soal8_pen-pen.sh          # Responder port 80 Pen-Pen
│   ├── soal8_tokyo3-core.sh      # Responder port 80 dan 8080 Tokyo3-Core
│   ├── soal9_fix_shigeru.sh      # Pemulihan 4 sabotase routing di Shigeru
│   ├── soal10_fix_misato.sh      # Pemulihan SNAT palsu di Misato
│   └── soal10_fix_gendo.sh       # Pemulihan bypass RETURN di Gendou
└── images/                       # Seluruh tangkapan layar bukti pengujian
```

---

## Bagian 1: Soal 1 sampai 10 (Asfia Fahmisan)

### Soal 1: Perancangan Alamat VLSM dan Pohon IP

Pembagian alamat memakai metode VLSM dari `10.83.0.0/16` untuk 17 LAN dan 16 link `/30` antar-router. Setiap LAN menghitung kebutuhan host ditambah 1 alamat gateway router. Saat ukuran prefix sama, urutan mengikuti aturan soal: LAN didahulukan daripada link, lalu mengikuti urutan tabel host.

Pohon pembagian IP di bawah melingkari 5 subnet yang dilewati jalur dari `Dummy-Plug` ke `Armisael`: `Switch-Lab` (`10.83.4.48/29`), `Link Asuka-Ritsuko` (`10.83.4.156/30`), `Link Gendou-Asuka` (`10.83.4.116/30`), `Link Gendou-Shigeru` (`10.83.4.128/30`), dan `Switch-Monolith` (`10.83.4.80/29`).

![Pohon pembagian IP VLSM 10.83.0.0/16 dengan lima subnet jalur Dummy-Plug ke Armisael dilingkari merah](images/soal1_tree_vlsm_10.83.png)

#### Contoh Perhitungan Satu Subnet: Switch-Garden (Router Shinji)

Switch-Garden melayani `Garden-Staff` sebanyak 14 host. Karena gateway router juga memakai 1 alamat usable, total kebutuhan alamat usable adalah `14 + 1 = 15`.

1. Cek `/28`: jumlah usable adalah $2^4 - 2 = 14$. Jumlah ini kurang 1 alamat untuk gateway, sehingga `/28` tidak cukup.
2. Naik ke prefix terkecil berikutnya, yaitu `/27`: ukuran blok $2^5 = 32$ dengan 30 alamat usable (sisa 15 alamat).
3. Enam subnet sebelumnya (S1 sampai S6) menempati `10.83.0.0` hingga `10.83.3.255`. Alamat awal berikutnya adalah `10.83.4.0`, yang habis dibagi 32 sehingga valid untuk `/27`.
4. Alokasi akhirnya adalah network `10.83.4.0/27`, netmask `255.255.255.224`, gateway `10.83.4.1`, host `Garden-Staff = 10.83.4.2`, dan broadcast `10.83.4.31`.

Tabel lengkap 33 subnet dan daftar IP seluruh 25 host tersedia di [vlsm_blueprint.md](vlsm_blueprint.md) dan [vlsm_tabel_10.83.csv](vlsm_tabel_10.83.csv).

---

### Soal 2: Perakitan Topologi, IP Router, dan IP Forwarding

Seluruh 17 router, 17 switch, 25 host, dan `NAT1` dirakit sesuai [tabel_colok_kabel_gns3.md](tabel_colok_kabel_gns3.md). Setiap router menjalankan script masing-masing dari folder `scripts/routers/` untuk menyalakan `net.ipv4.ip_forward = 1`, memasang alamat IP di setiap interface, dan menyimpannya permanen ke `/etc/network/interfaces`. Hanya `Gendou` (`eth0`) yang terhubung ke `NAT1` dan menerima IP lewat DHCP (`192.168.122.x/24`).

![Topologi jaringan Operation Geofront yang sudah dirakit di GNS3](images/soal2_topologi_gns3.jpg)

Pengujian ping di seluruh 16 link router-to-router berhasil dengan 0% packet loss.

<details>
<summary>Lihat 6 tangkapan layar bukti ping 16 link antar-router</summary>

![Ping dari Gendow ke tujuh router cabang level 1 dengan 0 persen packet loss](images/soal2_ping_link_gendow.jpg)
![Ping dari Yui ke Gendow, Mari, Rei, dan Shinji dengan 0 persen packet loss](images/soal2_ping_link_yui.jpg)
![Ping dari Hikari ke Gendow dan Kaworu dengan 0 persen packet loss](images/soal2_ping_link_hikari.png)
![Ping dari Asuka ke Gendow, Kensuke, dan Ritsuko dengan 0 persen packet loss](images/soal2_ping_link_asuka.png)
![Ping dari Shigeru ke Gendow dan Makoto dengan 0 persen packet loss](images/soal2_ping_link_shigeru.png)
![Ping dari Fuyutsuki ke Gendow, Maya, dan Toji dengan 0 persen packet loss](images/soal2_ping_link_fuyutsuki.png)

</details>

---

### Soal 3: Static Routing Minimal dan CIDR Summarization

Agar tabel routing tetap ringkas, semua router selain `Gendou` cukup memakai satu `default route` mengarah ke router induknya, ditambah rute khusus untuk subnet di bawahnya (router ujung hanya butuh 1 `default route`). Pada `Gendou`, empat pasangan subnet yang berada di cabang yang sama dan bersebelahan bit-nya diringkas tepat menjadi satu CIDR:

| Cabang di Gendou | Subnet Awal | Hasil Ringkasan CIDR | Next-Hop |
| :--- | :--- | :--- | :--- |
| Shigeru (LAN Zona Sensitif) | `10.83.4.80/29` + `10.83.4.88/29` | `10.83.4.80/28` | `10.83.4.130` (`eth7`) |
| Yui (Link L2 Mari dan Rei) | `10.83.4.136/30` + `10.83.4.140/30` | `10.83.4.136/29` | `10.83.4.110` (`eth2`) |
| Asuka (Link L2 Kensuke dan Ritsuko) | `10.83.4.152/30` + `10.83.4.156/30` | `10.83.4.152/29` | `10.83.4.118` (`eth4`) |
| Fuyutsuki (Link L2 Maya dan Toji) | `10.83.4.160/30` + `10.83.4.164/30` | `10.83.4.160/29` | `10.83.4.134` (`eth8`) |

Rute link level-2 ikut didaftarkan di `Gendou` agar router di cabang bawah tetap bisa menerima balasan saat mengakses internet (misalnya ketika menjalankan `apt-get`).

![Tabel routing ip route di Gendow menampilkan default route DHCP dan empat rute ringkasan CIDR](images/soal3_ip_route_gendow.png)

Pengujian lintas cabang dari `Armisael` (`10.83.4.83`) ke `Lilith` (`10.83.4.74`), `Sachiel` (`10.83.3.130`), dan `Comm-Net` (`10.83.2.2`) seluruhnya berhasil dengan 0% packet loss.

![Ping dari Armisael ke Lilith, Sachiel, dan Comm-Net berhasil dengan 0 persen packet loss](images/soal3_ping_armisael.jpg)

---

### Soal 4: Akses Internet melalui NAT Masquerade dan DNS

Karena IP `eth0` di `Gendou` berasal dari DHCP `NAT1` dan bisa berubah sewaktu-waktu, kami memakai target `MASQUERADE` alih-alih `SNAT` statis ([scripts/soal4_nat_gendo.sh](scripts/soal4_nat_gendo.sh)):

```bash
iptables -t nat -A POSTROUTING -s 10.83.0.0/16 -o eth0 -j MASQUERADE
```

Filter `-s 10.83.0.0/16 -o eth0` memastikan hanya paket dari jaringan internal yang keluar lewat `NAT1` yang diterjemahkan alamat sumbernya. Paket antar-LAN keluar lewat `eth1` sampai `eth8`, jadi tidak terkena NAT dan alamat pengirim aslinya tetap utuh. DNS diatur ke `nameserver 8.8.8.8` di `/etc/resolv.conf`.

Pengujian dari `Armisael` dan `Lilith` ke `8.8.8.8` serta `deb.debian.org` berhasil (0% packet loss), dan counter rule `MASQUERADE` di `Gendou` tercatat naik (`8 pkts, 602 bytes`).

![Bukti ping 8.8.8.8 dan deb.debian.org dari Armisael dan Lilith beserta counter NAT Masquerade di Gendow](images/soal4_nat_ping_counter.jpg)

---

### Soal 5: Penguncian Perimeter Gendou

Seluruh konfigurasi Soal 2 sampai Soal 5 disatukan di `/root/gendo.sh` (salinan: [scripts/soal5_gendo.sh](scripts/soal5_gendo.sh)). Policy default `INPUT` dan `FORWARD` diubah menjadi `DROP`, lalu hanya lalu lintas yang dibutuhkan yang dibuka kembali:

```bash
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# INPUT: loopback, balasan koneksi, DHCP dari NAT1, dan traffic internal ke Gendou
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT
iptables -A INPUT ! -i eth0 -s 10.83.0.0/16 -j ACCEPT

# FORWARD: balasan koneksi, internal ke internet, dan antar-LAN
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD ! -i eth0 -o eth0 -s 10.83.0.0/16 -j ACCEPT
iptables -A FORWARD ! -i eth0 ! -o eth0 -s 10.83.0.0/16 -d 10.83.0.0/16 -j ACCEPT

# NAT (Soal 4)
iptables -t nat -A POSTROUTING -s 10.83.0.0/16 -o eth0 -j MASQUERADE
```

Penambahan `! -i eth0` pada rule internal mencegah paket dari sisi `NAT1` masuk meski memalsukan alamat sumber `10.83.0.0/16`. Rule UDP `sport 67 dport 68` di `eth0` menjaga pembaruan lease DHCP dari `NAT1` tetap berjalan saat policy `INPUT` bernilai `DROP`.

![Output iptables -S dan iptables -t nat -S di Gendow menunjukkan policy DROP dan seluruh rule aktif](images/soal5_iptables_gendow.png)

Script juga diawali flush (`iptables -F`, `iptables -t nat -F`) sehingga bersifat idempotent. Saat `./gendo.sh` dijalankan ulang, jumlah baris `iptables -S` tetap tepat 10 baris tanpa duplikasi, dan `Armisael` tetap bisa ping ke `8.8.8.8`, `Lilith`, dan `Gendou`.

![Uji idempotent ./gendo.sh menghasilkan tepat 10 baris pada iptables -S](images/soal5_idempotent_gendow.png)
![Ping dari Armisael ke 8.8.8.8, Lilith, dan Gendow tetap berhasil setelah firewall DROP aktif](images/soal5_ping_armisael.jpg)

---

### Soal 6: IP Statis Permanen Seluruh Host

Seluruh 25 container host dikonfigurasi dengan script masing-masing di `scripts/hosts/` yang sekaligus menulis konfigurasi statis ke `/etc/network/interfaces`. Pengujian dilakukan dengan melakukan restart (Reload) pada `Unit-01` (`10.83.4.66/29`, gateway `10.83.4.65`). Setelah boot ulang, IP langsung aktif otomatis dan ping ke gateway `Misato` berhasil 0% packet loss.

![Output ip -br a dan ping gateway 10.83.4.65 di Unit-01 setelah container di-restart](images/soal6_unit01_restart.png)

---

### Soal 7: Aktivasi Layanan MAGI

Pada `Magi-Casper`, `Magi-Balthasar`, dan `Magi-Melchior`, paket `iptables` dan `netcat-traditional` dipasang melalui `/root/<nama>.sh` (salinan: [soal7_magi-casper.sh](scripts/soal7_magi-casper.sh), [soal7_magi-balthasar.sh](scripts/soal7_magi-balthasar.sh), [soal7_magi-melchior.sh](scripts/soal7_magi-melchior.sh)). Listener dijalankan dalam loop `while true` menggunakan `nc.traditional` pada port 5000 di ketiga MAGI serta port 5001 di `Magi-Balthasar`, dengan pesan masuk dicatat ke `/tmp/nc_5000.log` dan `/tmp/nc_5001.log`.

Pengujian pengiriman pesan dari `Lilith` (`10.83.4.74`) diterima lengkap di keempat port:

![Log pesan masuk port 5000 dari Lilith di Magi-Casper](images/soal7_magi_casper.png)
![Log pesan masuk port 5000 dan 5001 dari Lilith di Magi-Balthasar](images/soal7_magi_balthasar.png)
![Log pesan masuk port 5000 dari Lilith di Magi-Melchior](images/soal7_magi_melchior.png)

---

### Soal 8: Layanan Normal Pen-Pen dan Tokyo3-Core

Responder dipasang lewat [scripts/soal8_pen-pen.sh](scripts/soal8_pen-pen.sh) dan [scripts/soal8_tokyo3-core.sh](scripts/soal8_tokyo3-core.sh) menggunakan `nc.traditional -l -p <port> -q 1` agar setiap koneksi langsung mendapat balasan lalu ditutup rapi:

- `Pen-Pen` (`10.83.3.194`) port 80 membalas `Welcome to Pen-Pen`.
- `Tokyo3-Core` (`10.83.4.106`) port 80 membalas `Welcome to Tokyo3-Core`.
- `Tokyo3-Core` (`10.83.4.106`) port 8080 membalas `syifa imutz`.

Saat diuji dari `Lilith`, ketiga port menjawab sesuai spesifikasi. Uji koneksi ke port 22 (tidak dilayani) di kedua server langsung gagal dengan pesan `Connection refused` dalam waktu `0.002s` (`exit=1`), membuktikan kernel mengirim TCP RST seketika dan tidak menggantung sampai timeout.

![Hasil pengujian nc dari Lilith ke port 80 Pen-Pen, port 80 dan 8080 Tokyo3-Core, serta penolakan cepat port 22](images/soal8_lilith_nc_test.png)

---

### Soal 9: Investigasi Sabotase Routing di Shigeru

Setelah menjalankan `break_routing.sh` di `Shigeru` tanpa membaca isinya, muncul gejala: `Lilith` (`10.83.4.74`) mengalami 100% packet loss saat ping ke `Armisael` (`10.83.4.83`), namun `Armisael` tetap bisa ping gateway-nya sendiri (`10.83.4.81`).

![Gejala Soal 9: ping dari Lilith ke Armisael mengalami 100 persen packet loss](images/soal9_gejala_lilith_gagal.png)
![Gejala Soal 9: ping dari Armisael ke gateway Shigeru 10.83.4.81 tetap berhasil](images/soal9_gejala_armisael_gw.png)

#### Temuan 4 Penyebab Sabotase di Shigeru

Audit langsung menggunakan `sysctl`, `ip rule`, dan `ip route show table all` menemukan 4 kerusakan sekaligus:

1. `net.ipv4.ip_forward = 0`. Forwarding antar-interface dimatikan, sehingga paket dari `eth0` tidak diteruskan ke `eth1` maupun sebaliknya.
2. Policy routing `90: from all iif eth1 lookup 100` dengan isi tabel `100` berupa `unreachable default`. Semua paket yang masuk dari `Switch-Monolith` (`eth1`) dicegat di prioritas `90` (sebelum tabel `main` di prioritas `32766`) dan dibuang.
3. Rute `blackhole 10.83.4.72/29` di tabel `main`. Seluruh paket balasan menuju subnet `Switch-Dogma` (`Lilith`) dibuang diam-diam.
4. Default route dibelokkan ke `Makoto` (`default via 10.83.4.170 dev eth2`), padahal seharusnya mengarah ke atas yaitu `Gendou` (`10.83.4.129 dev eth0`), sehingga memicu routing loop antara `Shigeru` dan `Makoto`.

#### Mengapa Armisael Tetap Bisa Ping Gateway?

Alamat `10.83.4.81` adalah IP lokal milik `Shigeru` sendiri. Pada Linux, `ip rule` prioritas `0: from all lookup local` selalu dievaluasi lebih dulu daripada prioritas `90` dan tabel `main`. Paket menuju alamat lokal langsung diproses di stack lokal (`INPUT` dan `OUTPUT`) tanpa melewati proses forwarding, sehingga tetap dibalas meski `ip_forward = 0` dan `table 100` aktif.

#### Perbaikan dan Verifikasi

Keempat penyebab diperbaiki lewat [scripts/soal9_fix_shigeru.sh](scripts/soal9_fix_shigeru.sh) (`/root/soal9_fix_shigeru.sh`): mengaktifkan `ip_forward=1`, menghapus `ip rule pref 90` dan membersihkan `table 100`, menghapus rute `blackhole 10.83.4.72/29`, serta mengembalikan `default via 10.83.4.129 dev eth0`. Setelah perbaikan, ping dari `Lilith` ke `Armisael` kembali reply 0% packet loss.

![Verifikasi Soal 9: ping dari Lilith ke Armisael kembali berhasil dengan 0 persen packet loss](images/soal9_pulih_lilith_armisael.png)

---

### Soal 10: Investigasi Sabotase NAT di Misato dan Gendou

Setelah menjalankan `break_nat.sh` di `Misato` dan `Gendou` tanpa membaca isinya, `Unit-01` (`10.83.4.66`, di `Switch-Cage`) tidak bisa ping `8.8.8.8` (100% packet loss), padahal ping antar-LAN ke `Lilith` normal dan `Spy` (`10.83.4.102`, di `Switch-Intel`) tetap bisa ping `8.8.8.8`.

![Gejala Soal 10: Unit-01 gagal ping 8.8.8.8 dengan 100 persen packet loss](images/soal10_gejala_unit01_gagal.png)
![Gejala Soal 10: Spy di Switch-Intel tetap berhasil ping 8.8.8.8 dengan 0 persen packet loss](images/soal10_gejala_spy_normal.png)

#### Temuan 2 Penyebab Sabotase pada Tabel NAT

Pemeriksaan `iptables -t nat -S` di kedua router menemukan dua aturan sabotase:

1. Di `Misato`:
   ```text
   -A POSTROUTING -s 10.83.4.64/29 ! -d 10.83.0.0/16 -o eth0 -j SNAT --to-source 172.31.99.1
   ```
   Setiap paket dari `Switch-Cage` (`10.83.4.64/29`) menuju tujuan di luar `10.83.0.0/16` diubah alamat sumbernya menjadi IP palsu `172.31.99.1`. Ketika paket itu tiba di `Gendou`, firewall `FORWARD` (yang hanya mengizinkan source `10.83.0.0/16`) langsung menolaknya. Ping dari `Unit-01` ke `Lilith` tetap berjalan karena tujuan `10.83.4.74` berada di dalam `10.83.0.0/16` sehingga tidak terkena aturan `! -d 10.83.0.0/16`.
2. Di `Gendou`:
   ```text
   -A POSTROUTING -s 10.83.4.64/29 -o eth0 -j RETURN
   -A POSTROUTING -s 10.83.0.0/16 -o eth0 -j MASQUERADE
   ```
   Rule `RETURN` dipasang tepat sebelum `MASQUERADE` khusus untuk `10.83.4.64/29`. Akibatnya, meski SNAT di `Misato` dihapus, paket dari `Switch-Cage` tetap melompati `MASQUERADE` dan keluar ke `NAT1` memakai IP private tanpa diterjemahkan sehingga balasan dari internet tidak pernah kembali.

#### Jawaban Analisis

- **Mengapa Cage terdampak tetapi Intel tidak:** Kedua rule sabotase hanya menyasar subnet `10.83.4.64/29` (`Switch-Cage`). `Spy` berada di subnet `10.83.4.100/30` di bawah router `Kaji` sehingga tidak melewati `Misato`, dan di `Gendou` tidak cocok dengan rule `RETURN` sehingga langsung diproses oleh `MASQUERADE`.
- **Di router mana alamat sumber diterjemahkan:** Saat sabotase berlangsung, `Misato` keliru menerjemahkan alamat sumber `Switch-Cage` menjadi `172.31.99.1`. Setelah diperbaiki, seluruh translasi alamat sumber (`MASQUERADE`) dilakukan hanya di router `Gendou` pada interface `eth0` yang terhubung ke `NAT1`.

#### Perbaikan dan Verifikasi

Aturan SNAT palsu di `Misato` dihapus lewat [scripts/soal10_fix_misato.sh](scripts/soal10_fix_misato.sh) dan aturan `RETURN` di `Gendou` dihapus lewat [scripts/soal10_fix_gendo.sh](scripts/soal10_fix_gendo.sh). Setelah kedua rule dihapus, `Unit-01` kembali bisa ping `8.8.8.8` dengan 0% packet loss.

![Verifikasi Soal 10: Unit-01 kembali berhasil ping 8.8.8.8 dengan 0 persen packet loss setelah perbaikan](images/soal10_pulih_unit01_8888.png)

---

## Bagian 2: Soal 11 sampai 20 (Muhammad Atallah Mas'udi)

> Status: Bagian ini dikerjakan oleh Muhammad Atallah Mas'udi (`5027251071`). Struktur di bawah disiapkan agar penamaan script, penjelasan, dan bukti screenshot seragam dengan Bagian 1.

### Soal 11: Casper Jadi Hantu

Pada `Magi-Casper` (`10.83.4.58`), ping masuk dibuang di chain `INPUT`. Aturan dipasang di host Casper agar berlaku juga untuk `Magi-Balthasar` yang satu switch (lalu lintas satu LAN tidak melewati router). Konfigurasi: [soal11-magi-casper-fw.sh](scripts/soal11/soal11-magi-casper-fw.sh); listener TCP 5000: [soal11-magi-casper-listener.sh](scripts/soal11/soal11-magi-casper-listener.sh) (log `/tmp/nc_5000.log`).

```bash
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
```

Hanya `echo-request` (type 8) yang dibuang, sehingga ping keluar Casper tetap menerima `echo-reply`, dan TCP 5000 tetap diizinkan.

| Penguji | Tujuan | Hasil |
| :--- | :--- | :--- |
| Balthasar | Ping Casper | Gagal, meski satu switch |
| Lilith | Ping Casper | Gagal |
| Casper | Ping Balthasar dan Lilith | Berhasil |
| Lilith | TCP 5000 Casper | Belum didokumentasikan pada gambar terpilih |

Script uji: [Casper](scripts/soal11/soal11-magi-casper-uji.sh), [Balthasar](scripts/soal11/soal11-magi-balthasar-uji.sh), [Lilith](scripts/soal11/soal11-lilith-uji.sh). Gambar `154801` memperlihatkan ping keluar Casper **0% loss**, rule `DROP icmptype 8` mengenai **6 paket**, dan TCP 5000 berstatus **LISTEN**. Panel Balthasar dan Lilith memperlihatkan ping ke Casper gagal. Listener yang aktif belum membuktikan koneksi TCP dari Lilith berhasil, sehingga pengujian tersebut masih perlu ditambahkan.

#### Dokumentasi Pengujian

![Casper dapat ping keluar, DROP mengenai 6 paket, dan TCP 5000 LISTEN; ping masuk dari Balthasar dan Lilith gagal](<images/Screenshot 2026-11-26 154801.png>)

*Gambar 11.1. Casper dapat ping keluar, DROP mengenai 6 paket, dan TCP 5000 LISTEN; ping masuk dari Balthasar dan Lilith gagal (`154801`).*

> **Bukti yang masih perlu dilengkapi:** Lilith berhasil mengakses TCP 5000 Casper, misalnya dengan `nc.traditional -nzv -w 2 10.83.4.58 5000` dan keluaran `open`/`exit=0`.

---

### Soal 12: Sabotase Hardening di Casper (`break_fw.sh`)

Script sabotase: [soal12-magi-casper-break-fw.sh](scripts/soal12/soal12-magi-casper-break-fw.sh) (di Casper: `/root/break_fw.sh`). Kondisi rusak direkam dengan [soal12-magi-casper-audit.sh](scripts/soal12/soal12-magi-casper-audit.sh) (`iptables-save` ke `/root/soal12-rusak.rules`).

| Konfigurasi sabotase | Dampak |
| :--- | :--- |
| `INPUT -p icmp -j DROP` | Semua ICMP masuk dibuang, termasuk echo-reply untuk ping Casper |
| Tanpa `ESTABLISHED,RELATED` | Balasan koneksi keluar ditolak policy INPUT DROP |
| `OUTPUT -p udp --dport 53 -j DROP` | DNS terblokir |
| INPUT DROP tanpa izin TCP 5000 | Unit-00 tidak dapat mengakses layanan |

Policy `INPUT DROP` dipertahankan. [soal12-magi-casper-hardening.sh](scripts/soal12/soal12-magi-casper-hardening.sh) mengganti seluruh tabel filter (rule DNS di OUTPUT ikut hilang):

```bash
iptables-restore <<'RULES'
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -p icmp --icmp-type echo-request -j DROP
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp --dport 5000 -m conntrack --ctstate NEW -j ACCEPT
COMMIT
RULES
```

Verifikasi menggunakan [uji Casper](scripts/soal12/soal12-magi-casper-uji.sh) dan [uji Unit-00](scripts/soal12/soal12-unit-00-uji.sh). Dokumentasi disusun secara kronologis: `160030` memperlihatkan penjelasan script sabotase dan gejala rusak; `160751` memperlihatkan timeout Unit-00 ke TCP 5000; `160945` memperlihatkan kondisi setelah pemulihan. Pada `161013`, TCP 5000 sudah **open**, sedangkan ping masuk tetap **100% loss**. Dengan demikian, pemulihan akses TCP tidak membatalkan pemblokiran ping masuk. Pemeriksaan Casper juga mencakup policy INPUT DROP, ping internet, dan `apt-get update` sesuai script pengujian.

#### Dokumentasi Pengujian

![Script break_fw.sh dan gejala kerusakan firewall Casper](<images/Screenshot 2026-11-26 160030.png>)

*Gambar 12.1. Script break_fw.sh dan gejala kerusakan firewall Casper (`160030`).*

![Unit-00 mengalami timeout saat mencoba TCP 5000 Casper sebelum pemulihan](<images/Screenshot 2026-11-26 160751.png>)

*Gambar 12.2. Unit-00 mengalami timeout saat mencoba TCP 5000 Casper sebelum pemulihan (`160751`).*

![Kondisi Casper setelah penerapan perbaikan firewall](<images/Screenshot 2026-11-26 160945.png>)

*Gambar 12.3. Kondisi Casper setelah penerapan perbaikan firewall (`160945`).*

![TCP 5000 Casper kembali open, sedangkan ping masuk tetap 100% loss](<images/Screenshot 2026-11-26 161013.png>)

*Gambar 12.4. TCP 5000 Casper kembali open, sedangkan ping masuk tetap 100% loss (`161013`).*

---

### Soal 13: Brankas Balthasar

TCP 5000 dan 5001 pada `Magi-Balthasar` (`10.83.4.59`) dibatasi lewat [soal13-magi-balthasar-fw.sh](scripts/soal13/soal13-magi-balthasar-fw.sh), dipasang di host agar `Magi-Melchior` (satu switch) juga terkena. Sumber yang diizinkan: Casper `10.83.4.58`, Unit-01 `10.83.4.66`, Unit-02 `10.83.4.67`, Unit-00 `10.83.4.68`, Sachiel `10.83.3.130`.

```bash
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -j MAGI_PORTS
iptables -A MAGI_PORTS -s 10.83.4.58 -j ACCEPT
iptables -A MAGI_PORTS -s 10.83.4.66 -j ACCEPT
iptables -A MAGI_PORTS -s 10.83.4.67 -j ACCEPT
iptables -A MAGI_PORTS -s 10.83.4.68 -j ACCEPT
iptables -A MAGI_PORTS -s 10.83.3.130 -j ACCEPT
iptables -A MAGI_PORTS -p tcp -j REJECT --reject-with tcp-reset
```

`tcp-reset` menolak seketika tanpa timeout. `-p tcp` wajib pada rule REJECT; tanpanya muncul `RULE_APPEND failed (Invalid argument)`. Lalu lintas selain kedua port tetap ACCEPT.

Listener: [soal13-magi-balthasar-listener.sh](scripts/soal13/soal13-magi-balthasar-listener.sh). Uji per port memakai `nc.traditional -nzv -w 3 10.83.4.59 "$PORT"` dari [Unit-01](scripts/soal13/soal13-unit-01-uji.sh), [Casper](scripts/soal13/soal13-magi-casper-uji.sh), [Lilith](scripts/soal13/soal13-lilith-uji.sh), dan [Melchior](scripts/soal13/soal13-magi-melchior-uji.sh).

Gambar `162708` memperlihatkan isi konfigurasi, **Unit-01 berhasil**, dan **Lilith ditolak**. Gambar `162845` memperlihatkan **8 paket ACCEPT dari Unit-01**, **4 paket REJECT**, listener aktif, dan ping internet Balthasar berhasil. Pemeriksaan akhir tersedia pada [soal13-magi-balthasar-bukti.sh](scripts/soal13/soal13-magi-balthasar-bukti.sh).

Panel Melchior pada dokumentasi masih menampilkan `nc.traditional: command not found`. Kondisi ini berarti alat penguji belum tersedia, **bukan penolakan oleh firewall**. Counter REJECT yang terlihat tidak dapat dipakai untuk menyatakan Melchior telah ditolak; netcat perlu dipasang, pengujian Melchior diulang, lalu counter diambil kembali.

#### Dokumentasi Pengujian

![Konfigurasi Balthasar, keberhasilan Unit-01, dan penolakan Lilith; panel Melchior masih perlu diuji ulang](<images/Screenshot 2026-11-26 162708.png>)

*Gambar 13.1. Konfigurasi Balthasar, keberhasilan Unit-01, dan penolakan Lilith; panel Melchior masih perlu diuji ulang (`162708`).*

![Counter Balthasar: 8 ACCEPT dan 4 REJECT, listener aktif, serta ping internet berhasil](<images/Screenshot 2026-11-26 162845.png>)

*Gambar 13.2. Counter Balthasar: 8 ACCEPT dan 4 REJECT, listener aktif, serta ping internet berhasil (`162845`).*

> **Bukti yang masih perlu dilengkapi:** Pasang `netcat-traditional` di Melchior melalui script persiapan, jalankan `soal13-magi-melchior-uji.sh`, lalu lampirkan penolakan kedua port dan gambar counter Balthasar setelah pengujian ulang.

---

### Soal 14: Jam Kunjungan Pen-Pen

Pada `Pen-Pen` (`10.83.3.194`), echo-request dan TCP 80 diarahkan ke chain `PEN_VISIT` ([soal14-pen-pen-fw.sh](scripts/soal14/soal14-pen-pen-fw.sh)). Listener HTTP membalas `Welcome to Pen-Pen` ([soal14-pen-pen-listener.sh](scripts/soal14/soal14-pen-pen-listener.sh)).

| Kategori | Anggota | WIB | UTC |
| :--- | :--- | :--- | :--- |
| Pilot | Unit-01, Unit-02, Unit-00, Sachiel | Sen–Jum 08.00–16.00 | 01.00–09.00 |
| Staf Geofront | Lilith, Adam | Setiap hari 17.00–23.00 | 10.00–16.00 |
| Dummy System | Entry-Plug, Dummy-Plug, Spy | Tidak pernah | Selalu ditolak |
| Lainnya | Node lain | Bebas | Tanpa batas |

iptables `time` memakai UTC, dan jadwal disimpan sebagai variabel (`PILOT_START`, `PILOT_STOP`, `PILOT_DAYS`, `STAF_START`, `STAF_STOP`):

```bash
iptables -A PEN_PILOT -m time --timestart "$PILOT_START" --timestop "$PILOT_STOP" \
    --weekdays "$PILOT_DAYS" -j ACCEPT
iptables -A PEN_PILOT -j REJECT
iptables -A PEN_STAF -m time --timestart "$STAF_START" --timestop "$STAF_STOP" -j ACCEPT
iptables -A PEN_STAF -j REJECT
```

Dummy System ditolak sebelum cek jadwal, Lainnya diterima. Pembatas hanya untuk echo-request dan TCP 80, jadi listener 9000 (soal 17) tidak terpengaruh.

Pengujian didokumentasikan dalam dua kelompok sesuai catatan kondisi pengujian: **jadwal cocok** (`163839`, `163846`, `163852`) dan **jadwal tidak cocok** (`163934`, `163942`, `163950`). Keterangan kondisi diberikan pada setiap gambar karena tampilan klien belum memperlihatkan mode atau variabel jadwal yang sedang aktif.

| Penguji | Jadwal cocok | Jadwal tidak cocok |
| :--- | :--- | :--- |
| Unit-01 (Pilot) | Ping/TCP diizinkan | Ping/TCP ditolak |
| Lilith (Staf) | Ping/TCP diizinkan | Ping/TCP ditolak |
| Spy (Dummy System) | Ping/TCP ditolak | Ping/TCP ditolak |
| Melchior (Lainnya) | Belum didokumentasikan | Belum didokumentasikan |

Script mendukung mode `cocok`, `tidak`, dan `asli` untuk mengubah nilai variabel tanpa mengubah jam komputer:

```bash
bash /root/soal14-pen-pen-fw.sh cocok
bash /root/soal14-pen-pen-fw.sh tidak
bash /root/soal14-pen-pen-fw.sh asli
```

Setiap perintah mode dijalankan terpisah di Pen-Pen, diikuti pengujian dari [Unit-01](scripts/soal14/soal14-unit-01-uji.sh), [Lilith](scripts/soal14/soal14-lilith-uji.sh), [Spy](scripts/soal14/soal14-spy-uji.sh), dan [Melchior](scripts/soal14/soal14-magi-melchior-uji.sh). Bukti waktu dan counter diambil melalui [soal14-pen-pen-bukti.sh](scripts/soal14/soal14-pen-pen-bukti.sh). Mode `asli` digunakan untuk mengembalikan jadwal sesudah pengujian.

#### Dokumentasi Pengujian

![Kondisi jadwal cocok — dokumentasi pengujian klien 1 dari 3](<images/Screenshot 2026-11-26 163839.png>)

*Gambar 14.1. Kondisi jadwal cocok — dokumentasi pengujian klien 1 dari 3 (`163839`).*

![Kondisi jadwal cocok — dokumentasi pengujian klien 2 dari 3](<images/Screenshot 2026-11-26 163846.png>)

*Gambar 14.2. Kondisi jadwal cocok — dokumentasi pengujian klien 2 dari 3 (`163846`).*

![Kondisi jadwal cocok — dokumentasi pengujian klien 3 dari 3](<images/Screenshot 2026-11-26 163852.png>)

*Gambar 14.3. Kondisi jadwal cocok — dokumentasi pengujian klien 3 dari 3 (`163852`).*

![Kondisi jadwal tidak cocok — dokumentasi pengujian klien 1 dari 3](<images/Screenshot 2026-11-26 163934.png>)

*Gambar 14.4. Kondisi jadwal tidak cocok — dokumentasi pengujian klien 1 dari 3 (`163934`).*

![Kondisi jadwal tidak cocok — dokumentasi pengujian klien 2 dari 3](<images/Screenshot 2026-11-26 163942.png>)

*Gambar 14.5. Kondisi jadwal tidak cocok — dokumentasi pengujian klien 2 dari 3 (`163942`).*

![Kondisi jadwal tidak cocok — dokumentasi pengujian klien 3 dari 3](<images/Screenshot 2026-11-26 163950.png>)

*Gambar 14.6. Kondisi jadwal tidak cocok — dokumentasi pengujian klien 3 dari 3 (`163950`).*

> **Bukti yang masih perlu dilengkapi:** Pengujian Melchior sebagai kategori Lainnya pada kedua mode, keluaran `date`/`date -u`, serta mode atau nilai variabel aktif di Pen-Pen. Label kondisi pada gambar mengikuti catatan pengujian; label tersebut belum menggantikan tampilan mode dan waktu dari node.

---

### Soal 15: Banjir Ping di Tokyo3-Core

Pembatasan di `Tokyo3-Core` (`10.83.4.106`) lewat [soal15-tokyo3-core-fw.sh](scripts/soal15/soal15-tokyo3-core-fw.sh); hanya echo-request masuk yang diarahkan ke `PING_NERV`:

```bash
iptables -A INPUT -p icmp --icmp-type echo-request -j PING_NERV
iptables -A PING_NERV -m limit --limit 5/second --limit-burst 1 -j ACCEPT
iptables -A PING_NERV -j DROP
```

Modul `limit` (token bucket) menerima rata-rata **5 paket/detik**; sisanya jatuh ke DROP. Ping keluar Tokyo3-Core dan echo-reply-nya tidak terkena pembatas ini.

Dari Lilith, [soal15-lilith-uji.sh](scripts/soal15/soal15-lilith-uji.sh) membandingkan `ping -i 0.1 -c 50 -W 1 10.83.4.106` (rapat) dan `ping -i 3 -c 5 -W 1 10.83.4.106` (lambat). Di Tokyo3-Core, [soal15-tokyo3-core-bukti.sh](scripts/soal15/soal15-tokyo3-core-bukti.sh) menampilkan counter dan ping keluar.

| Pengujian | Hasil terdokumentasi | Gambar |
| :--- | :--- | :--- |
| Ping rapat | **50% packet loss** | `164320` |
| Pemeriksaan counter | Counter pembuangan menunjukkan paket terkena pembatas | `164338` |
| Ping lambat | **0% packet loss** | `164346` |
| Ping keluar Tokyo3-Core | Berhasil | `164353` |

Rangkaian ini menunjukkan paket berlebih dibuang, sedangkan ping lambat dan ping yang dimulai Tokyo3-Core tetap bekerja.

Bukti ping rapat, counter, ping lambat, dan ping keluar sudah tersedia dalam empat gambar berikut.

#### Dokumentasi Pengujian

![Ping rapat dari Lilith mengalami 50% packet loss](<images/Screenshot 2026-11-26 164320.png>)

*Gambar 15.1. Ping rapat dari Lilith mengalami 50% packet loss (`164320`).*

![Counter pembatas ping Tokyo3-Core setelah pengujian ping rapat](<images/Screenshot 2026-11-26 164338.png>)

*Gambar 15.2. Counter pembatas ping Tokyo3-Core setelah pengujian ping rapat (`164338`).*

![Ping lambat dari Lilith berhasil dengan 0% packet loss](<images/Screenshot 2026-11-26 164346.png>)

*Gambar 15.3. Ping lambat dari Lilith berhasil dengan 0% packet loss (`164346`).*

![Tokyo3-Core tetap dapat melakukan ping keluar](<images/Screenshot 2026-11-26 164353.png>)

*Gambar 15.4. Tokyo3-Core tetap dapat melakukan ping keluar (`164353`).*

---

### Soal 16: Port Scan Detection dari Dummy-Plug

TCP dari `Dummy-Plug` (`10.83.4.51`) ke port **22, 23, 3306** pada Tokyo3-Core dicatat dan ditolak ([soal16-tokyo3-core-scan.sh](scripts/soal16/soal16-tokyo3-core-scan.sh)) tanpa menghapus chain soal 15.

```bash
iptables -A SCAN_NERV -j LOG --log-prefix 'SCAN-NERV:'
iptables -A SCAN_NERV -p tcp -j REJECT --reject-with tcp-reset
iptables -I INPUT 1 -s 10.83.4.51 -p tcp -m multiport --dports 22,23,3306 -j SCAN_NERV
```

LOG tidak menghentikan pemrosesan, jadi diikuti REJECT (TCP RST). Script memakai `iptables -C` agar hook tidak ganda, dan `-p tcp` pada REJECT diperlukan (seperti soal 13). Port 80 (`Welcome to Tokyo3-Core`) dan 8080 (`syifa imutz`) dinyalakan lewat [soal16-tokyo3-core-listener.sh](scripts/soal16/soal16-tokyo3-core-listener.sh).

Hasil [soal16-dummy-plug-uji.sh](scripts/soal16/soal16-dummy-plug-uji.sh): port 22, 23, 3306 → `Connection refused` dalam 0,002–0,003 detik (`exit=1`); port 80 dan 8080 menjawab normal. [soal16-tokyo3-core-bukti.sh](scripts/soal16/soal16-tokyo3-core-bukti.sh) menunjukkan **LOG 3 paket/180 byte** (prefix `SCAN-NERV:`) dan **REJECT 3 paket/180 byte**; counter dipakai karena log kernel bisa tidak terlihat dari container. Dokumentasi `165118` digunakan untuk pengujian Dummy-Plug, sedangkan `165136` menunjukkan counter LOG/REJECT. Akses dari klien lain belum ditunjukkan oleh dua gambar tersebut; [soal16-lilith-uji.sh](scripts/soal16/soal16-lilith-uji.sh) masih perlu didokumentasikan.

#### Dokumentasi Pengujian

![Pengujian Dummy-Plug: tiga port sensitif ditolak cepat dan layanan yang diperbolehkan diuji](<images/Screenshot 2026-11-26 165118.png>)

*Gambar 16.1. Pengujian Dummy-Plug: tiga port sensitif ditolak cepat dan layanan yang diperbolehkan diuji (`165118`).*

![Counter LOG dan REJECT masing-masing 3 paket/180 byte dengan prefix SCAN-NERV:](<images/Screenshot 2026-11-26 165136.png>)

*Gambar 16.2. Counter LOG dan REJECT masing-masing 3 paket/180 byte dengan prefix SCAN-NERV: (`165136`).*

> **Bukti yang masih perlu dilengkapi:** Lilith berhasil menerima respons TCP 80 dan 8080 Tokyo3-Core melalui `soal16-lilith-uji.sh`.

---

### Soal 17: Pengalihan Paket TCP di Fuyutsuki

Fuyutsuki (gateway Switch-Terminal; `eth1` `10.83.4.57/29` ke Terminal, `eth2` `10.83.4.161/30` ke Pen-Pen) mengalihkan TCP dari `Magi-Casper` (`10.83.4.58`) ke `Zeruel` (`10.83.4.82`) menuju `Pen-Pen` (`10.83.3.194`). Konfigurasi: [soal17-fuyutsuki-nat.sh](scripts/soal17/soal17-fuyutsuki-nat.sh).

```bash
iptables -t nat -A NERV17_PRE -i eth1 -s 10.83.4.58 -d 10.83.4.82 -p tcp \
    -j DNAT --to-destination 10.83.3.194
iptables -t nat -A NERV17_POST -o eth2 -s 10.83.4.58 -d 10.83.3.194 -p tcp \
    -m conntrack --ctorigdst 10.83.4.82 -j SNAT --to-source 10.83.4.161
```

DNAT mengubah tujuan ke Pen-Pen (port tetap). SNAT dibatasi pada koneksi yang tujuan aslinya Zeruel agar balasan kembali lewat Fuyutsuki; Casper melihat balasan berasal dari Zeruel. Koneksi langsung Casper ke Pen-Pen dan ping tidak terkena rule ini.

Listener 9000: [Pen-Pen](scripts/soal17/soal17-pen-pen-listener.sh), [Zeruel](scripts/soal17/soal17-zeruel-listener.sh); log dikosongkan dengan argumen `reset` ([log Pen-Pen](scripts/soal17/soal17-pen-pen-log.sh), [log Zeruel](scripts/soal17/soal17-zeruel-log.sh)). Dari Casper ([soal17-magi-casper-uji.sh](scripts/soal17/soal17-magi-casper-uji.sh)):

```bash
printf 'BUKTI-SOAL17-DARI-CASPER\n' | nc.traditional -n -w 3 -q 1 10.83.4.82 9000
ping -c 3 -W 1 10.83.4.82
```

Di Fuyutsuki ([soal17-fuyutsuki-bukti.sh](scripts/soal17/soal17-fuyutsuki-bukti.sh)): `conntrack -L -p tcp -s 10.83.4.58 -d 10.83.4.82` serta `iptables -t nat -vnL NERV17_PRE` / `NERV17_POST`. Dokumentasi `165907` memperlihatkan **conntrack dan counter NAT**. Pesan pengujian tampak pada log Pen-Pen (`165956`), sedangkan log Zeruel kosong (`165959`). Ketiga gambar mendokumentasikan sisi router dan penerima dari pengalihan koneksi.

Bukti dari sisi Casper masih perlu ditambahkan: perintah mengirim ke IP Zeruel, ping yang tetap berhasil, dan alamat sumber balasan yang tetap terlihat sebagai Zeruel. [Capture Casper](scripts/soal17/soal17-magi-casper-capture.sh) dapat menunjukkan paket balasan dari `10.83.4.82:9000`; keberadaan gambar conntrack tidak menggantikan bukti tampilan balasan pada pengirim.

#### Dokumentasi Pengujian

![Tabel conntrack dan counter NAT pada Fuyutsuki](<images/Screenshot 2026-11-26 165907.png>)

*Gambar 17.1. Tabel conntrack dan counter NAT pada Fuyutsuki (`165907`).*

![Pesan pengujian diterima pada log Pen-Pen](<images/Screenshot 2026-11-26 165956.png>)

*Gambar 17.2. Pesan pengujian diterima pada log Pen-Pen (`165956`).*

![Log Zeruel kosong untuk pesan yang dialihkan](<images/Screenshot 2026-11-26 165959.png>)

*Gambar 17.3. Log Zeruel kosong untuk pesan yang dialihkan (`165959`).*

> **Bukti yang masih perlu dilengkapi:** Casper mengirim ke `10.83.4.82:9000`, ping Casper ke Zeruel berhasil, dan capture balasan yang terlihat bersumber dari IP Zeruel.

---

### Soal 18: Gerbang Monolith dan Radar di Shigeru

Zona sensitif: `Switch-Monolith` (`10.83.4.80/29`) dan `Switch-Radar` (`10.83.4.88/29`). Di Shigeru ([soal18-shigeru-fw.sh](scripts/soal18/soal18-shigeru-fw.sh)), semua FORWARD dari sisi Gendou (`eth0`) diarahkan ke `ZONA_NERV`:

```bash
iptables -A ZONA_NERV -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A ZONA_NERV -s 10.83.4.56/29 -p icmp --icmp-type echo-request -j ACCEPT
iptables -A ZONA_NERV -j DROP
iptables -I FORWARD 1 -i eth0 -j ZONA_NERV
```

Rule pertama mengizinkan balasan koneksi dari dalam zona, kedua memberi pengecualian ping bagi subnet Terminal, sisanya dibuang. Pencocokan arah `eth0` membuat subnet luar baru otomatis terkena pembatasan. Policy FORWARD ACCEPT tetap dapat digunakan karena paket yang masuk dari `eth0` selalu diputuskan di chain khusus, sedangkan paket yang dimulai dari Monolith/Radar tidak masuk melalui `eth0`. Script memakai `iptables -C` agar hook tidak duplikat.

Target uji: Casper (Terminal) berhasil ping Zeruel dan Radar-Array; Lilith (luar zona) gagal; Zeruel dan Radar-Array tetap bisa ping Lilith dan internet beserta balasannya. Script: [Casper](scripts/soal18/soal18-magi-casper-uji.sh), [Lilith](scripts/soal18/soal18-lilith-uji.sh), [Zeruel](scripts/soal18/soal18-zeruel-uji.sh), [Radar-Array](scripts/soal18/soal18-radar-array-uji.sh). Terminal diuji dengan ping karena TCP Casper ke Zeruel masih dipengaruhi soal 17.

Dokumentasi `171146` memperlihatkan **Casper berhasil** mengakses zona dengan ping; `171200` memperlihatkan **Lilith gagal**; dan `171224` memperlihatkan **Zeruel berhasil memulai koneksi keluar**. Ketiganya sesuai dengan pengecualian Terminal, pemblokiran koneksi baru dari luar, dan izin koneksi yang dimulai dari zona.

Pengujian Radar-Array dan gambar counter Shigeru belum termasuk dalam rangkaian ini. Counter dapat diambil menggunakan [soal18-shigeru-bukti.sh](scripts/soal18/soal18-shigeru-bukti.sh), setelah seluruh penguji selesai dijalankan.

#### Dokumentasi Pengujian

![Casper dari subnet Terminal berhasil melakukan pengujian ping ke zona sensitif](<images/Screenshot 2026-11-26 171146.png>)

*Gambar 18.1. Casper dari subnet Terminal berhasil melakukan pengujian ping ke zona sensitif (`171146`).*

![Lilith dari luar zona ditolak saat melakukan pengujian ping](<images/Screenshot 2026-11-26 171200.png>)

*Gambar 18.2. Lilith dari luar zona ditolak saat melakukan pengujian ping (`171200`).*

![Zeruel tetap berhasil memulai koneksi ke luar zona dan menerima balasannya](<images/Screenshot 2026-11-26 171224.png>)

*Gambar 18.3. Zeruel tetap berhasil memulai koneksi ke luar zona dan menerima balasannya (`171224`).*

> **Bukti yang masih perlu dilengkapi:** Pengujian Radar-Array serta counter FORWARD dan ZONA_NERV di Shigeru setelah pengujian.

---

### Soal 19: Isolasi Armisael Tanpa Menyentuh Armisael

Armisael (`10.83.4.83`) dan Zeruel (`10.83.4.82`) satu Switch-Monolith, sehingga blokir di Shigeru tidak memutus jalur langsung. Metode: **Suspend GNS3** pada kabel **Armisael ↔ Switch-Monolith**: di luar Armisael, berlaku dua arah, dan node tetap menyala untuk diperiksa lewat console. Ini isolasi link GNS3, bukan rule iptables di Armisael.

Listener TCP 9000: [Armisael](scripts/soal19/soal19-armisael-listener.sh), [Zeruel](scripts/soal19/soal19-zeruel-listener.sh), [Lilith](scripts/soal19/soal19-lilith-listener.sh). Baseline menggunakan [script Armisael](scripts/soal19/soal19-armisael-baseline.sh) dan [script Zeruel](scripts/soal19/soal19-zeruel-uji.sh) dengan argumen `sebelum`. Listener aktif dan baseline sebelum isolasi masih perlu dilampirkan dalam dokumentasi gambar agar kondisi awal dapat dibandingkan dengan kondisi setelah isolasi.

Setelah klik kanan kabel → **Suspend**, jalankan [soal19-armisael-uji.sh](scripts/soal19/soal19-armisael-uji.sh) dan ulangi uji Zeruel dengan `sesudah`:

| Sumber | Tujuan | Status bukti |
| :--- | :--- | :--- |
| Armisael | Ping dan TCP ke internet, Zeruel, serta Lilith | Gagal; terdokumentasi pada `172505` |
| Armisael | Ping gateway `10.83.4.81` | Gagal; bagian dari pengujian Armisael |
| Zeruel | Ping dan TCP ke internet serta Lilith setelah isolasi | Belum dilampirkan; seharusnya tetap berhasil |
| Zeruel | Ping dan TCP ke Armisael setelah isolasi | Belum dilampirkan; seharusnya gagal |

Gambar `172454` mendokumentasikan metode Suspend link pada topologi; `172505` mendokumentasikan kegagalan seluruh pengujian Armisael. Kedua gambar belum membuktikan bahwa Zeruel tetap normal dan arah masuk Armisael juga terblokir. Listener Armisael seharusnya tetap LISTEN saat link disuspensi.

#### Dokumentasi Pengujian

![Metode isolasi dari luar Armisael menggunakan Suspend pada link GNS3](<images/Screenshot 2026-11-26 172454.png>)

*Gambar 19.1. Metode isolasi dari luar Armisael menggunakan Suspend pada link GNS3 (`172454`).*

![Armisael gagal mengakses tujuan pengujian setelah link diisolasi](<images/Screenshot 2026-11-26 172505.png>)

*Gambar 19.2. Armisael gagal mengakses tujuan pengujian setelah link diisolasi (`172505`).*

> **Bukti yang masih perlu dilengkapi:** Listener TCP 9000 dan baseline sebelum isolasi; Zeruel tetap dapat mengakses internet/Lilith setelah isolasi; serta Zeruel gagal ping/TCP ke Armisael.

---

### Soal 20: Uji Kebakaran Geofront (Pemulihan Idempotent)

Node yang dipilih: **Fuyutsuki** (router), **Magi-Casper**, dan **Tokyo3-Core**. Firewall/NAT dan rute manual dipulihkan tanpa menghapus alamat interface maupun connected route.

| Node | Script rute | Script pemasangan | Nama runtime |
| :--- | :--- | :--- | :--- |
| Fuyutsuki | [rute](scripts/soal20/soal20-fuyutsuki-rute.sh) | [siapkan](scripts/soal20/soal20-fuyutsuki-siapkan.sh) | `/root/fuyutsuki.sh` |
| Magi-Casper | [rute](scripts/soal20/soal20-magi-casper-rute.sh) | [siapkan](scripts/soal20/soal20-magi-casper-siapkan.sh) | `/root/magi-casper.sh` |
| Tokyo3-Core | [rute](scripts/soal20/soal20-tokyo3-core-rute.sh) | [siapkan](scripts/soal20/soal20-tokyo3-core-siapkan.sh) | `/root/tokyo3-core.sh` |

Script `siapkan` menyimpan salinan lama sebelum memasang nama runtime. Rute memakai `ip route replace` agar eksekusi berulang tidak menduplikasi (contoh Fuyutsuki):

```bash
ip route replace default via 10.83.4.133 dev eth0
ip route replace 10.83.3.192/27 via 10.83.4.162 dev eth2
ip route replace 10.83.4.72/29 via 10.83.4.166 dev eth3
```

[soal20-uji-pemulihan.sh](scripts/soal20/soal20-uji-pemulihan.sh) dijalankan di tiap node (`bash /root/soal20-uji-pemulihan.sh fuyutsuki|magi-casper|tokyo3-core`, setelah `siapkan`) dengan urutan:

1. Simpan rule (`iptables-save` ke `/root/<nama>.rules`) beserta keluaran awal filter, NAT, dan rute.
2. Bersihkan rule dan user-defined chain pada tabel `raw`, `mangle`, `nat`, `filter`, dan `security` yang tersedia (policy sementara ACCEPT).
3. Hapus default route (di Fuyutsuki juga `10.83.3.192/27` dan `10.83.4.72/29`); connected route dipertahankan.
4. Pulihkan dengan `iptables-restore` (tanpa `--noflush`) lalu `/root/<nama>.sh`.
5. Simpan hasil putaran 1, ulangi untuk putaran 2, lalu bandingkan dengan kondisi awal dan antarputaran.

File hasil berakhiran `.before.*`, `.r1.*`, `.r2.*`; arsip sesi di `/root/soal20-<nama>-<waktu>-<pid>/`. Perbandingan dibungkus pada skrip bukti ([Fuyutsuki](scripts/soal20/soal20-fuyutsuki-bukti.sh), [Casper](scripts/soal20/soal20-magi-casper-bukti.sh), [Tokyo3-Core](scripts/soal20/soal20-tokyo3-core-bukti.sh)), contoh Casper:

```bash
wc -l /root/magi-casper.r1.filter /root/magi-casper.r2.filter
diff -u /root/magi-casper.r1.filter /root/magi-casper.r2.filter
diff -u /root/magi-casper.r1.routes /root/magi-casper.r2.routes
```

Jumlah baris putaran 1 dan 2 harus sama pada node yang sama dan `diff` harus kosong. `LULUS STRUKTUR` hanya membandingkan struktur, sehingga dilanjutkan uji fungsi:

| Node | Uji fungsi |
| :--- | :--- |
| Fuyutsuki | TCP Casper → Zeruel:9000 tetap diterima Pen-Pen; conntrack dan counter NAT terlihat |
| Magi-Casper | Ping internet dan `apt-get update` berhasil; TCP 5000 dari Unit-00 berhasil; ping masuk ditolak |
| Tokyo3-Core | Pembatas ping soal 15 bekerja; scan soal 16 ditolak dan dicatat; layanan 80/8080 menjawab |

Dokumentasi `173118`, `173126`, dan `173132` memperlihatkan dua putaran pemulihan pada tiga node pilihan dengan **jumlah baris yang identik antara putaran pertama dan kedua**. Dokumentasi `173234` menunjukkan fungsi pengalihan NAT Fuyutsuki tetap berjalan sesudah pemulihan.

| Aspek verifikasi | Status dokumentasi |
| :--- | :--- |
| Dua putaran pada Fuyutsuki, Casper, dan Tokyo3-Core | Terdokumentasi pada tiga gambar pemulihan |
| Jumlah baris putaran pertama dan kedua | Identik pada dokumentasi yang dipilih |
| Fungsi NAT Fuyutsuki setelah pemulihan | Terdokumentasi pada `173234` |
| Perbandingan isi menggunakan `diff` | Keluaran/perintah pemeriksaan perlu dilampirkan |
| Fungsi Casper setelah pemulihan | Perlu dilampirkan |
| Fungsi Tokyo3-Core setelah pemulihan | Perlu dilampirkan |

Kesamaan jumlah baris belum cukup untuk membuktikan isi rule dan rute sama. Tampilkan perintah `diff` dan hasil tanpa perbedaan untuk filter, NAT, serta rute; lalu ulangi uji fungsi Casper dan Tokyo3-Core sebelum menyatakan seluruh verifikasi pemulihan lengkap.

#### Dokumentasi Pengujian

![Dokumentasi pemulihan dua putaran pada node pilihan — gambar 1 dari 3](<images/Screenshot 2026-11-26 173118.png>)

*Gambar 20.1. Dokumentasi pemulihan dua putaran pada node pilihan — gambar 1 dari 3 (`173118`).*

![Dokumentasi pemulihan dua putaran pada node pilihan — gambar 2 dari 3](<images/Screenshot 2026-11-26 173126.png>)

*Gambar 20.2. Dokumentasi pemulihan dua putaran pada node pilihan — gambar 2 dari 3 (`173126`).*

![Dokumentasi pemulihan dua putaran pada node pilihan — gambar 3 dari 3](<images/Screenshot 2026-11-26 173132.png>)

*Gambar 20.3. Dokumentasi pemulihan dua putaran pada node pilihan — gambar 3 dari 3 (`173132`).*

![Fungsi pengalihan NAT Fuyutsuki tetap berjalan setelah pemulihan](<images/Screenshot 2026-11-26 173234.png>)

*Gambar 20.4. Fungsi pengalihan NAT Fuyutsuki tetap berjalan setelah pemulihan (`173234`).*

> **Bukti yang masih perlu dilengkapi:** Perintah dan hasil `diff` filter/NAT/rute; uji Casper berupa ping internet, apt update, TCP 5000, dan penolakan ping masuk; uji Tokyo3-Core berupa pembatas ping, penolakan/pencatatan scan, serta layanan 80/8080.

