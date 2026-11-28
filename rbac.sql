-- =====================================
-- ROLE BASED ACCESS CONTROL (RBAC)
-- =====================================

-- NODE 1: DATABASE PELANGGAN
USE pelanggan;

CREATE USER IF NOT EXISTS 'administrator'@'%' IDENTIFIED BY 'Admin123!';
CREATE USER IF NOT EXISTS 'analis'@'%' IDENTIFIED BY 'Analis123!';
CREATE USER IF NOT EXISTS 'pelapor'@'%' IDENTIFIED BY 'Pelapor123!';

GRANT ALL PRIVILEGES ON pelanggan.data_pelanggan
TO 'administrator'@'%';

GRANT SELECT, INSERT ON pelanggan.audit_log
TO 'administrator'@'%';

GRANT SELECT ON pelanggan.data_pelanggan
TO 'analis'@'%';

GRANT SELECT ON pelanggan.data_pelanggan
TO 'pelapor'@'%';

GRANT SELECT ON pelanggan.audit_log
TO 'pelapor'@'%';


-- NODE 2: DATABASE TRANSAKSI
USE transaksi;

CREATE USER IF NOT EXISTS 'administrator'@'%' IDENTIFIED BY 'Admin123!';
CREATE USER IF NOT EXISTS 'analis'@'%' IDENTIFIED BY 'Analis123!';
CREATE USER IF NOT EXISTS 'pelapor'@'%' IDENTIFIED BY 'Pelapor123!';

GRANT ALL PRIVILEGES ON transaksi.data_transaksi
TO 'administrator'@'%';

GRANT SELECT, INSERT ON transaksi.audit_log
TO 'administrator'@'%';

GRANT SELECT ON transaksi.data_transaksi
TO 'analis'@'%';

GRANT SELECT ON transaksi.data_transaksi
TO 'pelapor'@'%';

GRANT SELECT ON transaksi.audit_log
TO 'pelapor'@'%';