-- 03 Test invalid input (Lab sesi 22)
-- Setiap perintah di bawah HARUS ditolak database. Kode ORA dan nama constraint ditulis di komentar.
-- Tidak dipanggil 00-run-all.sql. Jalankan terpisah dengan F5 setelah 00-run-all.sql.

-- 1. Harga barang maksimal Rp50 juta. Expected: ORA-02290 (CK_RKB_TRANSACTIONS_PRICE)
UPDATE rkb_transactions
SET price = 60000000, total_amount = 60000000 + shipping_fee + service_fee
WHERE link_code = 'RKB-0005';

-- 2. Total harus = harga + ongkir + biaya layanan. Expected: ORA-02290 (CK_RKB_TRANSACTIONS_TOTAL)
UPDATE rkb_transactions
SET total_amount = total_amount - 1000
WHERE link_code = 'RKB-0004';

-- 3. Satu email hanya untuk satu akun. Expected: ORA-00001 (UQ_RKB_APP_USERS_EMAIL)
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role)
VALUES ('Budi Palsu', 'budi@example.com', '081299999999', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER');

-- 4. Role hanya BUYER / SELLER / ADMIN. Expected: ORA-02290 (CK_RKB_APP_USERS_ROLE)
UPDATE rkb_app_users SET role = 'SUPERADMIN' WHERE email = 'fajar@example.com';

-- 5. Penjual tidak boleh membeli barangnya sendiri. Expected: ORA-02290 (CK_RKB_TRANSACTIONS_BUYER)
UPDATE rkb_transactions SET buyer_id = seller_id WHERE link_code = 'RKB-0005';

-- 6. Satu transaksi hanya punya satu resi pengiriman. Expected: ORA-00001 (UQ_RKB_SHIPMENTS_TRX)
INSERT INTO rkb_shipments (trx_id, courier, tracking_no)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0001'), 'JNE', 'RESI-9999');

-- 7. Sengketa RESOLVED wajib punya keputusan. Expected: ORA-02290 (CK_RKB_DISPUTES_RESOLVED)
UPDATE rkb_disputes SET status = 'RESOLVED'
WHERE trx_id = (SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0002');

-- 8. Pembayaran harus menunjuk transaksi yang ada. Expected: ORA-02291 (FK_RKB_PAYMENTS_TRX)
INSERT INTO rkb_payments (trx_id, va_number, amount)
VALUES (999999, '9889999999999999', 100000);

-- 9. Transaksi yang sudah punya riwayat status tidak boleh dihapus. Expected: ORA-02292 (FK_RKB_AUDIT_LOGS_TRX)
DELETE FROM rkb_transactions WHERE link_code = 'RKB-0005';

ROLLBACK;
