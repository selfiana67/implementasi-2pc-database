
**Spesifikasi:**
- Node 1: Container database_node1, MySQL 8.4, Port Host 3307
- Node 2: Container database_node2, MySQL 8.4, Port Host 3308
- Jaringan: Satu jaringan Docker privat agar kedua node dapat berkomunikasi tanpa terpapar ke jaringan publik.

## 3. Rancangan Fragmentasi Data

### 3.1 Fragmentasi Vertikal (Diterapkan)
Fragmentasi vertikal diterapkan pada level skema dengan memisahkan tabel berdasarkan fungsi bisnis:
- Fragmen Pelanggan (Node 1): id, nama, alamat, no_hp
- Fragmen Transaksi (Node 2): id, pelanggan_id, jumlah, status

Pemisahan ini mengurangi beban tiap node, karena kueri pelanggan tidak perlu mengakses tabel transaksi, dan sebaliknya. Atribut pelanggan_id pada Node 2 berfungsi sebagai kunci penghubung (join key) ke id pada Node 1.

### 3.2 Fragmentasi Horizontal (Diterapkan Secara Logis)
Pada tabel data_pelanggan di Node 1, diterapkan aturan fragmentasi horizontal berdasarkan wilayah:
- Fragmen H1 - Jakarta: WHERE alamat LIKE '%Jakarta%'
- Fragmen H2 - Luar Jakarta: WHERE alamat NOT LIKE '%Jakarta%'

Aturan ini digunakan sebagai dasar alokasi dan optimasi kueri. Pada implementasi tahap awal, kedua fragmen disimpan pada Node 1 untuk menjaga kesederhanaan, dengan skema yang sudah siap untuk dipisah ke simpul tambahan jika volume data meningkat.

Rekonstruksi: SELECT * FROM Fragmen_H1 UNION ALL SELECT * FROM Fragmen_H2

## 4. Alokasi Fragmen

| Fragmen | Node | Database | Tabel | Kunci Fragmentasi |
| :--- | :--- | :--- | :--- | :--- |
| Fragmen Pelanggan - Identitas & Kontak | Node 1 | pelanggan | data_pelanggan | id |
| Fragmen Pelanggan - Jakarta | Node 1 | pelanggan | data_pelanggan | alamat = Jakarta |
| Fragmen Pelanggan - Luar Jakarta | Node 1 | pelanggan | data_pelanggan | alamat != Jakarta |
| Fragmen Transaksi | Node 2 | transaksi | data_transaksi | pelanggan_id |
| Audit Log Node 1 | Node 1 | pelanggan | audit_log | node_name |
| Audit Log Node 2 | Node 2 | transaksi | audit_log | node_name |

Justifikasi Alokasi: Alokasi berbasis fungsi bisnis dipilih karena pola akses pelanggan dan transaksi berbeda. Pemisahan ini meminimalkan transaksi lintas-simpul untuk kueri lokal dan hanya menggunakan 2PC saat transaksi benar-benar membutuhkan kedua node.

## 5. Strategi Replikasi Data

**Strategi yang Dipilih: Replikasi Asinkron**

| Kriteria | Sinkron | Asinkron (Dipilih) |
| :--- | :--- | :--- |
| Latensi Transaksi | Tinggi, harus menunggu semua replika | Rendah, transaksi commit tanpa menunggu replika |
| Ketersediaan | Rendah jika satu replika lambat | Tinggi, node utama tetap jalan |
| Konsistensi | Kuat (Strong) | Eventual, ada jeda sinkronisasi singkat |
| Cocok untuk | Sistem finansial kritis | Sistem transaksi PT Digital Nusantara |

Justifikasi: Replikasi asinkron dipilih karena prioritas sistem adalah ketersediaan dan kecepatan transaksi. Risiko keterlambatan sinkronisasi yang singkat dapat ditoleransi karena konsistensi akhir (eventual consistency) tetap dijaga melalui protokol 2PC untuk transaksi lintas-node dan melalui mekanisme recovery pada D4.

Dalam desain ini, Node 1 dan Node 2 berperan sebagai simpul primer untuk datanya masing-masing, dengan audit_log sebagai replika logis aktivitas yang dapat digunakan untuk rekonstruksi saat recovery.

## 6. Analisis Biaya Transmisi Kueri

Biaya transmisi dihitung dengan rumus:
Biaya = Jumlah Baris x Ukuran per Baris x Biaya per Byte

### 6.1 Contoh Perhitungan
Asumsi: 1 baris = 100 byte, biaya = 1 satuan / byte.

Skenario A - Kueri Tidak Teroptimasi (SELECT *):
10 baris x 100 byte = 1.000 byte

Skenario B - Kueri Teroptimasi (Hanya Atribut Perlu):
Jika hanya mengambil id, nama (60 byte):
10 baris x 60 byte = 600 byte

Penghematan: 1.000 - 600 = 400 byte (40%)

### 6.2 Strategi Optimasi
1. Kueri lokal diarahkan langsung ke node pemilik data (Node 1 untuk pelanggan, Node 2 untuk transaksi) tanpa broadcast.
2. Hanya kirim atribut yang dibutuhkan (projection) untuk mengurangi biaya transmisi.
3. Gunakan filter WHERE di sisi node sumber agar data yang dikirim hanya yang relevan.

## 7. Keamanan dan Transaksi Terdistribusi

### 7.1 Role-Based Access Control (RBAC)
Diterapkan pada kedua node:
| Role | Hak Akses | Contoh Pengguna |
| :--- | :--- | :--- |
| administrator | SELECT, INSERT, UPDATE, DELETE | admin_user |
| analis | SELECT pada data utama | analis_user |
| pelapor | SELECT pada data utama + audit_log | pelapor_user |

Pengujian menunjukkan analis dan pelapor ditolak saat mencoba UPDATE, sesuai prinsip least privilege.

### 7.2 Transaksi Terdistribusi 2PC dengan XA
Transaksi lintas-node menggunakan protokol XA dengan 2 fase:

Fase 1 - Prepare:
1. XA START 'trx-001'
2. XA END 'trx-001'
3. XA PREPARE 'trx-001' (dilakukan di Node 1 dan Node 2)

Fase 2 - Commit / Rollback:
4. Jika kedua node siap: XA COMMIT 'trx-001'
5. Jika salah satu node gagal: XA ROLLBACK 'trx-001' pada semua node

Koordinasi dilakukan dengan identitas transaksi yang sama (trx-001) pada kedua node untuk menjamin atomicity.

### 7.3 Audit Trail Terdistribusi
Setiap node memiliki tabel audit_log dengan atribut: id, transaction_id, node_name, db_user, action, table_name, record_id, phase, created_at.

Setiap fase XA dicatat pada kedua node, sehingga alur transaksi dapat diaudit secara terdistribusi meskipun salah satu node sempat gagal.

## 8. Kesimpulan

Desain sistem PT Digital Nusantara menggunakan 2 node MySQL dengan fragmentasi vertikal berbasis fungsi bisnis dan fragmentasi horizontal berbasis wilayah. Alokasi fragmen memisahkan pelanggan (Node 1) dan transaksi (Node 2) untuk optimasi kueri lokal.

Replikasi asinkron dipilih untuk menjaga ketersediaan dan latensi rendah, sementara konsistensi transaksi lintas-node dijamin oleh protokol 2PC/XA. Keamanan dijamin melalui RBAC dan audit trail terdistribusi.

Desain ini menjadi dasar implementasi pada D2 dan pengujian kegagalan pada D4.