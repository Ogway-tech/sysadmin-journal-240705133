# Decision Log UAS — Server Arsip Departemen
NIM: 240705133
Digit: 3
Kata: katalog
LV: lv_katalog
Mount: /srv/katalog
IP Host-only: 192.168.56.33/24
Port: 8093
Rute: 172.16.3.0/24 via 192.168.56.1

## 1. Permasalahan
Server arsip departemen harus menyimpan tiga jenis berkas, menyajikan
direktori publik lewat web hanya kepada administrator, dan bertahan
setelah reboot. Saya membagi solusi menjadi storage LVM, permission
berbasis group, jaringan Netplan, dan firewall nftables.

## 2. Keputusan Teknis

### Storage
Saya memakai LVM karena volume dapat diperbesar tanpa mempartisi ulang
dan tanpa mematikan sistem. Ukuran awal 1 GB memberi ruang untuk data
awal; saya perbesar ke 1,5 GB untuk membuktikan ext4 dapat di-resize
online dengan opsi -r. fstab saya validasi dengan findmnt --verify dan
mount -a sebelum reboot agar tidak masuk emergency mode.

### Permission
- dosen-only: 2770 (drwxrws---), root:dosen. SetGID agar berkas baru
  bergroup dosen; others 0 agar tidak bisa masuk.
- tugas: 3770 (drwxrws--T), root:mahasiswa. SetGID + Sticky; group
  mahasiswa rwx, others 0. Sticky mencegah mahasiswa menghapus berkas
  mahasiswa lain.
- publik: 2775 (drwxrwsr-x), root:dosen. Group dosen rwx; others r-x.

Saya memakai group, bukan chmod 777, karena 777 memberi semua orang
hak tulis dan menghapus least-privilege. Pada tugas saya memilih T
(kapital) karena others tidak punya execute (others 0); kalau 1777,
others bisa masuk dan menulis.

### Jaringan
Saya memakai Netplan, bukan ip addr add, karena Netplan deklaratif dan
persisten setelah reboot. Saya tidak menambah default route di adaptor
Host-only karena default route tetap lewat NAT; rute 172.16.3.0/24
hanya rute statis untuk pembuktian. Saya memakai netplan try agar
perubahan otomatis kembali jika konfigurasi salah.

### Firewall
Urutan aturan: (1) tcp dport 22 accept, (2) ip saddr 192.168.56.1
tcp dport 8093 accept, (3) tcp dport 8093 drop. Aturan allow harus
sebelum drop. Policy tetap accept. Laptop lewat Host-only memiliki
source 192.168.56.1 sehingga cocok dengan aturan allow. Laptop lewat
Port Forwarding NAT sampai di VM dengan source 10.0.2.2 sehingga
kena drop. Port Forwarding membuka lubang di NAT, tetapi nft hanya
membuka lubang untuk 192.168.56.1.

## 3. Jawaban Bagian D

### Kasus 1
Penyebab: Guest Port di Port Forwarding salah, 8049 seharusnya 8094.
Urutan pemeriksaan: layanan (ss) -> firewall VM (nft) -> Port Forwarding.
Perbaikan: ubah Guest Port menjadi 8094, simpan, uji ulang.

### Kasus 2
Penyebab: fstab memakai /dev/mapper/vg_data-lv-riset, padahal LV
bernama lv_riset. Device tidak ada sehingga /srv/riset tidak ter-mount.
Urutan pemeriksaan: df/findmnt -> tail /etc/fstab -> lvs -> ls
/dev/mapper -> findmnt --verify.
Perbaikan: ubah menjadi /dev/mapper/vg_data-lv_riset, lalu
systemctl daemon-reload, findmnt --verify, mount -a.

### Kasus 3
Penyebab 1: direktori drwxrwx--- tidak memiliki SetGID, sehingga
berkas baru bergroup dosen1, bukan dosen.
Penyebab 2: sesi pembuat memakai umask 022 sehingga berkas 644 dan
group tidak punya izin tulis.
Perbaikan berkas lama: chgrp dosen + chmod 664.
Perbaikan permanen: chmod 2770 pada direktori + umask 0002.

## 4. Laporan Penggunaan AI
Selama mengerjakan Bagian A–D, saya memakai AI (DeepSeek via OpenCode)
untuk membantu memahami urutan langkah, memeriksa perintah, dan
menyusun kerangka Decision Log. Prompt yang saya gunakan: "Bantu
uraikan langkah UAS Praktikum sesuai NIM 240705133." Bagian yang
dibantu: storage, permission, Netplan, nftables, dan kerangka kasus
diagnosis. Saya tetap menjalankan dan memverifikasi setiap perintah
di VM sendiri.

