# Laporan Resmi Praktikum Modul 5: Operation Geofront (Kelompok K-39)

| Nama | NRP | Pembagian Tugas |
| :--- | :--- | :--- |
| Asfia Fahmisan | 5027251043 | Soal 1 sampai 10 (Babak 1 dan Sabotase Routing/NAT) |
| Muhammad Atallah Mas'udi | 5027251071 | Soal 11 sampai 20 (Hardening MAGI, Zona Sensitif, dan Uji Pemulihan) |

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
- Status: Belum dikerjakan.
- Ringkasan target: Blokir semua ping masuk ke `Magi-Casper` (`10.83.4.58`), izinkan `Magi-Casper` ping keluar, dan pastikan TCP 5000 tetap hidup.

### Soal 12: Sabotase Hardening di Casper (`break_fw.sh`)
- Status: Belum dikerjakan.
- Ringkasan target: Jalankan `break_fw.sh` tanpa membaca isinya, perbaiki akses `apt-get update` dan TCP 5000 dari `Unit-00` dengan tetap mempertahankan policy `INPUT DROP` dan blokir ping masuk.

### Soal 13: Brankas Balthasar
- Status: Belum dikerjakan.
- Ringkasan target: Hanya `Magi-Casper` dan kelompok Pilot yang boleh mengakses TCP 5000 dan 5001 di `Magi-Balthasar`; node lain langsung ditolak (`REJECT`) seketika.

### Soal 14: Jam Kunjungan Pen-Pen
- Status: Belum dikerjakan.
- Ringkasan target: Aturan berbasis waktu UTC (`-m time`) pada ping dan TCP 80 `Pen-Pen` sesuai tabel jadwal Pilot, Staf Geofront, Terduga Dummy System, dan Lainnya, dengan variabel `PILOT_START`, `PILOT_STOP`, `PILOT_DAYS`, `STAF_START`, dan `STAF_STOP`.

### Soal 15: Banjir Ping di Tokyo3-Core
- Status: Belum dikerjakan.
- Ringkasan target: Rate limit ICMP echo-request masuk ke `Tokyo3-Core` maksimal 5 ping per detik dan drop kelebihannya tanpa mengganggu ping normal maupun ping keluar dari `Tokyo3-Core`.

### Soal 16: Port Scan Detection dari Dummy-Plug
- Status: Belum dikerjakan.
- Ringkasan target: Catat (`LOG` prefix `SCAN-NERV:`) lalu tolak seketika (`REJECT`) koneksi TCP dari `Dummy-Plug` ke port 22, 23, dan 3306 di `Tokyo3-Core`, sementara port 80 dan 8080 tetap dapat diakses.

### Soal 17: Pengalihan Paket TCP di Fuyutsuki
- Status: Belum dikerjakan.
- Ringkasan target: Alihkan koneksi TCP dari `Magi-Casper` ke `Zeruel` agar sampai di `Pen-Pen` secara transparan (DNAT + SNAT di `Fuyutsuki`, ping tidak dialihkan), lalu tunjukkan tabel `conntrack`.

### Soal 18: Gerbang Monolith dan Radar di Shigeru
- Status: Belum dikerjakan.
- Ringkasan target: Firewall stateful berbasis arah interface masuk (`eth0`) di `Shigeru` untuk melindungi `Switch-Monolith` dan `Switch-Radar`, dengan pengecualian ping dari subnet `Switch-Terminal`.

### Soal 19: Isolasi Armisael Tanpa Menyentuh Armisael
- Status: Belum dikerjakan.
- Ringkasan target: Blokir seluruh lalu lintas masuk dan keluar `Armisael` (termasuk ke gateway dan `Zeruel` satu switch) tanpa mengonfigurasi dari dalam `Armisael`, sementara `Zeruel` tetap normal.

### Soal 20: Uji Kebakaran Geofront (Pemulihan Idempotent)
- Status: Belum dikerjakan.
- Ringkasan target: Uji `iptables-save`, flush iptables + hapus rute, lalu `iptables-restore` dan jalankan `/root/<nama>.sh` dua kali berturut-turut pada 3 node (minimal 1 router) dengan hasil jumlah baris `iptables -S` dan `iptables -t nat -S` identik.
