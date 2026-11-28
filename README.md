# Implementasi Two-Phase Commit (2PC)

## Deskripsi
Proyek ini merupakan implementasi protokol
Two-Phase Commit pada dua simpul basis data
MySQL menggunakan Docker.

## Teknologi
- MySQL 8.4
- Docker
- Visual Studio Code
- SQL XA Transaction

## Arsitektur Database
- Node 1: Database pelanggan
- Node 2: Database transaksi

## Implementasi
1. Pembuatan database dan tabel
2. Two-Phase Commit (XA START, END, PREPARE, COMMIT)
3. Distributed Audit Trail
4. Role-Based Access Control (RBAC)

## Hak Akses
- Administrator
- Analis
- Pelapor

## File Proyek
- docker-compose.yml
- implementasi_2pc.sql
- xa_transaction.sql
- rbac.sql