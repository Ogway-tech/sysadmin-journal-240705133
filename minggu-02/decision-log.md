## 1. Permasalahan
Sistem membutuhkan tiga direktori kolaborasi dengan kebijakan akses yang berbeda-beda:
- **`/usr/local/share/Music`**: Direktori bersama untuk tim musik agar anggota dapat berkolaborasi dalam produksi audio.
- **`/usr/local/share/Research`**: Direktori kolaborasi riset bagi pengguna `master` dan tim peneliti untuk berbagi data eksperimen.
- **`/opt/SecureDocs`**: Direktori penyimpanan laporan keuangan bagi tim akuntan (`akuntansi`) dengan standar kerahasiaan tinggi.

## 2. Keputusan Teknis
- **Penggunaan Group Khusus vs `chmod 777`**: Pemberian izin akses dilakukan melalui grup spesifik (`music`, `research`, dan `akuntansi`) sesuai prinsip hak akses minimum (*least privilege*), bukan dengan membuka akses penuh ke semua pengguna.
- **Permission `2770` pada `Music` dan `Research`**: Digit pertama (`2`) mengaktifkan bit **SetGID (SGID)** agar berkas atau subdirektori baru mewarisi kepemilikan grup direktori induknya, sedangkan `770` memberikan hak baca, tulis, dan eksekusi penuh kepada pemilik dan anggota grup tanpa akses bagi pengguna lain (*others*).
- **Permission `3770` pada `SecureDocs`**: Digit pertama (`3`) mengaktifkan **SetGID + Sticky Bit** ($2 + 1 = 3$) agar berkas baru mewarisi grup `akuntansi` sekaligus mencegah anggota non-pemilik menghapus atau mengganti nama berkas milik pengguna lain, dipadukan dengan izin `770`.
- **Pengaturan `umask 0002`**: Diterapkan pada sesi kerja kolaboratif agar berkas baru memiliki izin bawaan `rw-rw----` (`664`) dan direktori `rwxrwxr-x` (`775`), sehingga anggota grup dapat saling mengedit berkas tanpa kendala izin.
