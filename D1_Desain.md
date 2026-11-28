
# D1 – DOKUMEN DESAIN BASIS DATA TERDISTRIBUSI

## 1. Pendahuluan

Proyek ini merancang sistem basis data terdistribusi pada PT Digital Nusantara. Sistem menggunakan dua simpul basis data untuk mengelola data pelanggan dan transaksi secara terpisah.

Tujuan rancangan adalah menjaga konsistensi, keamanan, ketersediaan, dan keandalan data melalui fragmentasi, alokasi data, replikasi, serta transaksi terdistribusi.

## 2. Arsitektur Sistem

Sistem terdiri dari dua node:

- Node 1: Database pelanggan, berisi tabel data_pelanggan.
- Node 2: Database transaksi, berisi tabel data_transaksi.

Kedua node menggunakan MySQL 8.4 dan dijalankan melalui Docker Compose.

## 3. Rancangan Fragmentasi Data

### 3.1 Fragmentasi Horizontal

Fragmentasi horizontal membagi baris data berdasarkan kondisi tertentu.

Rancangan pembagian:
- Node 1 menyimpan data pelanggan berdasarkan wilayah Jakarta.
- Node 2 direncanakan menyimpan data pelanggan dari wilayah di luar Jakarta sebagai fragmen tambahan.

Pembagian ini merupakan rancangan pengembangan. Implementasi saat ini masih menggunakan tabel pelanggan pada Node 1.

### 3.2 Fragmentasi Vertikal

Fragmentasi vertikal membagi kolom dalam tabel berdasarkan kebutuhan akses.

Rancangan:
- Fragmen identitas: id dan nama pelanggan.
- Fragmen kontak: id, alamat, dan no_hp.

Kolom id digunakan sebagai penghubung kedua fragmen.

## 4. Alokasi Data

Alokasi data dirancang sebagai berikut:

| Node | Database | Data |
|---|---|---|
| Node 1 | pelanggan | data_pelanggan |
| Node 2 | transaksi | data_transaksi |

Setiap node memiliki fungsi berbeda untuk memisahkan pengelolaan data pelanggan dan transaksi.

## 5. Rancangan Replikasi

Replikasi direncanakan menggunakan pendekatan asinkron untuk mengurangi waktu tunggu transaksi antar-node.

Data yang dapat direplikasi adalah data pelanggan yang dibutuhkan oleh proses transaksi pada Node 2.

Replikasi ini masih berupa rancangan dan belum dikonfigurasi pada implementasi saat ini.

## 6. Analisis Biaya Transmisi Kueri

Biaya transmisi kueri dipengaruhi oleh jumlah data yang dikirimkan antar-node dan frekuensi komunikasi jaringan.

Rancangan optimasi:
- Kueri data pelanggan dilakukan pada Node 1.
- Kueri transaksi dilakukan pada Node 2.
- Pengiriman data antar-node dibatasi pada atribut yang dibutuhkan.
- Penggunaan fragmentasi diharapkan mengurangi transmisi data yang tidak diperlukan.

Biaya transmisi secara kuantitatif belum diukur dan memerlukan pengujian lebih lanjut.

## 7. Kesimpulan

Rancangan sistem menggunakan dua node MySQL dengan pembagian fungsi data pelanggan dan transaksi. Fragmentasi dan replikasi direncanakan untuk mendukung efisiensi akses dan ketersediaan data. Implementasi lanjutan diperlukan agar seluruh rancangan dapat diterapkan dan diuji.
