
# D1 – DOKUMEN DESAIN BASIS DATA TERDISTRIBUSI

## 1. Pendahuluan

Proyek ini merancang sistem basis data terdistribusi pada PT Digital Nusantara. Sistem menggunakan dua simpul basis data (node) untuk mengelola data pelanggan dan transaksi secara terpisah.

Tujuan rancangan adalah menjaga konsistensi, keamanan, ketersediaan, dan keandalan data melalui fragmentasi, alokasi data, replikasi, serta transaksi terdistribusi. Sistem juga menerapkan kontrol akses berbasis peran dan pencatatan aktivitas untuk mendukung keamanan data.

## 2. Arsitektur Sistem

Sistem terdiri dari dua node MySQL 8.4 yang dijalankan menggunakan Docker Compose.

- Node 1: Database `pelanggan`, menyimpan tabel `data_pelanggan`.
- Node 2: Database `transaksi`, menyimpan tabel `data_transaksi`.

Kedua node berjalan pada lingkungan Docker dengan port host 3307 untuk Node 1 dan 3308 untuk Node 2.

Transaksi yang melibatkan kedua node disimulasikan menggunakan mekanisme XA pada MySQL.

## 3. Rancangan Fragmentasi Data

### 3.1 Fragmentasi Horizontal

Fragmentasi horizontal merupakan pembagian data berdasarkan baris atau kondisi tertentu.

Rancangan pengembangan data pelanggan dibagi berdasarkan wilayah:
- Fragmen Jakarta: data pelanggan yang beralamat di Jakarta.
- Fragmen luar Jakarta: data pelanggan yang beralamat di luar Jakarta.

Pada implementasi saat ini, seluruh data pelanggan masih disimpan dalam tabel `data_pelanggan` di Node 1. Pembagian horizontal berdasarkan wilayah masih berupa rancangan dan belum diterapkan sebagai fragmen fisik pada dua node.

### 3.2 Fragmentasi Vertikal

Fragmentasi vertikal merupakan pembagian tabel berdasarkan kelompok atribut atau kolom.

Rancangan pembagian tabel pelanggan:
- Fragmen identitas: `id` dan `nama`.
- Fragmen kontak: `id`, `alamat`, dan `no_hp`.

Kolom `id` digunakan sebagai atribut penghubung untuk menggabungkan kembali kedua fragmen. Pembagian vertikal ini masih berupa rancangan dan belum diterapkan sebagai tabel fisik terpisah.

## 4. Alokasi Data

| Node | Database | Tabel | Fungsi |
|---|---|---|---|
| Node 1 | pelanggan | data_pelanggan | Menyimpan informasi pelanggan |
| Node 2 | transaksi | data_transaksi | Menyimpan informasi transaksi |

Setiap node memiliki fungsi penyimpanan yang berbeda. Pemisahan ini memungkinkan pengelolaan data pelanggan dan transaksi dilakukan secara terpisah.

## 5. Rancangan Replikasi Data

Replikasi merupakan proses menyalin data dari satu node ke node lain untuk meningkatkan ketersediaan data.

Strategi yang direncanakan adalah replikasi asinkron. Strategi ini dipilih karena node utama tidak perlu menunggu proses penyalinan selesai sebelum melanjutkan transaksi, sehingga waktu tunggu dapat dikurangi.

Data pelanggan direncanakan dapat direplikasi ke node lain sebagai salinan cadangan. Namun, konfigurasi replikasi otomatis belum diterapkan pada implementasi saat ini. Oleh karena itu, konsistensi salinan data belum dapat diuji.

## 6. Analisis Rencana Eksekusi Kueri dan Biaya Transmisi

Eksekusi kueri dilakukan dengan mempertimbangkan lokasi penyimpanan data agar komunikasi antar-node dapat dikurangi.

Contoh rencana:
1. Kueri informasi pelanggan dijalankan pada Node 1.
2. Kueri informasi transaksi dijalankan pada Node 2.
3. Jika diperlukan informasi pelanggan dan transaksi secara bersamaan, sistem mengambil data dari kedua node berdasarkan `id_pelanggan`.

Biaya transmisi dipengaruhi oleh jumlah baris, ukuran atribut yang dikirim, dan frekuensi komunikasi antar-node.

Secara konseptual, biaya transmisi dapat dihitung dengan:

Biaya transmisi = Jumlah data yang dikirim × frekuensi pengiriman.

Pengiriman hanya atribut yang diperlukan dapat mengurangi jumlah data yang ditransmisikan. Nilai biaya transmisi aktual belum diukur karena pengujian kueri terdistribusi dan pengukuran ukuran data belum dilakukan.

## 7. Keamanan dan Konsistensi

Sistem menggunakan MySQL dengan kontrol akses berbasis peran (RBAC). Hak akses dibedakan menjadi administrator, analis, dan pelapor.

Transaksi lintas-node menggunakan mekanisme XA dengan tahapan START, END, PREPARE, dan COMMIT. Mekanisme ini digunakan untuk mengoordinasikan transaksi pada dua node.

Pencatatan audit dilakukan melalui tabel `audit_log` pada masing-masing database. Pada implementasi saat ini, pencatatan audit dilakukan melalui penyisipan data log secara manual setelah transaksi.

## 8. Kesimpulan

Rancangan sistem basis data terdistribusi PT Digital Nusantara menggunakan dua node MySQL dengan pemisahan penyimpanan data pelanggan dan transaksi. Sistem telah memiliki dasar implementasi transaksi XA, RBAC, dan tabel audit log.

Fragmentasi horizontal dan vertikal serta replikasi asinkron masih menjadi bagian rancangan yang perlu dikembangkan lebih lanjut. Pengujian biaya transmisi, replikasi, dan ketahanan terhadap kegagalan juga perlu dilakukan pada tahap implementasi dan pengujian berikutnya.
