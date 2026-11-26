# Blueprint Fase 1 — VLSM, Peta IP Host, & Konvensi Kabel GNS3 (Modul 5)

- **Prefix Kelompok:** `10.83.0.0/16` (terpakai `10.83.0.0` s.d. `10.83.4.171`, muat di `10.83.0.0/21`)
- **Image Docker:** `ardhptr21/debinet:latest` (seragam untuk 17 router + 25 host)
- **Aturan Tie-Break VLSM:** Prefix terbesar dulu → **LAN dulu daripada Link** → **urutan Tabel Host**
- **Konvensi Link `/30`:** Router induk (lebih dekat ke `Gendou`) = IP usable pertama (`.1`), router anak = IP usable kedua (`.2`).

## 1. Tabel VLSM Lengkap (17 LAN + 16 Link = 33 Subnet)

> Tanda **`★`** menandai **5 subnet pada jalur Dummy-Plug → Armisael** (dilingkari di `tree_vlsm_10.83.png`).

| No | Kode | Segmen / Link | Router / Ujung | Cabang | Network | Prefix | Netmask | Gateway / IP1 | Broadcast | Usable | Terpakai | Sisa |
|---:|:---:|:---|:---|:---|:---|:---:|:---|:---|:---|---:|---:|---:|
| 1 | S1 | **Switch-Quarters** | Rei | Yui | `10.83.0.0` | `/23` | `255.255.254.0` | `10.83.0.1` | `10.83.1.255` | 510 | 501 | 9 |
| 2 | S2 | **Switch-Comm** | Hikari | Hikari | `10.83.2.0` | `/24` | `255.255.255.0` | `10.83.2.1` | `10.83.2.255` | 254 | 201 | 53 |
| 3 | S3 | **Switch-Hangar** | Yui | Yui | `10.83.3.0` | `/25` | `255.255.255.128` | `10.83.3.1` | `10.83.3.127` | 126 | 101 | 25 |
| 4 | S4 | **Switch-Bunker** | Kensuke | Asuka | `10.83.3.128` | `/26` | `255.255.255.192` | `10.83.3.129` | `10.83.3.191` | 62 | 56 | 6 |
| 5 | S5 | **Switch-Medic** | Maya | Fuyutsuki | `10.83.3.192` | `/27` | `255.255.255.224` | `10.83.3.193` | `10.83.3.223` | 30 | 27 | 3 |
| 6 | S6 | **Switch-Relay** | Kaworu | Hikari | `10.83.3.224` | `/27` | `255.255.255.224` | `10.83.3.225` | `10.83.3.255` | 30 | 26 | 4 |
| 7 | S7 | **Switch-Garden** | Shinji | Yui | `10.83.4.0` | `/27` | `255.255.255.224` | `10.83.4.1` | `10.83.4.31` | 30 | 15 | 15 |
| 8 | S8 | **Switch-Dock** | Mari | Yui | `10.83.4.32` | `/28` | `255.255.255.240` | `10.83.4.33` | `10.83.4.47` | 14 | 13 | 1 |
| 9 | S9 | **Switch-Lab** ★ | Ritsuko | Asuka | `10.83.4.48` | `/29` | `255.255.255.248` | `10.83.4.49` | `10.83.4.55` | 6 | 6 | 0 |
| 10 | S10 | **Switch-Terminal** | Fuyutsuki | Fuyutsuki | `10.83.4.56` | `/29` | `255.255.255.248` | `10.83.4.57` | `10.83.4.63` | 6 | 4 | 2 |
| 11 | S11 | **Switch-Cage** | Misato | Misato | `10.83.4.64` | `/29` | `255.255.255.248` | `10.83.4.65` | `10.83.4.71` | 6 | 4 | 2 |
| 12 | S12 | **Switch-Dogma** | Toji | Fuyutsuki | `10.83.4.72` | `/29` | `255.255.255.248` | `10.83.4.73` | `10.83.4.79` | 6 | 3 | 3 |
| 13 | S13 | **Switch-Monolith** ★ | Shigeru | Shigeru | `10.83.4.80` | `/29` | `255.255.255.248` | `10.83.4.81` | `10.83.4.87` | 6 | 3 | 3 |
| 14 | S14 | **Switch-Radar** | Makoto | Shigeru | `10.83.4.88` | `/29` | `255.255.255.248` | `10.83.4.89` | `10.83.4.95` | 6 | 5 | 1 |
| 15 | S15 | **Switch-Archive** | Asuka | Asuka | `10.83.4.96` | `/30` | `255.255.255.252` | `10.83.4.97` | `10.83.4.99` | 2 | 2 | 0 |
| 16 | S16 | **Switch-Intel** | Kaji | Kaji | `10.83.4.100` | `/30` | `255.255.255.252` | `10.83.4.101` | `10.83.4.103` | 2 | 2 | 0 |
| 17 | S17 | **Switch-Cmd** | Gendou | Gendou | `10.83.4.104` | `/30` | `255.255.255.252` | `10.83.4.105` | `10.83.4.107` | 2 | 2 | 0 |
| 18 | L1 | **Link Gendou-Yui** | Gendou - Yui | Yui | `10.83.4.108` | `/30` | `255.255.255.252` | `10.83.4.109` | `10.83.4.111` | 2 | 2 | 0 |
| 19 | L2 | **Link Gendou-Hikari** | Gendou - Hikari | Hikari | `10.83.4.112` | `/30` | `255.255.255.252` | `10.83.4.113` | `10.83.4.115` | 2 | 2 | 0 |
| 20 | L3 | **Link Gendou-Asuka** ★ | Gendou - Asuka | Asuka | `10.83.4.116` | `/30` | `255.255.255.252` | `10.83.4.117` | `10.83.4.119` | 2 | 2 | 0 |
| 21 | L4 | **Link Gendou-Kaji** | Gendou - Kaji | Kaji | `10.83.4.120` | `/30` | `255.255.255.252` | `10.83.4.121` | `10.83.4.123` | 2 | 2 | 0 |
| 22 | L5 | **Link Gendou-Misato** | Gendou - Misato | Misato | `10.83.4.124` | `/30` | `255.255.255.252` | `10.83.4.125` | `10.83.4.127` | 2 | 2 | 0 |
| 23 | L6 | **Link Gendou-Shigeru** ★ | Gendou - Shigeru | Shigeru | `10.83.4.128` | `/30` | `255.255.255.252` | `10.83.4.129` | `10.83.4.131` | 2 | 2 | 0 |
| 24 | L7 | **Link Gendou-Fuyutsuki** | Gendou - Fuyutsuki | Fuyutsuki | `10.83.4.132` | `/30` | `255.255.255.252` | `10.83.4.133` | `10.83.4.135` | 2 | 2 | 0 |
| 25 | L8 | **Link Yui-Mari** | Yui - Mari | Yui | `10.83.4.136` | `/30` | `255.255.255.252` | `10.83.4.137` | `10.83.4.139` | 2 | 2 | 0 |
| 26 | L9 | **Link Yui-Rei** | Yui - Rei | Yui | `10.83.4.140` | `/30` | `255.255.255.252` | `10.83.4.141` | `10.83.4.143` | 2 | 2 | 0 |
| 27 | L10 | **Link Yui-Shinji** | Yui - Shinji | Yui | `10.83.4.144` | `/30` | `255.255.255.252` | `10.83.4.145` | `10.83.4.147` | 2 | 2 | 0 |
| 28 | L11 | **Link Hikari-Kaworu** | Hikari - Kaworu | Hikari | `10.83.4.148` | `/30` | `255.255.255.252` | `10.83.4.149` | `10.83.4.151` | 2 | 2 | 0 |
| 29 | L12 | **Link Asuka-Kensuke** | Asuka - Kensuke | Asuka | `10.83.4.152` | `/30` | `255.255.255.252` | `10.83.4.153` | `10.83.4.155` | 2 | 2 | 0 |
| 30 | L13 | **Link Asuka-Ritsuko** ★ | Asuka - Ritsuko | Asuka | `10.83.4.156` | `/30` | `255.255.255.252` | `10.83.4.157` | `10.83.4.159` | 2 | 2 | 0 |
| 31 | L14 | **Link Fuyutsuki-Maya** | Fuyutsuki - Maya | Fuyutsuki | `10.83.4.160` | `/30` | `255.255.255.252` | `10.83.4.161` | `10.83.4.163` | 2 | 2 | 0 |
| 32 | L15 | **Link Fuyutsuki-Toji** | Fuyutsuki - Toji | Fuyutsuki | `10.83.4.164` | `/30` | `255.255.255.252` | `10.83.4.165` | `10.83.4.167` | 2 | 2 | 0 |
| 33 | L16 | **Link Shigeru-Makoto** | Shigeru - Makoto | Shigeru | `10.83.4.168` | `/30` | `255.255.255.252` | `10.83.4.169` | `10.83.4.171` | 2 | 2 | 0 |

## 2. Daftar Alamat IP Permanen 25 Container Host (Persiapan Soal 3 & Soal 6)

> Gateway = IP usable pertama subnet; host = IP usable berikutnya sesuai urutan penulisan pada tabel & gambar (kiri ke kanan).
> *Catatan kecil:* Pada `Switch-Medic`, tabel host menomori `1. Pen-Pen = 1, 2. Medic-Bay = 25`, sehingga `Pen-Pen = .194` dan `Medic-Bay = .195`.

| No | Container Host | Switch | Router Gateway | IP Address | Netmask | Gateway | Kategori |
|---:|:---|:---|:---|:---|:---|:---|:---|
| 1 | **Quarters** | Switch-Quarters | Rei | `10.83.0.2/23` | `255.255.254.0` | `10.83.0.1` | Lainnya |
| 2 | **Comm-Net** | Switch-Comm | Hikari | `10.83.2.2/24` | `255.255.255.0` | `10.83.2.1` | Lainnya |
| 3 | **Hangar-Crew** | Switch-Hangar | Yui | `10.83.3.2/25` | `255.255.255.128` | `10.83.3.1` | Lainnya |
| 4 | **Sachiel** | Switch-Bunker | Kensuke | `10.83.3.130/26` | `255.255.255.192` | `10.83.3.129` | Pilot |
| 5 | **Pen-Pen** | Switch-Medic | Maya | `10.83.3.194/27` | `255.255.255.224` | `10.83.3.193` | Lainnya |
| 6 | **Medic-Bay** | Switch-Medic | Maya | `10.83.3.195/27` | `255.255.255.224` | `10.83.3.193` | Lainnya |
| 7 | **Relay-Node** | Switch-Relay | Kaworu | `10.83.3.226/27` | `255.255.255.224` | `10.83.3.225` | Lainnya |
| 8 | **Garden-Staff** | Switch-Garden | Shinji | `10.83.4.2/27` | `255.255.255.224` | `10.83.4.1` | Lainnya |
| 9 | **Dock-Crew** | Switch-Dock | Mari | `10.83.4.34/28` | `255.255.255.240` | `10.83.4.33` | Lainnya |
| 10 | **Entry-Plug** | Switch-Lab | Ritsuko | `10.83.4.50/29` | `255.255.255.248` | `10.83.4.49` | Terduga Dummy System |
| 11 | **Dummy-Plug** | Switch-Lab | Ritsuko | `10.83.4.51/29` | `255.255.255.248` | `10.83.4.49` | Terduga Dummy System |
| 12 | **Magi-Casper** | Switch-Terminal | Fuyutsuki | `10.83.4.58/29` | `255.255.255.248` | `10.83.4.57` | Perangkat MAGI |
| 13 | **Magi-Balthasar** | Switch-Terminal | Fuyutsuki | `10.83.4.59/29` | `255.255.255.248` | `10.83.4.57` | Perangkat MAGI |
| 14 | **Magi-Melchior** | Switch-Terminal | Fuyutsuki | `10.83.4.60/29` | `255.255.255.248` | `10.83.4.57` | Perangkat MAGI |
| 15 | **Unit-01** | Switch-Cage | Misato | `10.83.4.66/29` | `255.255.255.248` | `10.83.4.65` | Pilot |
| 16 | **Unit-02** | Switch-Cage | Misato | `10.83.4.67/29` | `255.255.255.248` | `10.83.4.65` | Pilot |
| 17 | **Unit-00** | Switch-Cage | Misato | `10.83.4.68/29` | `255.255.255.248` | `10.83.4.65` | Pilot |
| 18 | **Lilith** | Switch-Dogma | Toji | `10.83.4.74/29` | `255.255.255.248` | `10.83.4.73` | Staf Geofront |
| 19 | **Adam** | Switch-Dogma | Toji | `10.83.4.75/29` | `255.255.255.248` | `10.83.4.73` | Staf Geofront |
| 20 | **Zeruel** | Switch-Monolith | Shigeru | `10.83.4.82/29` | `255.255.255.248` | `10.83.4.81` | Lainnya |
| 21 | **Armisael** | Switch-Monolith | Shigeru | `10.83.4.83/29` | `255.255.255.248` | `10.83.4.81` | Lainnya |
| 22 | **Radar-Array** | Switch-Radar | Makoto | `10.83.4.90/29` | `255.255.255.248` | `10.83.4.89` | Lainnya |
| 23 | **Archive-Vault** | Switch-Archive | Asuka | `10.83.4.98/30` | `255.255.255.252` | `10.83.4.97` | Lainnya |
| 24 | **Spy** | Switch-Intel | Kaji | `10.83.4.102/30` | `255.255.255.252` | `10.83.4.101` | Terduga Dummy System |
| 25 | **Tokyo3-Core** | Switch-Cmd | Gendou | `10.83.4.106/30` | `255.255.255.252` | `10.83.4.105` | Lainnya |

## 3. Peta Kabel & Konvensi Port GNS3 untuk 17 Router (Panduan Fase 2)

Konvensi wajib saat klik kabel di GNS3: **`eth0` = upstream**, **`eth1` = switch LAN lokal**, **`eth2+` = router anak**.

| Router | Jumlah Adapter | Daftar Interface (`ethX` → Tujuan : IP) |
|:---|---:|:---|
| **Gendou** | 9 | `eth0` → **NAT1**: `DHCP`<br>`eth1` → **Switch-Cmd**: `10.83.4.105/30`<br>`eth2` → **Yui**: `10.83.4.109/30`<br>`eth3` → **Hikari**: `10.83.4.113/30`<br>`eth4` → **Asuka**: `10.83.4.117/30`<br>`eth5` → **Kaji**: `10.83.4.121/30`<br>`eth6` → **Misato**: `10.83.4.125/30`<br>`eth7` → **Shigeru**: `10.83.4.129/30`<br>`eth8` → **Fuyutsuki**: `10.83.4.133/30` |
| **Yui** | 5 | `eth0` → **Gendou**: `10.83.4.110/30`<br>`eth1` → **Switch-Hangar**: `10.83.3.1/25`<br>`eth2` → **Mari**: `10.83.4.137/30`<br>`eth3` → **Rei**: `10.83.4.141/30`<br>`eth4` → **Shinji**: `10.83.4.145/30` |
| **Mari** | 2 | `eth0` → **Yui**: `10.83.4.138/30`<br>`eth1` → **Switch-Dock**: `10.83.4.33/28` |
| **Rei** | 2 | `eth0` → **Yui**: `10.83.4.142/30`<br>`eth1` → **Switch-Quarters**: `10.83.0.1/23` |
| **Shinji** | 2 | `eth0` → **Yui**: `10.83.4.146/30`<br>`eth1` → **Switch-Garden**: `10.83.4.1/27` |
| **Hikari** | 3 | `eth0` → **Gendou**: `10.83.4.114/30`<br>`eth1` → **Switch-Comm**: `10.83.2.1/24`<br>`eth2` → **Kaworu**: `10.83.4.149/30` |
| **Kaworu** | 2 | `eth0` → **Hikari**: `10.83.4.150/30`<br>`eth1` → **Switch-Relay**: `10.83.3.225/27` |
| **Asuka** | 4 | `eth0` → **Gendou**: `10.83.4.118/30`<br>`eth1` → **Switch-Archive**: `10.83.4.97/30`<br>`eth2` → **Kensuke**: `10.83.4.153/30`<br>`eth3` → **Ritsuko**: `10.83.4.157/30` |
| **Kensuke** | 2 | `eth0` → **Asuka**: `10.83.4.154/30`<br>`eth1` → **Switch-Bunker**: `10.83.3.129/26` |
| **Ritsuko** | 2 | `eth0` → **Asuka**: `10.83.4.158/30`<br>`eth1` → **Switch-Lab**: `10.83.4.49/29` |
| **Kaji** | 2 | `eth0` → **Gendou**: `10.83.4.122/30`<br>`eth1` → **Switch-Intel**: `10.83.4.101/30` |
| **Misato** | 2 | `eth0` → **Gendou**: `10.83.4.126/30`<br>`eth1` → **Switch-Cage**: `10.83.4.65/29` |
| **Shigeru** | 3 | `eth0` → **Gendou**: `10.83.4.130/30`<br>`eth1` → **Switch-Monolith**: `10.83.4.81/29`<br>`eth2` → **Makoto**: `10.83.4.169/30` |
| **Makoto** | 2 | `eth0` → **Shigeru**: `10.83.4.170/30`<br>`eth1` → **Switch-Radar**: `10.83.4.89/29` |
| **Fuyutsuki** | 4 | `eth0` → **Gendou**: `10.83.4.134/30`<br>`eth1` → **Switch-Terminal**: `10.83.4.57/29`<br>`eth2` → **Maya**: `10.83.4.161/30`<br>`eth3` → **Toji**: `10.83.4.165/30` |
| **Maya** | 2 | `eth0` → **Fuyutsuki**: `10.83.4.162/30`<br>`eth1` → **Switch-Medic**: `10.83.3.193/27` |
| **Toji** | 2 | `eth0` → **Fuyutsuki**: `10.83.4.166/30`<br>`eth1` → **Switch-Dogma**: `10.83.4.73/29` |

## 4. Ringkasan CIDR Summarization di Gendou (Persiapan Soal 3)

Dengan urutan VLSM dan pengelompokan link di atas, **4 pasangan subnet satu cabang dapat diringkas tepat menjadi 1 CIDR**:

- **Cabang Shigeru (LAN — Zona Sensitif):** `10.83.4.80/29` (Switch-Monolith) + `10.83.4.88/29` (Switch-Radar) → **`10.83.4.80/28`**
- **Cabang Yui (Link L2):** `10.83.4.136/30` (Yui–Mari) + `10.83.4.140/30` (Yui–Rei) → **`10.83.4.136/29`**
- **Cabang Asuka (Link L2):** `10.83.4.152/30` (Asuka–Kensuke) + `10.83.4.156/30` (Asuka–Ritsuko) → **`10.83.4.152/29`**
- **Cabang Fuyutsuki (Link L2):** `10.83.4.160/30` (Fuyutsuki–Maya) + `10.83.4.164/30` (Fuyutsuki–Toji) → **`10.83.4.160/29`**

| Cabang (Next-Hop dari Gendou) | Rute Akhir di Gendou (Sudah Diringkas) |
|:---|:---|
| **Yui** (`via 10.83.4.110`) | `10.83.0.0/23`, `10.83.3.0/25`, `10.83.4.0/27`, `10.83.4.32/28`, `10.83.4.136/29`, `10.83.4.144/30` |
| **Hikari** (`via 10.83.4.114`) | `10.83.2.0/24`, `10.83.3.224/27`, `10.83.4.148/30` |
| **Asuka** (`via 10.83.4.118`) | `10.83.3.128/26`, `10.83.4.48/29`, `10.83.4.96/30`, `10.83.4.152/29` |
| **Kaji** (`via 10.83.4.122`) | `10.83.4.100/30` |
| **Misato** (`via 10.83.4.126`) | `10.83.4.64/29` |
| **Shigeru** (`via 10.83.4.130`) | `10.83.4.80/28`, `10.83.4.168/30` |
| **Fuyutsuki** (`via 10.83.4.134`) | `10.83.3.192/27`, `10.83.4.56/29`, `10.83.4.72/29`, `10.83.4.160/29` |

## 5. Contoh Penjelasan Hitungan Satu Subnet (Untuk Laporan Soal 1)

Contoh: **Switch-Garden (`Shinji`)** — kebutuhan `Garden-Staff = 14 host`:

1. Total alamat usable yang dibutuhkan = `14 host + 1 gateway = 15 IP usable`.
2. Cek prefix `/28`: jumlah usable = `2^(32-28) - 2 = 16 - 2 = 14` → **tidak cukup** (kurang 1 untuk gateway).
3. Naik ke prefix terkecil yang muat yaitu **`/27`**: ukuran blok = `2^5 = 32`, usable = `30` (cukup untuk 15 IP, sisa `15` IP).
4. Karena subnet #1–#6 menempati `10.83.0.0` s.d. `10.83.3.255` (total 1.024 IP), alamat awal berikutnya adalah **`10.83.4.0`** (kelipatan 32, valid untuk `/27`).
5. Hasil: Network `10.83.4.0/27`, Netmask `255.255.255.224`, Gateway `10.83.4.1`, Host `Garden-Staff = 10.83.4.2`, Broadcast `10.83.4.31`.
