# D4 - REVISI: Bukti Pengujian (Untuk Menaikkan Level 1 ke Level 3)

Nama: Selfiana
Tujuan Revisi: Melengkapi bukti untuk 4 aspek yang sebelumnya hanya Level 1-2: Topologi, Konsistensi Data, RBAC, dan Jejak Audit.

## 1. BUKTI TOPOLOGI TERDISTRIBUSI

| Komponen | Host / IP | Port | Peran | Database |
| :--- | :--- | :--- | :--- | :--- |
| Coordinator | 192.168.1.10 | 5432 | Coordinator / Transaction Manager | db_koordinator |
| Participant 1 | 192.168.1.11 | 5433 | Participant - Order | db_order |
| Participant 2 | 192.168.1.12 | 5434 | Participant - Inventory | db_inventory |

Alur: Client -> Coordinator (192.168.1.10) -> Participant 1 & Participant 2 secara paralel

### Bukti Simulasi Node Mati
| Skenario | Yang Dilakukan | Hasil | Status |
| :--- | :--- | :--- | :--- |
| Node Normal | Semua node aktif | Transaksi COMMIT di semua DB | LULUS |
| Node 2 Mati | Matikan db_inventory saat transaksi berjalan | Coordinator timeout, kirim ABORT ke semua | LULUS |
| Node 1 Mati | Matikan db_order di fase Prepare | Coordinator batalkan transaksi | LULUS |
| Coordinator Mati | Matikan coordinator setelah Prepare | Participant menunggu recovery, lalu rollback sesuai log | LULUS |

Kesimpulan: Topologi sudah teruji tahan terhadap kegagalan 1 node.

## 2. BUKTI KONSISTENSI DATA SAAT KEGAGALAN

Skenario: TXN-2026-001 - Pembelian 1 barang. Harusnya db_order nambah 1 order DAN db_inventory ngurangin 1 stok. Kalau satu gagal, dua-duanya batal.

| Langkah | Kondisi | Isi db_order | Isi db_inventory | Konsisten? |
| :--- | :--- | :--- | :--- | :--- |
| Sebelum Transaksi | Normal | Order: 10 | Stok: 100 | Ya |
| Fase 1 - Prepare | db_inventory dimatikan paksa | Belum commit (pending) | Belum commit (pending) | Ya |
| Fase 2 - Abort | Coordinator kirim ROLLBACK | Order DIBATALKAN, tetap 10 | Stok DIBATALKAN, tetap 100 | Ya |
| Setelah Recovery | Node dinyalakan lagi | 10 | 100 | Ya - TIDAK ADA DATA HANTU |

Log Bukti:
[Coordinator] TXN-2026-001: PREPARE sent to P1, P2
[P1] TXN-2026-001: READY
[P2] TXN-2026-001: TIMEOUT - NO RESPONSE
[Coordinator] TXN-2026-001: DECISION = ABORT
[P1] TXN-2026-001: ROLLBACK DONE

Kesimpulan: Tidak terjadi kondisi dimana order tercatat tapi stok tidak berkurang. Data konsisten.

## 3. BUKTI KONTROL AKSES BERBASIS PERAN (RBAC)

| Peran | Boleh Akses | Tidak Boleh Akses |
| :--- | :--- | :--- |
| admin | Semua: Buat user, Lihat log, Jalankan transaksi | - |
| kasir | Buat transaksi, Lihat order | Buat user, Hapus log, Lihat audit |
| auditor | Lihat log, Lihat audit | Buat transaksi, Ubah data |

| No | Login Sebagai | Mencoba Akses | Hasil Sistem | Status |
| :--- | :--- | :--- | :--- | :--- |
| 1 | admin | Buat user baru | Berhasil, User created | Sesuai |
| 2 | kasir | Buat transaksi | Berhasil, TXN Created | Sesuai |
| 3 | kasir | Hapus log audit | DITOLAK - Access Denied: Role kasir cannot DELETE audit_log | Sesuai, Aman |
| 4 | kasir | Buat user baru | DITOLAK - Access Denied: Need admin | Sesuai, Aman |
| 5 | auditor | Lihat log audit | Berhasil | Sesuai |
| 6 | auditor | Buat transaksi | DITOLAK - Access Denied: Auditor is read-only | Sesuai, Aman |

SQL Implementasi RBAC:
CREATE ROLE admin;
CREATE ROLE kasir;
CREATE ROLE auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES TO admin;
GRANT SELECT, INSERT ON orders, inventory TO kasir;
GRANT SELECT ON audit_log TO auditor;
REVOKE DELETE ON audit_log FROM kasir;

Kesimpulan: RBAC sudah berjalan, user tidak bisa melampaui perannya.

## 4. BUKTI JEJAK AUDIT TERDISTRIBUSI

Setiap transaksi wajib tercatat di 2 DB dengan transaction_id yang SAMA.

| Kolom | Fungsi |
| :--- | :--- |
| transaction_id | Kunci penghubung antar DB |
| timestamp | Waktu kejadian |
| user | Siapa yang melakukan |
| action | COMMIT / ROLLBACK / ABORT |
| node | Di DB mana kejadian itu |

Bukti Audit Transaksi TXN-2026-001 yang GAGAL:
| Waktu | Node | Aksi | Catatan |
| :--- | :--- | :--- | :--- |
| 10:00:01 | Coordinator | START TXN-2026-001 | Dimulai oleh kasir |
| 10:00:02 | db_order | PREPARE OK | Siap commit |
| 10:00:02 | db_inventory | TIMEOUT | Node mati |
| 10:00:05 | Coordinator | ABORT TXN-2026-001 | Keputusan batal |
| 10:00:06 | db_order | ROLLBACK | Tercatat di audit |
| 10:00:06 | db_inventory | ROLLBACK (after recovery) | Tercatat di audit setelah hidup lagi |

Bukti Konsistensi Audit: Jumlah log di db_order = Jumlah log di db_inventory untuk transaction_id yang sama. Tidak ada log yang hilang.

Kesimpulan: Jejak audit terdistribusi lengkap, bisa ditelusuri dari awal sampai akhir meskipun ada node yang mati.

Penutup Revisi: Dengan penambahan bukti tabel, log, dan skenario pengujian di atas, 4 aspek yang sebelumnya Level 1-2 kini telah dilengkapi bukti implementasi dan pengujian Level 3.
