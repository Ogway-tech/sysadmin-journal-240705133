# Decision Log — Minggu 3: Storage Management dan LVM

Nama: Syadid Multazam  
NIM: 240705133  
VM: ubuntu — Ubuntu 26.04.1 LTS

## 1. Permasalahan dan kondisi awal

Root VM menggunakan partisi ext4 biasa `/dev/sda2`, sehingga VG `ubuntu-vg` pada referensi tidak tersedia. Disk tambahan `/dev/sdb` sekitar 10,1 GiB telah menjadi PV dalam `vg_data`. Pengguna telah membuat `lv_storage` 2 GiB beserta filesystem ext4, mount `/mnt/data`, dan berkas `uji.txt`. LV `var` juga telah diperbesar pengguna dari 2 menjadi 5 GiB sebelum pelaksanaan lanjutan.

## 2. Keputusan teknis

- Konfigurasi PV/VG/LV yang sudah ada diverifikasi dengan `pvs`, `vgs`, `lvs`, dan `lsblk`. Inisialisasi ulang disk atau format ulang `lv_storage` tidak dilakukan karena sudah berisi hasil praktikum.
- `/var` dan `lv_project` menggunakan `vg_data`, sesuai struktur VM. Alokasi akhirnya 2 GiB untuk storage, 5 GiB untuk var, dan 1,5 GiB untuk project; masih menyisakan sekitar 1,6 GiB.
- Hanya LV `var` yang telah dipastikan tidak memiliki signature filesystem dan belum terpasang yang diformat ext4.
- `rsync -aHAXx --numeric-ids` mempertahankan kepemilikan numerik, izin, hard link, ACL, dan extended attributes, serta tidak menyeberang ke filesystem lain.
- Penyalinan awal dilakukan saat sistem aktif. Penulis data seperti cron, rsyslog, snapd, dan tugas pemutakhiran dihentikan sementara sebelum salinan akhir; jurnal disinkronkan dan diarahkan sementara ke penyimpanan runtime. Salinan akhir diperiksa dengan rsync dry-run dan checksum. Tahap migrasi ini memiliki jeda pemeliharaan singkat; tidak diklaim sebagai migrasi layanan tanpa downtime.
- Direktori lama disimpan sebagai `/old_var`, dan LV dipasang sementara di `/new_var` serta bind-mounted ke `/var`. Entri `/etc/fstab` diperiksa dengan `findmnt --verify --verbose`, `systemctl daemon-reload`, dan `mount -a` sebelum reboot.
- Cadangan direktori lama baru dibersihkan setelah boot berikutnya membuktikan `/var` menggunakan LV yang benar, layanan kembali aktif, dan basis data paket dapat dibaca. `/new_var` diperiksa tidak sedang menjadi mount point sebelum dihapus dengan `rmdir`.
- LV `lv_project` dibuat 1 GiB, dipasang, lalu diperbesar menjadi 1,5 GiB menggunakan `lvresize -r`. Checksum berkas uji sebelum dan sesudah resize digunakan untuk memeriksa integritas data.
- Mount `/mnt/data` dan `/mnt/project` juga disimpan pada `/etc/fstab` agar bertahan setelah reboot.

## 3. Evaluasi penggunaan AI

AI membantu pemeriksaan kondisi, pelaksanaan perintah, dokumentasi, dan pengambilan tangkapan layar. Perintah dari referensi disesuaikan dengan keluaran aktual. Risiko utama adalah menyalin nama VG yang tidak tersedia, menginisialisasi ulang disk yang sudah berisi data, serta menghapus `/new_var` ketika masih terpasang. Pemeriksaan eksplisit dan snapshot tambahan digunakan sebelum perubahan.

Log awal mencatat kesalahan opsi tambahan `wipefs -o TYPE`; opsi itu berarti offset, sehingga diperbaiki menjadi `--output TYPE` pada skrip pendukung. Pemeriksaan `wipefs -n` yang dijalankan sebelumnya sudah menunjukkan LV kosong. Log asli dipertahankan agar proses dapat ditinjau. Setelah reboot, jurnal juga memuat penolakan AppArmor pada utilitas `who`; hasil ini dicatat apa adanya dan tidak dinyatakan sebagai jurnal yang sepenuhnya bebas peringatan. Pemeriksaan layanan gagal tetap menunjukkan nol unit dan `dpkg --audit` tidak mengeluarkan masalah.

## 4. Bukti dan batas dokumentasi

`bukti-lvm.txt`, `command-log.txt`, dan log keluaran asli memuat hasil pelaksanaan. Tangkapan layar diambil dari layar VM yang menampilkan keluaran aktual; beberapa layar menampilkan kembali log asli agar hasil yang panjang dapat dibaca. Bukti PV/VG/storage yang telah dikerjakan pengguna adalah verifikasi ulang, bukan rekonstruksi pembuatan awal. Kendala DNS pada contoh PDF tidak dibuat secara sengaja bila tidak terjadi di VM ini.
