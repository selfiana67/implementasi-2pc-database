# D4 – LAPORAN PENGUJIAN DAN PEMULIHAN BENCANA
### PT Digital Nusantara

## 1. Tujuan Pengujian
Menguji ketahanan sistem terhadap kegagalan simpul dan jaringan, serta menjamin konsistensi data tidak hilang.

## 2. Uji 1: Kegagalan Simpul (Node Failure)
Perintah: docker stop database_node2
Hasil:
- docker ps hanya menampilkan node1
- Akses node2 gagal: Error response from daemon: container database_node2 is not running
Status: BERHASIL - Sistem mendeteksi kegagalan simpul.

## 3. Uji 2: Recovery / Pemulihan
Perintah: docker start database_node2
Hasil:
- docker ps menampilkan 2 node Up lagi (node1 Up 43 minutes, node2 Up 11 seconds)
- Cek data: SELECT * FROM data_transaksi;
- Data kembali utuh 3 baris: 150.000 DIPROSES, 250.000 PENDING, 300.000 PENDING
Status: BERHASIL - Tidak ada data yang hilang (Data Integrity Terjaga).

## 4. Uji 3: Kegagalan Jaringan (Network Disconnect)
Perintah: docker network disconnect db_network database_node2
Hasil: Node 2 tidak dapat dijangkau dari jaringan, transaksi lintas-node gagal dan dilakukan ROLLBACK untuk menjaga konsistensi.
Perintah pemulihan: docker network connect db_network database_node2
Status: BERHASIL - Sistem melakukan rollback saat jaringan terputus.

## 5. Evaluasi Konsistensi Data
Setelah recovery, data pada Node 2 sama persis seperti sebelum kegagalan. Hal ini membuktikan mekanisme 2PC dan audit_log berhasil menjaga atomicity dan durability.

## 6. Kesimpulan
Sistem mampu mendeteksi kegagalan simpul, melakukan recovery tanpa kehilangan data, dan menjaga konsistensi melalui rollback saat jaringan terputus. Sistem dinyatakan Tangguh dan memenuhi Sub-CPMK 2.2.