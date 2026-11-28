-- ==================================
-- IMPLEMENTASI TWO PHASE COMMIT
-- ==================================

-- NODE 1: DATABASE PELANGGAN
USE pelanggan;

CREATE TABLE IF NOT EXISTS data_pelanggan (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100),
    alamat VARCHAR(150),
    no_hp VARCHAR(15)
);

-- NODE 2: DATABASE TRANSAKSI
USE transaksi;

CREATE TABLE IF NOT EXISTS data_transaksi (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan INT,
    total DECIMAL(10,2),
    status VARCHAR(30)
);

-- AUDIT TRAIL
CREATE TABLE IF NOT EXISTS audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    global_transaction_id VARCHAR(100),
    node_name VARCHAR(50),
    db_user VARCHAR(100),
    action VARCHAR(50),
    table_name VARCHAR(100),
    record_id INT,
    phase VARCHAR(30),
    details TEXT,
    event_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);