-- 03 Test invalid input (Lab sesi 22)
-- Setiap perintah di bawah HARUS ditolak database. Kode ORA dan nama constraint yang seharusnya muncul ada di komentar.
-- Tidak dipanggil 00-run-all.sql. Jalankan terpisah dengan F5 setelah 00-run-all.sql.

-- 1. Nilai barang rekber maksimal Rp50 juta. Expected: ORA-02290 (ck_rkb_transactions_price)
UPDATE rkb_transactions
SET price = 60000000, total_amount = 60000000 + shipping_fee + service_fee
WHERE link_code = 'RKB-SIM-0005';

-- 2. Total harus = harga + ongkir + biaya layanan (mencegah tagihan VA dimanipulasi). Expected: ORA-02290 (ck_rkb_transactions_total)
UPDATE rkb_transactions SET total_amount = 100000 WHERE link_code = 'RKB-SIM-0005';

-- 3. Satu email hanya untuk satu akun. Expected: ORA-00001 (uq_rkb_app_users_email)
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no)
VALUES ('Akun Ganda SIM', 'andi.sim@example.com', '081199999999', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', 'SIM1999999999');

-- 4. Role hanya BUYER / SELLER / ADMIN. Expected: ORA-02290 (ck_rkb_app_users_role)
UPDATE rkb_app_users SET role = 'SUPERADMIN' WHERE email = 'andi.sim@example.com';

-- 5. Pembayaran PAID wajib punya waktu bayar (bukti callback BNI VA). Expected: ORA-02290 (ck_rkb_payments_paid_at)
UPDATE rkb_payments SET status = 'PAID' WHERE va_number = 'SIM988000000004';

-- 6. Dana satu transaksi hanya dicairkan sekali. Expected: ORA-00001 (uq_rkb_disbursements_trx)
INSERT INTO rkb_disbursements (trx_id, recipient_id, type, amount, dest_account_no, status, disbursed_at)
SELECT t.trx_id, t.seller_id, 'PAYOUT', t.price + t.shipping_fee, 'SIM1900000002', 'SUCCESS', SYSTIMESTAMP
FROM rkb_transactions t WHERE t.link_code = 'RKB-SIM-0001';

-- 7. Penjual yang masih punya transaksi dan riwayat tidak boleh dihapus. Expected: ORA-02292 (fk_rkb_audit_logs_actor)
--    Oracle melaporkan FK child pertama yang ditemukan; penjual ini juga masih dirujuk fk_rkb_transactions_seller.
DELETE FROM rkb_app_users WHERE email = 'batik.sekar.sim@example.com';

-- 8. Pembayaran harus menunjuk transaksi yang ada. Expected: ORA-02291 (fk_rkb_payments_trx)
INSERT INTO rkb_payments (trx_id, va_number, amount) VALUES (999999, 'SIM988000099992', 10000);

-- 9. Komplain RESOLVED wajib punya putusan (RELEASE / REFUND). Expected: ORA-02290 (ck_rkb_disputes_resolved)
UPDATE rkb_disputes SET status = 'RESOLVED'
WHERE trx_id = (SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-SIM-0007');

-- 10. Satu transaksi tidak boleh punya dua pembayaran PAID (dana masuk dobel). Expected: ORA-00001 (uq_rkb_payments_one_paid)
INSERT INTO rkb_payments (trx_id, va_number, amount, status, callback_ref, paid_at)
SELECT trx_id, 'SIM988000099991', total_amount, 'PAID', 'SIM-CB-DOBEL', SYSTIMESTAMP
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0001';

-- 11. Komplain RESOLVED wajib mencatat admin pemutus dan waktunya. Expected: ORA-02290 (ck_rkb_disputes_resolved)
UPDATE rkb_disputes SET status = 'RESOLVED', resolution = 'REFUND'
WHERE trx_id = (SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-SIM-0007');

ROLLBACK;
