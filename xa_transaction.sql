
-- =====================================
-- TWO PHASE COMMIT (2PC)
-- GLOBAL TRANSACTION ID
-- =====================================

-- NODE 1: DATABASE PELANGGAN
USE pelanggan;

XA START 'transaksi_001';

INSERT INTO data_pelanggan (nama, alamat, no_hp)
VALUES ('Dewi', 'Jakarta', '081234567899');

XA END 'transaksi_001';

XA PREPARE 'transaksi_001';


-- NODE 2: DATABASE TRANSAKSI
USE transaksi;

XA START 'transaksi_001';

UPDATE data_transaksi
SET status = 'DIPROSES'
WHERE id = 1;

XA END 'transaksi_001';

XA PREPARE 'transaksi_001';


-- COORDINATOR: KEPUTUSAN COMMIT
-- Jalankan setelah kedua node berhasil PREPARE.

-- NODE 1
USE pelanggan;
XA COMMIT 'transaksi_001';

-- NODE 2
USE transaksi;
XA COMMIT 'transaksi_001';
