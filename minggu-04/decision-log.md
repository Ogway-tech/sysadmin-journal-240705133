# Decision Log — Minggu 4: Konfigurasi Jaringan dan Firewall

Nama: Syadid Multazam  
NIM: 240705133  
VM: ubuntu — Ubuntu 26.04.1 LTS

## 1. Permasalahan

VM memerlukan akses internet melalui NAT serta koneksi langsung dari Windows melalui Host-only. Praktikum membandingkan konfigurasi IP sementara dengan konfigurasi Netplan yang bertahan setelah reboot, lalu menguji pengaruh firewall dan port forwarding terhadap layanan HTTP.

## 2. Keputusan teknis

- Adapter 1 NAT tetap menggunakan DHCP pada `enp0s3`, dengan default route melalui `10.0.2.2` serta port forwarding SSH `127.0.0.1:2222` ke port guest 22.
- Adapter 2 menggunakan jaringan Host-only dengan alamat host `192.168.56.1/24`. Pada Ubuntu 26.04 ini, konfigurasi runtime `zzzz-dracut-default.network` otomatis memberi DHCP `192.168.56.101`; antarmuka awal sudah UP. IP sementara guest `192.168.56.20/24` dipasang memakai `ip addr add` dan diuji dari Windows. Sesudah reboot, alamat sementara diperiksa hilang, sementara alamat DHCP kembali tersedia. Perbedaan terhadap tampilan DOWN pada referensi dicatat sesuai hasil nyata.
- Alamat permanen guest `192.168.56.10/24` dideklarasikan di `/etc/netplan/60-hostonly.yaml`, dengan izin berkas 600. Konfigurasi NAT bawaan dipertahankan dan konfigurasi baru diperiksa memakai `netplan generate` serta `netplan try`.
- Host-only tidak diberi default gateway atau DNS tambahan. Akses internet tetap menggunakan NAT, sehingga tidak muncul dua default route yang saling bersaing.
- Ping dari guest ke host Windows tidak mendapat balasan. Ini tidak membatalkan hasil ping dan SSH dari Windows ke guest; respons ICMP Windows dapat dibatasi firewall host. Aturan firewall Windows tidak diubah untuk pengujian ini.
- Pengujian ping dari Windows memakai `ping -n`, sesuai sintaks Windows; opsi `-c` pada referensi berlaku untuk Linux.
- HTTP Python dijalankan sementara sebagai pengguna ubuntu pada port 8080 dan direktori `/tmp`, dikelola sebagai layanan transient agar tetap berjalan ketika sesi SSH berubah. Layanan dihentikan setelah seluruh pengujian.
- Port forwarding web dibatasi pada loopback host `127.0.0.1:8080`. nftables menggunakan chain input dengan policy accept, aturan accept SSH port 22, lalu aturan drop terbatas untuk TCP 8080 atau ICMP echo-request saat pengujian.
- Nomor handle dibaca dari keluaran aktual `nft -a`; angka pada contoh PDF tidak dianggap tetap.
- `drop` membuang paket tanpa respons penolakan, sedangkan `reject` mengirim respons penolakan. Pengujian ini menunjukkan timeout/kegagalan koneksi akibat drop, bukan jaminan bahwa keberadaan host tersembunyi.
- Backend iptables diperiksa dengan `iptables --version`. Aturan iptables pada backend nf_tables diperiksa kembali melalui nftables, kemudian dicabut.
- Ruleset sebelum praktikum diperiksa kosong. Pembersihan akhir hanya dilakukan setelah aturan praktikum dan hasil uji tersimpan.

## 3. Analisis dua lapisan dan hole mismatch

Akses melalui `http://127.0.0.1:8080` bergantung pada layanan yang mendengarkan, penerusan NAT VirtualBox, serta filter input guest. Ketika port forwarding web dihapus sementara, akses melalui loopback host gagal walaupun nftables mengizinkannya. Koneksi melalui IP Host-only dapat tetap berhasil karena menggunakan jalur lain. Port forwarding merupakan pemetaan NAT, sehingga bukan pengganti firewall sistem operasi.

Urutan diagnosis: periksa listener dengan `ss`, periksa ruleset dan counter nftables, lalu periksa port forwarding dan adapter VirtualBox. Pengujian HTTP host menggunakan koneksi baru dan batas waktu agar hasil gagal dapat dibedakan dari halaman browser yang tersimpan.

## 4. Evaluasi penggunaan AI

AI membantu menjalankan praktikum dan mencatat hasil nyata. Konfigurasi default drop serta pemblokiran SSH/gateway tidak diperlukan untuk tugas ini. AI harus mengenali perbedaan perintah Windows dan Linux, membaca handle aktual, serta membedakan pengujian dari host dengan ping ke IP guest sendiri. Screenshot dan log berasal dari pelaksanaan pada VM pengguna, bukan dari gambar referensi.
