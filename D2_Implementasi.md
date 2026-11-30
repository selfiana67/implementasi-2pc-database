# D2 – IMPLEMENTASI BASIS DATA TERDISTRIBUSI
### PT Digital Nusantara

## 1. Konfigurasi Sistem
Sistem menggunakan Docker Compose dengan 2 node MySQL 8.4.
- Node 1: database_node1, DB pelanggan, Port 3307
- Node 2: database_node2, DB transaksi, Port 3308
- Jaringan: db_network

Cara Menjalankan:
docker compose up -d
docker ps

## 2. Skema Database
Node 1 (pelanggan):
CREATE TABLE data_pelanggan (id INT PRIMARY KEY, nama VARCHAR(100), alamat VARCHAR(255), no_hp VARCHAR(20));
CREATE TABLE audit_log (id INT AUTO_INCREMENT PRIMARY KEY, transaction_id VARCHAR(50), node_name VARCHAR(20), db_user VARCHAR(50), action VARCHAR(20), table_name VARCHAR(50), record_id INT, phase VARCHAR(20), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);

Node 2 (transaksi):
CREATE TABLE data_transaksi (id INT PRIMARY KEY, pelanggan_id INT, jumlah DECIMAL(15,2), status VARCHAR(20));
CREATE TABLE audit_log (struktur sama dengan Node 1);

## 3. Implementasi 2PC dengan XA
Transaksi lintas-node menggunakan identitas yang sama: 'trx-001'

Node 1 & Node 2:
XA START 'trx-001';
INSERT / UPDATE data...
XA END 'trx-001';
XA PREPARE 'trx-001';

Jika kedua node PREPARE berhasil:
XA COMMIT 'trx-001';

Jika salah satu gagal:
XA ROLLBACK 'trx-001';

File implementasi: implementasi_2pc.sql, xa_transaction.sql

## 4. Role-Based Access Control (RBAC)
File: rbac.sql

- administrator (admin_user): SELECT, INSERT, UPDATE, DELETE
- analis (analis_user): SELECT saja
- pelapor (pelapor_user): SELECT pada data utama + audit_log

Pengujian: User analis dan pelapor ditolak saat menjalankan UPDATE (ERROR 1142: UPDATE command denied), membuktikan least privilege berjalan.

## 5. Jejak Audit Terdistribusi
Setiap fase XA dicatat di audit_log pada kedua node dengan transaction_id yang sama, sehingga transaksi dapat ditelusuri secara terdistribusi.