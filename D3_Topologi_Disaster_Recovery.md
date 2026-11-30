# D3 – Topologi dan Disaster Recovery
**Mata Kuliah:** Sistem Basis Data Terdistribusi
**Proyek:** Perancangan dan Implementasi Basis Data Terdistribusi yang Aman dan Tangguh
**Repository:** https://github.com/selfiana67/implementasi-2pc-database
**Deliverable:** D3 (Sub-CPMK 4.2, 4.1) - Bobot 25

## 1. Topologi Jaringan yang Digunakan

Topologi ini melanjutkan D1 (Desain) dan D2 (Implementasi) tanpa mengubah konfigurasi yang sudah di-commit.

### 1.1 Komponen

| Komponen | Detail | Peran |
| :--- | :--- | :--- |
| Client / Aplikasi | MySQL Client / Aplikasi Pengujian | Mengirim transaksi lintas simpul |
| Node 1 - Coordinator | `database_node1`, `mysql:8.4`, `3307:3306`, DB `pelanggan` | Coordinator 2PC + Simpan data pelanggan |
| Node 2 - Participant | `database_node2`, `mysql:8.4`, `3308:3306`, DB `transaksi` | Participant 2PC + Simpan data transaksi |
| Jaringan | Docker Bridge Network (default dari docker-compose) | Menghubungkan Client - Node1 - Node2 |

### 1.2 Diagram Topologi
