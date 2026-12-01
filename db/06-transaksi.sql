-- 06 Proses bisnis sebagai transaksi (Lab sesi 23)
-- Tidak dipanggil 00-run-all.sql. Jalankan dengan F5 setelah 00-run-all.sql.

-- Skenario A: pembeli konfirmasi barang diterima (RKB-SIM-0002, SHIPPED -> COMPLETED) -> COMMIT
-- Satu proses = potong fee, lepas dana ke penjual, catat pencairan, catat audit, ubah status.
-- Setiap perintah difilter status = 'SHIPPED' sehingga file ini aman dijalankan ulang (kedua kali: 0 baris).

-- Sebelum
SELECT t.link_code, t.status, t.closed_at,
       (SELECT SUM(CASE WHEN entry_type = 'HOLD' THEN amount ELSE -amount END)
        FROM rkb_escrow_ledger l WHERE l.trx_id = t.trx_id) AS saldo_escrow,
       (SELECT COUNT(*) FROM rkb_disbursements d WHERE d.trx_id = t.trx_id) AS jumlah_pencairan
FROM rkb_transactions t WHERE t.link_code = 'RKB-SIM-0002';

INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after)
SELECT trx_id, 'FEE', service_fee, total_amount - service_fee
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0002' AND status = 'SHIPPED';

INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after)
SELECT trx_id, 'RELEASE', price + shipping_fee, 0
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0002' AND status = 'SHIPPED';

INSERT INTO rkb_disbursements (trx_id, recipient_id, type, amount, dest_account_no, status, disbursed_at)
SELECT t.trx_id, t.seller_id, 'PAYOUT', t.price + t.shipping_fee, u.bni_account_no, 'SUCCESS', SYSTIMESTAMP
FROM rkb_transactions t JOIN rkb_users u ON u.user_id = t.seller_id
WHERE t.link_code = 'RKB-SIM-0002' AND t.status = 'SHIPPED';

INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note)
SELECT trx_id, buyer_id, 'BUYER', 'SHIPPED', 'COMPLETED', 'Pembeli konfirmasi barang diterima'
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0002' AND status = 'SHIPPED';

UPDATE rkb_transactions
SET status = 'COMPLETED', closed_at = SYSTIMESTAMP, updated_at = SYSTIMESTAMP
WHERE link_code = 'RKB-SIM-0002' AND status = 'SHIPPED';

COMMIT;

-- Sesudah: status COMPLETED, saldo escrow 0, satu pencairan PAYOUT
SELECT t.link_code, t.status, t.closed_at,
       (SELECT SUM(CASE WHEN entry_type = 'HOLD' THEN amount ELSE -amount END)
        FROM rkb_escrow_ledger l WHERE l.trx_id = t.trx_id) AS saldo_escrow,
       (SELECT COUNT(*) FROM rkb_disbursements d WHERE d.trx_id = t.trx_id) AS jumlah_pencairan
FROM rkb_transactions t WHERE t.link_code = 'RKB-SIM-0002';


-- Skenario B: penjual kirim RKB-SIM-0003 tetapi memakai nomor resi yang sudah dipakai -> ROLLBACK
-- Perintah 1 (UPDATE status) berhasil, perintah 2 (INSERT resi) ditolak:
--   expected ORA-00001 unique constraint (uq_rkb_shipments_resi) violated
-- Tanpa ROLLBACK, transaksi akan berstatus SHIPPED tanpa resi (terdeteksi rkb_cek_validasi aturan DIKIRIM_TANPA_RESI).

UPDATE rkb_transactions
SET status = 'SHIPPED', shipped_at = SYSTIMESTAMP,
    auto_release_at = SYSTIMESTAMP + INTERVAL '7' DAY, updated_at = SYSTIMESTAMP
WHERE link_code = 'RKB-SIM-0003' AND status = 'PAID';

-- expected ORA-00001 (uq_rkb_shipments_resi): resi SIMJNE0001 sudah dipakai RKB-SIM-0001
-- (jangan taruh komentar sesudah ";" di baris yang sama: SQL*Plus/SQLcl tidak menjalankan perintahnya)
INSERT INTO rkb_shipments (trx_id, courier, tracking_no)
SELECT trx_id, 'JNE', 'SIMJNE0001'
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0003';

ROLLBACK;

-- Bukti data kembali: status tetap PAID, belum ada resi, validasi 0 baris
SELECT t.link_code, t.status, t.shipped_at,
       (SELECT COUNT(*) FROM rkb_shipments s WHERE s.trx_id = t.trx_id) AS jumlah_resi
FROM rkb_transactions t WHERE t.link_code = 'RKB-SIM-0003';
SELECT COUNT(*) AS baris_bermasalah FROM rkb_cek_validasi;
