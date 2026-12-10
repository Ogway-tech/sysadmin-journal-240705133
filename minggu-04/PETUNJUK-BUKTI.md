# Bukti Praktikum 3 dan 4

Nama: Syadid Multazam  
NIM: 240705133  
VM: `ubuntu`, Ubuntu 26.04.1 LTS  
Repositori: https://github.com/Ogway-tech/sysadmin-journal-240705133

## Cara menggunakan bukti

Buka `BUKA-GALERI.html` untuk melihat daftar gambar. Klik gambar untuk membuka PNG asli yang dapat dimasukkan ke laporan. Folder `Praktikum-3` dan `Praktikum-4` memuat gambar bernomor sesuai tahap pada referensi. Huruf a/b/c menandai bukti tambahan atau pemisahan keluaran panjang agar teks terbaca.

Folder `log-asli` menyimpan keluaran perintah yang sesungguhnya, termasuk pengujian dari Windows. Folder `jurnal` berisi salinan dokumentasi `minggu-03` dan `minggu-04` dari VM. `SHA256SUMS.txt` memuat checksum berkas untuk pemeriksaan integritas.

Sebagian screenshot diambil dari konsol VM yang menampilkan kembali log asli. Teks perintah dan hasil pada log tidak diganti dengan keluaran contoh. Bukti browser dan konsol Windows juga diambil dari aplikasi yang menampilkan hasil pengujian. Gambar pada PDF referensi tidak dipakai sebagai bukti pelaksanaan.

## Penyesuaian terhadap referensi

| Bagian | Kondisi dan penyesuaian |
|---|---|
| Identitas | Menggunakan akun Ubuntu `ubuntu`, nama Syadid Multazam, dan NIM 240705133 sesuai repositori pengguna. Identitas penulis contoh tidak disalin. |
| Versi Ubuntu | VM memakai Ubuntu 26.04.1 LTS; referensi memakai 24.04 LTS. |
| Root dan VG | Root berada pada partisi ext4 `/dev/sda2`, sehingga `ubuntu-vg` tidak tersedia. Semua LV praktikum menggunakan `vg_data` pada disk kedua. |
| Tahap awal Praktikum 3 | PV, VG, `lv_storage` 2 GiB, filesystem, mount `/mnt/data`, dan `uji.txt` sudah dibuat pengguna. LV `var` sudah diperbesar menjadi 5 GiB. Screenshot awal adalah verifikasi konfigurasi tersebut; pembuatan ulang disk tidak dilakukan. |
| Migrasi `/var` | Penyalinan awal dilanjutkan salinan akhir dan pemeriksaan checksum setelah penulis data dihentikan sementara. Ada jeda pemeliharaan singkat; migrasi ini tidak diklaim tanpa downtime. |
| Online resize | `lv_project` dibuat 1 GiB lalu diperbesar menjadi 1,5 GiB saat tetap terpasang. Checksum berkas uji tetap cocok. |
| Host-only awal | Ubuntu ini mendapat DHCP `192.168.56.101` otomatis sehingga antarmuka sudah UP. IP sementara `.20` tetap diuji dan terbukti hilang setelah reboot. |
| Netplan | Berkas NAT bawaan bernama `00-installer-config.yaml`. Berkas Host-only tambahan tetap `60-hostonly.yaml`, mode 600, alamat permanen `192.168.56.10/24`. |
| Pengujian Windows | Ping host menggunakan `ping -n`, sesuai sintaks Windows. SSH langsung dan HTTP diuji dari Windows. |
| Ping balik ke Windows | Guest tidak mendapat balasan ICMP dari host. Aturan Windows tidak diubah. Ping dan SSH dari Windows ke guest berhasil. |
| nftables | Handle dibaca dari keluaran aktual. Policy input tetap accept dan port 22 tetap diizinkan. HTTP gagal saat drop dan pulih setelah rule dicabut. |
| Hole mismatch | Tanpa penerusan NAT web, `127.0.0.1:8080` gagal, sementara `192.168.56.10:8080` berhasil melalui Host-only. Aturan port forwarding kemudian dipulihkan. |
| Kendala pada contoh | Error DNS dan kesalahan ketik pada contoh tidak dibuat secara sengaja. Bukti mengikuti kejadian nyata. |

## Hasil utama

- `/var` menggunakan `/dev/mapper/vg_data-var`, LV 5 GiB, dan terpasang otomatis setelah reboot.
- `/mnt/data` menggunakan LV 2 GiB dan `/mnt/project` menggunakan LV 1,5 GiB; keduanya memiliki entri permanen di `/etc/fstab`.
- `enp0s8` menggunakan `192.168.56.10/24` secara permanen; default route internet tetap melalui NAT `enp0s3`.
- Pengujian drop/pulih HTTP dan ICMP serta perbandingan iptables/nftables direkam pada log dan gambar.
- Kondisi akhir firewall dan layanan HTTP dicatat pada bukti pemeriksaan akhir setelah pengujian.

## Pemetaan bukti ke modul

| Praktikum | Bukti |
|---|---|
| P3 A–B, gambar 1–5 | Konfigurasi disk VirtualBox, PV/VG, mount data, dan detail tiga lapisan LVM. |
| P3 C, gambar 6–13 | Audit var, format LV baru, rsync, pengalihan mount, fstab, reboot, verifikasi, dan pembersihan cadangan. |
| P3 D, gambar 14–15 | LV project 1 GiB, pembesaran online menjadi 1,5 GiB, serta checksum data. |
| P3 E, gambar 16–18 | Berkas jurnal, decision log, commit, push, dan halaman repositori GitHub. |
| P4 A–B, gambar 1–6 | Adapter Host-only, antarmuka, routing, DNS, konektivitas, sockets, serta utilitas jaringan lama. |
| P4 C, gambar 7–10 | IP sementara, ping dan SSH Windows, reboot, serta hilangnya IP sementara. |
| P4 D, gambar 11–17 | Netplan bawaan dan tambahan, mode 600, netplan try, IP permanen, dan uji persistensi reboot. |
| P4 E, gambar 18–30 | HTTP 8080, port forwarding, nftables, handle, blokir/pulih, hole mismatch, ICMP, iptables, dan pembersihan. |
| P4 F, gambar 31–33 | Bukti jaringan, decision log, commit, push, dan pemeriksaan akhir. |

Nomor dan pesan commit lengkap disimpan pada `HASIL-GIT-DAN-VERIFIKASI.txt` setelah seluruh tahap selesai.
