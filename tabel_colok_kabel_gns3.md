# Tabel Colok Kabel GNS3 (Per Bagian & Per Subnet)

**Aturan baku biar tidak ketukar:**
- Router: `eth0` = ke atas (induk / NAT1), `eth1` = ke Switch LAN lokal, `eth2+` = ke router anak.
- Switch: `e0` = ke Router (`eth1`), `e1/e2/e3` = ke Host (`eth0`).
- Jumlah adapter router (atur dulu di *Configure → Network → Adapters*):
  `Gendou = 9` | `Yui = 5` | `Asuka, Fuyutsuki = 4` | `Hikari, Shigeru = 3` | 11 router lain = `2` | semua Host = `1`.

---

## 1. Pusat — Gendou

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **Upstream NAT1** | `Gendou` (`eth0`) | `NAT1` (`nat0`) | `DHCP` | NAT Gateway |
| **S17: `10.83.4.104/30` (Switch-Cmd)** | `Gendou` (`eth1`) | `Switch-Cmd` (`e0`) | `10.83.4.105/30` | *(L2 Switch)* |
| **S17: `10.83.4.104/30` (Switch-Cmd)** | `Switch-Cmd` (`e1`) | `Tokyo3-Core` (`eth0`) | *(L2 Switch)* | `10.83.4.106/30` |

---

## 2. Cabang Yui (Yui, Mari, Rei, Shinji)

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L1: `10.83.4.108/30` (Gendou–Yui)** | `Gendou` (`eth2`) | `Yui` (`eth0`) | `10.83.4.109/30` | `10.83.4.110/30` |
| **S3: `10.83.3.0/25` (Switch-Hangar)** | `Yui` (`eth1`) | `Switch-Hangar` (`e0`) | `10.83.3.1/25` | *(L2 Switch)* |
| **S3: `10.83.3.0/25` (Switch-Hangar)** | `Switch-Hangar` (`e1`) | `Hangar-Crew` (`eth0`) | *(L2 Switch)* | `10.83.3.2/25` |
| **L8: `10.83.4.136/30` (Yui–Mari)** | `Yui` (`eth2`) | `Mari` (`eth0`) | `10.83.4.137/30` | `10.83.4.138/30` |
| **S8: `10.83.4.32/28` (Switch-Dock)** | `Mari` (`eth1`) | `Switch-Dock` (`e0`) | `10.83.4.33/28` | *(L2 Switch)* |
| **S8: `10.83.4.32/28` (Switch-Dock)** | `Switch-Dock` (`e1`) | `Dock-Crew` (`eth0`) | *(L2 Switch)* | `10.83.4.34/28` |
| **L9: `10.83.4.140/30` (Yui–Rei)** | `Yui` (`eth3`) | `Rei` (`eth0`) | `10.83.4.141/30` | `10.83.4.142/30` |
| **S1: `10.83.0.0/23` (Switch-Quarters)** | `Rei` (`eth1`) | `Switch-Quarters` (`e0`) | `10.83.0.1/23` | *(L2 Switch)* |
| **S1: `10.83.0.0/23` (Switch-Quarters)** | `Switch-Quarters` (`e1`) | `Quarters` (`eth0`) | *(L2 Switch)* | `10.83.0.2/23` |
| **L10: `10.83.4.144/30` (Yui–Shinji)** | `Yui` (`eth4`) | `Shinji` (`eth0`) | `10.83.4.145/30` | `10.83.4.146/30` |
| **S7: `10.83.4.0/27` (Switch-Garden)** | `Shinji` (`eth1`) | `Switch-Garden` (`e0`) | `10.83.4.1/27` | *(L2 Switch)* |
| **S7: `10.83.4.0/27` (Switch-Garden)** | `Switch-Garden` (`e1`) | `Garden-Staff` (`eth0`) | *(L2 Switch)* | `10.83.4.2/27` |

---

## 3. Cabang Hikari (Hikari, Kaworu)

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L2: `10.83.4.112/30` (Gendou–Hikari)** | `Gendou` (`eth3`) | `Hikari` (`eth0`) | `10.83.4.113/30` | `10.83.4.114/30` |
| **S2: `10.83.2.0/24` (Switch-Comm)** | `Hikari` (`eth1`) | `Switch-Comm` (`e0`) | `10.83.2.1/24` | *(L2 Switch)* |
| **S2: `10.83.2.0/24` (Switch-Comm)** | `Switch-Comm` (`e1`) | `Comm-Net` (`eth0`) | *(L2 Switch)* | `10.83.2.2/24` |
| **L11: `10.83.4.148/30` (Hikari–Kaworu)** | `Hikari` (`eth2`) | `Kaworu` (`eth0`) | `10.83.4.149/30` | `10.83.4.150/30` |
| **S6: `10.83.3.224/27` (Switch-Relay)** | `Kaworu` (`eth1`) | `Switch-Relay` (`e0`) | `10.83.3.225/27` | *(L2 Switch)* |
| **S6: `10.83.3.224/27` (Switch-Relay)** | `Switch-Relay` (`e1`) | `Relay-Node` (`eth0`) | *(L2 Switch)* | `10.83.3.226/27` |

---

## 4. Cabang Asuka (Asuka, Kensuke, Ritsuko)

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L3: `10.83.4.116/30` (Gendou–Asuka)** | `Gendou` (`eth4`) | `Asuka` (`eth0`) | `10.83.4.117/30` | `10.83.4.118/30` |
| **S15: `10.83.4.96/30` (Switch-Archive)** | `Asuka` (`eth1`) | `Switch-Archive` (`e0`) | `10.83.4.97/30` | *(L2 Switch)* |
| **S15: `10.83.4.96/30` (Switch-Archive)** | `Switch-Archive` (`e1`) | `Archive-Vault` (`eth0`) | *(L2 Switch)* | `10.83.4.98/30` |
| **L12: `10.83.4.152/30` (Asuka–Kensuke)** | `Asuka` (`eth2`) | `Kensuke` (`eth0`) | `10.83.4.153/30` | `10.83.4.154/30` |
| **S4: `10.83.3.128/26` (Switch-Bunker)** | `Kensuke` (`eth1`) | `Switch-Bunker` (`e0`) | `10.83.3.129/26` | *(L2 Switch)* |
| **S4: `10.83.3.128/26` (Switch-Bunker)** | `Switch-Bunker` (`e1`) | `Sachiel` (`eth0`) | *(L2 Switch)* | `10.83.3.130/26` |
| **L13: `10.83.4.156/30` (Asuka–Ritsuko)** | `Asuka` (`eth3`) | `Ritsuko` (`eth0`) | `10.83.4.157/30` | `10.83.4.158/30` |
| **S9: `10.83.4.48/29` (Switch-Lab)** | `Ritsuko` (`eth1`) | `Switch-Lab` (`e0`) | `10.83.4.49/29` | *(L2 Switch)* |
| **S9: `10.83.4.48/29` (Switch-Lab)** | `Switch-Lab` (`e1`) | `Entry-Plug` (`eth0`) | *(L2 Switch)* | `10.83.4.50/29` |
| **S9: `10.83.4.48/29` (Switch-Lab)** | `Switch-Lab` (`e2`) | `Dummy-Plug` (`eth0`) | *(L2 Switch)* | `10.83.4.51/29` |

---

## 5. Cabang Kaji & Misato

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L4: `10.83.4.120/30` (Gendou–Kaji)** | `Gendou` (`eth5`) | `Kaji` (`eth0`) | `10.83.4.121/30` | `10.83.4.122/30` |
| **S16: `10.83.4.100/30` (Switch-Intel)** | `Kaji` (`eth1`) | `Switch-Intel` (`e0`) | `10.83.4.101/30` | *(L2 Switch)* |
| **S16: `10.83.4.100/30` (Switch-Intel)** | `Switch-Intel` (`e1`) | `Spy` (`eth0`) | *(L2 Switch)* | `10.83.4.102/30` |
| **L5: `10.83.4.124/30` (Gendou–Misato)** | `Gendou` (`eth6`) | `Misato` (`eth0`) | `10.83.4.125/30` | `10.83.4.126/30` |
| **S11: `10.83.4.64/29` (Switch-Cage)** | `Misato` (`eth1`) | `Switch-Cage` (`e0`) | `10.83.4.65/29` | *(L2 Switch)* |
| **S11: `10.83.4.64/29` (Switch-Cage)** | `Switch-Cage` (`e1`) | `Unit-01` (`eth0`) | *(L2 Switch)* | `10.83.4.66/29` |
| **S11: `10.83.4.64/29` (Switch-Cage)** | `Switch-Cage` (`e2`) | `Unit-02` (`eth0`) | *(L2 Switch)* | `10.83.4.67/29` |
| **S11: `10.83.4.64/29` (Switch-Cage)** | `Switch-Cage` (`e3`) | `Unit-00` (`eth0`) | *(L2 Switch)* | `10.83.4.68/29` |

---

## 6. Cabang Shigeru (Shigeru, Makoto)

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L6: `10.83.4.128/30` (Gendou–Shigeru)** | `Gendou` (`eth7`) | `Shigeru` (`eth0`) | `10.83.4.129/30` | `10.83.4.130/30` |
| **S13: `10.83.4.80/29` (Switch-Monolith)** | `Shigeru` (`eth1`) | `Switch-Monolith` (`e0`) | `10.83.4.81/29` | *(L2 Switch)* |
| **S13: `10.83.4.80/29` (Switch-Monolith)** | `Switch-Monolith` (`e1`) | `Zeruel` (`eth0`) | *(L2 Switch)* | `10.83.4.82/29` |
| **S13: `10.83.4.80/29` (Switch-Monolith)** | `Switch-Monolith` (`e2`) | `Armisael` (`eth0`) | *(L2 Switch)* | `10.83.4.83/29` |
| **L16: `10.83.4.168/30` (Shigeru–Makoto)** | `Shigeru` (`eth2`) | `Makoto` (`eth0`) | `10.83.4.169/30` | `10.83.4.170/30` |
| **S14: `10.83.4.88/29` (Switch-Radar)** | `Makoto` (`eth1`) | `Switch-Radar` (`e0`) | `10.83.4.89/29` | *(L2 Switch)* |
| **S14: `10.83.4.88/29` (Switch-Radar)** | `Switch-Radar` (`e1`) | `Radar-Array` (`eth0`) | *(L2 Switch)* | `10.83.4.90/29` |

---

## 7. Cabang Fuyutsuki (Fuyutsuki, Maya, Toji)

| Subnet / Link | Dari Perangkat & Port | Ke Perangkat & Port | IP Sisi Kiri | IP Sisi Kanan |
| :--- | :--- | :--- | :--- | :--- |
| **L7: `10.83.4.132/30` (Gendou–Fuyutsuki)** | `Gendou` (`eth8`) | `Fuyutsuki` (`eth0`) | `10.83.4.133/30` | `10.83.4.134/30` |
| **S10: `10.83.4.56/29` (Switch-Terminal)** | `Fuyutsuki` (`eth1`) | `Switch-Terminal` (`e0`) | `10.83.4.57/29` | *(L2 Switch)* |
| **S10: `10.83.4.56/29` (Switch-Terminal)** | `Switch-Terminal` (`e1`) | `Magi-Casper` (`eth0`) | *(L2 Switch)* | `10.83.4.58/29` |
| **S10: `10.83.4.56/29` (Switch-Terminal)** | `Switch-Terminal` (`e2`) | `Magi-Balthasar` (`eth0`) | *(L2 Switch)* | `10.83.4.59/29` |
| **S10: `10.83.4.56/29` (Switch-Terminal)** | `Switch-Terminal` (`e3`) | `Magi-Melchior` (`eth0`) | *(L2 Switch)* | `10.83.4.60/29` |
| **L14: `10.83.4.160/30` (Fuyutsuki–Maya)** | `Fuyutsuki` (`eth2`) | `Maya` (`eth0`) | `10.83.4.161/30` | `10.83.4.162/30` |
| **S5: `10.83.3.192/27` (Switch-Medic)** | `Maya` (`eth1`) | `Switch-Medic` (`e0`) | `10.83.3.193/27` | *(L2 Switch)* |
| **S5: `10.83.3.192/27` (Switch-Medic)** | `Switch-Medic` (`e1`) | `Pen-Pen` (`eth0`) | *(L2 Switch)* | `10.83.3.194/27` |
| **S5: `10.83.3.192/27` (Switch-Medic)** | `Switch-Medic` (`e2`) | `Medic-Bay` (`eth0`) | *(L2 Switch)* | `10.83.3.195/27` |
| **L15: `10.83.4.164/30` (Fuyutsuki–Toji)** | `Fuyutsuki` (`eth3`) | `Toji` (`eth0`) | `10.83.4.165/30` | `10.83.4.166/30` |
| **S12: `10.83.4.72/29` (Switch-Dogma)** | `Toji` (`eth1`) | `Switch-Dogma` (`e0`) | `10.83.4.73/29` | *(L2 Switch)* |
| **S12: `10.83.4.72/29` (Switch-Dogma)** | `Switch-Dogma` (`e1`) | `Lilith` (`eth0`) | *(L2 Switch)* | `10.83.4.74/29` |
| **S12: `10.83.4.72/29` (Switch-Dogma)** | `Switch-Dogma` (`e2`) | `Adam` (`eth0`) | *(L2 Switch)* | `10.83.4.75/29` |
