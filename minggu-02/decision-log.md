Decision Log - Minggu 2
1. Permasalahan
Music (/usr/local/share/Music): Butuh folder kolaborasi tim, file baru otomatis masuk group, orang luar dilarang masuk.

Research (/usr/local/share/Research): Tempat kerja bareng user master dan project4 di group research, akses penuh untuk anggota dan tertutup untuk luar.

SecureDocs (/opt/SecureDocs): Folder laporan akuntan (akuntan1, akuntan2 di group finance) dengan syarat file otomatis jadi milik group, diisolasi dari luar, dan file yang sudah di-upload tidak boleh dihapus atau di-rename oleh sesama anggota group.

2. Keputusan Teknis
SetGID (2770 di Music & Research): Dipakai agar setiap file/folder baru otomatis mewarisi group induknya (music atau research), bukan group pribadi pembuatnya.

Sticky Bit (3770 di SecureDocs): Dipakai dengan izin drwxrws--T agar sesama anggota group bisa mengedit file, tapi hanya pemilik file atau root yang bisa menghapus atau mengganti nama file tersebut, sehingga aman dari kehapus teman.

Hindari chmod 777: Melanggar prinsip keamanan (least-privilege) karena memberi akses penuh ke semua orang (others), yang berbahaya bagi keamanan data.
