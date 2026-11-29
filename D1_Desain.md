
# D1 – DOKUMEN DESAIN BASIS DATA TERDISTRIBUSI

## 1. Pendahuluan

Proyek ini merancang dan mengimplementasikan sistem basis data terdistribusi pada PT Digital Nusantara. Sistem menggunakan dua node MySQL yang dijalankan melalui Docker Compose.

Tujuan sistem adalah memisahkan pengelolaan data pelanggan dan transaksi, menjaga konsistensi transaksi lintas-node, serta menerapkan keamanan dan pencatatan aktivitas database.

## 2. Arsitektur Sistem

Sistem terdiri dari dua node database:

- Node 1: Database `pelanggan`, menyimpan tabel `data_pelanggan`.
- Node 2: Database `transaksi`, menyimpan tabel `data_transaksi`.

Kedua node menggunakan MySQL 8.4 dan dijalankan dalam container Docker yang terpisah.

Pembagian ini memungkinkan setiap node mengelola data sesuai fungsinya. Komunikasi database dilakukan melalui port yang telah ditentukan pada Docker Compose.

## 3. Rancangan Fragmentasi Data


### 3.1 Fragmentasi Horizontal

Fragmentasi horizontal adalah pembagian data berdasarkan baris atau kondisi tertentu. Pada rancangan sistem ini, data pelanggan dibagi berdasarkan wilayah alamat, yaitu:

- Fragmen Jakarta: data pelanggan dengan alamat di Jakarta.
- Fragmen luar Jakarta: data pelanggan dengan alamat di luar Jakarta.

Pembagian tersebut merupakan rancangan pengembangan. Pada implementasi saat ini, seluruh data pelanggan masih disimpan pada Node 1, sedangkan Node 2 digunakan untuk menyimpan data transaksi. Oleh karena itu, fragmentasi horizontal belum diterapkan secara fisik.


### 3.2 Fragmentasi Vertikal

Fragmentasi vertikal merupakan pembagian tabel berdasarkan kolom atau atribut.

Rancangan pembagian tabel pelanggan:

- Fragmen identitas: `id` dan `nama`.
- Fragmen kontak: `id`, `alamat`, dan `no_hp`.

Atribut `id` digunakan sebagai penghubung untuk menggabungkan kembali data dari kedua fragmen.

Fragmentasi vertikal ini masih berupa rancangan dan belum diterapkan sebagai tabel terpisah pada implementasi saat ini.

## 4. Alokasi Data


Alokasi data dilakukan berdasarkan fungsi masing-masing node agar pengelolaan data pelanggan dan transaksi dapat dipisahkan.

| Node | Database | Tabel | Fungsi |
|---|---|---|---|
| Node 1 | pelanggan | data_pelanggan | Menyimpan informasi pelanggan |
| Node 2 | transaksi | data_transaksi | Menyimpan informasi transaksi |

Pada implementasi ini, Node 1 bertanggung jawab menyimpan data pelanggan, sedangkan Node 2 bertanggung jawab menyimpan data transaksi. Pemisahan tersebut bertujuan agar setiap node mengelola data sesuai fungsinya.

Kedua database berjalan pada container MySQL yang berbeda dan dapat diakses melalui port masing-masing. Node 1 menggunakan port 3307, sedangkan Node 2 menggunakan port 3308.

Saat ini, kedua node belum menggunakan mekanisme replikasi otomatis sehingga masing-masing menyimpan data secara terpisah.


## 5. Strategi Replikasi Data


Replikasi merupakan proses menyalin data dari satu node ke node lainnya untuk meningkatkan ketersediaan dan membantu pemulihan data.

Strategi replikasi yang dipilih dalam rancangan ini adalah replikasi asinkron. Pada replikasi asinkron, node utama tidak perlu menunggu proses penyalinan data ke node lain selesai sebelum melanjutkan transaksi.

Keuntungan strategi ini adalah mengurangi waktu tunggu transaksi dan beban komunikasi antar-node. Namun, terdapat risiko keterlambatan sinkronisasi sehingga data pada node salinan mungkin belum sama dengan data terbaru pada node utama.

Dalam implementasi proyek ini, replikasi belum dikonfigurasi secara otomatis. Kedua node MySQL masih berjalan secara independen. Oleh karena itu, replikasi asinkron merupakan strategi yang direncanakan dan belum menjadi fitur yang diuji secara langsung.


## 6. Analisis Biaya Transmisi Kueri

Biaya transmisi kueri dipengaruhi oleh jumlah data dan atribut yang dikirim melalui jaringan.

Dalam rancangan sistem ini:

- Kueri data pelanggan diarahkan ke Node 1.
- Kueri data transaksi diarahkan ke Node 2.
- Pengambilan data sebaiknya hanya menggunakan atribut yang diperlukan.
- Pengiriman data yang tidak diperlukan dapat menambah beban komunikasi jaringan.

Secara sederhana, biaya transmisi dapat dianalisis menggunakan rumus:

Biaya transmisi = Jumlah data yang dikirim × Biaya transmisi per satuan data.

Pengukuran numerik belum dilakukan pada implementasi ini. Oleh karena itu, analisis masih berdasarkan lokasi penyimpanan dan kebutuhan data pada masing-masing node.

### Contoh Perhitungan Biaya Transmisi

Sebagai ilustrasi, diasumsikan satu baris data memiliki ukuran rata-rata 100 byte dan biaya transmisi sebesar 1 satuan per byte.

- Jika query mengirim 10 baris data, jumlah data yang dikirim adalah 10 × 100 = 1.000 byte.
- Jika query hanya mengambil atribut yang diperlukan sehingga ukuran data menjadi 60 byte per baris, jumlah data yang dikirim adalah 10 × 60 = 600 byte.

Dengan demikian, pengiriman atribut yang diperlukan dapat mengurangi jumlah data yang ditransmisikan sebesar 400 byte atau 40%.

Perhitungan ini merupakan simulasi berdasarkan asumsi ukuran data, bukan hasil pengukuran langsung dari implementasi sistem.

## 7. Keamanan dan Transaksi Terdistribusi

### 7.1 Role-Based Access Control (RBAC)

Sistem menerapkan tiga akun pengguna pada masing-masing node:

- Administrator: memiliki hak akses pengelolaan data sesuai konfigurasi.
- Analis: memiliki hak untuk membaca data utama.
- Pelapor: memiliki hak membaca data utama dan audit log.

Pengujian menunjukkan akun analis dan pelapor tidak memiliki izin untuk melakukan perubahan data menggunakan perintah UPDATE.

### 7.2 Transaksi Terdistribusi dengan XA

Transaksi lintas-node disimulasikan menggunakan mekanisme XA dengan tahapan:

1. XA START
2. XA END
3. XA PREPARE
4. XA COMMIT

Pengujian dilakukan pada Node 1 dan Node 2 menggunakan identitas transaksi yang sama.

Koordinasi tahap XA dilakukan secara manual melalui perintah SQL pada masing-masing node. Implementasi ini belum menggunakan koordinator transaksi otomatis.

### 7.3 Audit Trail

Setiap database memiliki tabel `audit_log` untuk mencatat aktivitas transaksi.

Informasi yang dicatat meliputi identitas transaksi, nama node, pengguna database, jenis aktivitas, tabel, ID data, fase transaksi, dan waktu kejadian.

Pada implementasi saat ini, pencatatan audit dilakukan dengan memasukkan data log secara manual setelah transaksi. Audit log belum dibuat otomatis menggunakan trigger atau mekanisme terpusat.

## 8. Kesimpulan

Rancangan sistem basis data terdistribusi PT Digital Nusantara menggunakan dua node MySQL dengan pemisahan data pelanggan dan transaksi.

Implementasi telah mencakup penggunaan Docker Compose, simulasi transaksi XA, pengaturan hak akses pengguna menggunakan RBAC, serta tabel audit log pada masing-masing node.

Fragmentasi horizontal, fragmentasi vertikal, dan replikasi asinkron masih berupa rancangan pengembangan yang belum diterapkan. Analisis biaya transmisi telah diberikan melalui simulasi perhitungan berdasarkan asumsi ukuran data, tetapi belum dilakukan pengukuran langsung pada implementasi.

Dengan demikian, sistem telah memiliki dasar implementasi basis data terdistribusi, tetapi masih memerlukan pengembangan dan pengujian lebih lanjut untuk memenuhi seluruh kebutuhan rancangan.
