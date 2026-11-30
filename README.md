# 🚀 IMPLEMENTASI TWO-PHASE COMMIT (2PC)

### Distributed Database Transaction System

Implementasi protokol **Two-Phase Commit (2PC)** pada dua simpul basis data menggunakan MySQL dan Docker.

---

## 📌 Deskripsi Proyek

Proyek ini merupakan simulasi transaksi terdistribusi yang melibatkan dua node database untuk menjaga konsistensi transaksi.

## 🛠️ Teknologi

- MySQL 8.4
- Docker Compose
- SQL
- XA Transaction
- Role-Based Access Control (RBAC)

## ✨ Fitur Utama

- Two-Phase Commit (Prepare dan Commit)
- Distributed Audit Trail
- Role-Based Access Control
- Dua simpul database MySQL

## Struktur Folder
implementasi-2pc-database/
├── README.md
├── D1_Desain.md
├── D2_Implementasi.md
├── D3_Topologi_Disaster_Recovery.md
├── D4_Pengujian.md
├── docker-compose.yml
├── laporan/
│   └── Laporan_Tugas_2PC.pdf
├── database/
│   ├── customer_schema.sql
│   ├── product_schema.sql
│   └── ...
├── images/
│   └── ERD.png
└── rbac/
    └── roles.sql