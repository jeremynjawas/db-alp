-- 05 View laporan untuk dashboard dan backend (Lab sesi 23)
-- Nama view: rkb_lap_ringkasan, rkb_lap_tanpa_pasangan, rkb_cek_validasi, rkb_query_utama.
-- Data uji (link_code 'UJI-%', dari 04-test-data.sql) dibuang dari laporan dashboard.

-- 1. Ringkasan per penjual untuk dashboard admin: jumlah transaksi, yang selesai,
--    dana yang sedang ditahan escrow, dan nilai barang yang sudah selesai.
CREATE OR REPLACE VIEW rkb_lap_ringkasan AS
SELECT u.user_id,
       u.full_name AS penjual,
       COUNT(t.trx_id) AS jumlah_transaksi,
       SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END) AS transaksi_selesai,
       SUM(CASE WHEN t.status IN ('DISPUTED', 'REFUNDED') THEN 1 ELSE 0 END) AS transaksi_sengketa,
       SUM(CASE WHEN t.status IN ('PAID', 'SHIPPED', 'DISPUTED') THEN t.total_amount ELSE 0 END) AS dana_ditahan,
       SUM(CASE WHEN t.status = 'COMPLETED' THEN t.price ELSE 0 END) AS nilai_selesai
FROM rkb_app_users u
JOIN rkb_transactions t ON t.seller_id = u.user_id
WHERE t.link_code NOT LIKE 'UJI-%'
GROUP BY u.user_id, u.full_name;

-- 2. Penjual terdaftar yang belum pernah membuat link rekber (target follow-up / edukasi).
CREATE OR REPLACE VIEW rkb_lap_tanpa_pasangan AS
SELECT u.user_id, u.full_name, u.email, u.created_at
FROM rkb_app_users u
LEFT JOIN rkb_transactions t ON t.seller_id = u.user_id
WHERE u.role = 'SELLER'
  AND t.trx_id IS NULL;

-- 3. Validasi aturan bisnis lintas tabel (tidak bisa dijaga CHECK). Data sehat = 0 baris.
CREATE OR REPLACE VIEW rkb_cek_validasi AS
WITH saldo AS (
  SELECT trx_id,
         SUM(CASE WHEN entry_type = 'HOLD' THEN amount ELSE -amount END) AS saldo_escrow
  FROM rkb_escrow_ledger
  GROUP BY trx_id
)
-- 3a. Status sudah dibayar tapi tidak ada pembayaran PAID
SELECT 'SUDAH DIBAYAR TANPA PEMBAYARAN PAID' AS masalah, t.trx_id, t.link_code, t.status
FROM rkb_transactions t
WHERE t.status IN ('PAID', 'SHIPPED', 'DISPUTED', 'COMPLETED', 'REFUNDED')
  AND NOT EXISTS (SELECT 1 FROM rkb_payments p WHERE p.trx_id = t.trx_id AND p.status = 'PAID')
UNION ALL
-- 3b. Nominal pembayaran PAID berbeda dari total transaksi
SELECT 'NOMINAL VA BEDA DENGAN TOTAL', t.trx_id, t.link_code, t.status
FROM rkb_transactions t
JOIN rkb_payments p ON p.trx_id = t.trx_id AND p.status = 'PAID'
WHERE p.amount <> t.total_amount
UNION ALL
-- 3c. Status dikirim / selesai tapi belum ada resi
SELECT 'DIKIRIM TANPA RESI', t.trx_id, t.link_code, t.status
FROM rkb_transactions t
LEFT JOIN rkb_shipments s ON s.trx_id = t.trx_id
WHERE t.status IN ('SHIPPED', 'COMPLETED')
  AND s.shipment_id IS NULL
UNION ALL
-- 3d. Saldo escrow tidak cocok: masih berjalan harus = total, sudah ditutup harus = 0
SELECT 'SALDO ESCROW TIDAK COCOK', t.trx_id, t.link_code, t.status
FROM rkb_transactions t
LEFT JOIN saldo s ON s.trx_id = t.trx_id
WHERE (t.status IN ('PAID', 'SHIPPED', 'DISPUTED') AND NVL(s.saldo_escrow, 0) <> t.total_amount)
   OR (t.status IN ('COMPLETED', 'REFUNDED') AND NVL(s.saldo_escrow, -1) <> 0)
UNION ALL
-- 3e. Pencairan tidak sesuai: COMPLETED harus PAYOUT ke penjual (total - biaya layanan),
--     REFUNDED harus REFUND ke pembeli (total)
SELECT 'PENCAIRAN TIDAK SESUAI', t.trx_id, t.link_code, t.status
FROM rkb_transactions t
LEFT JOIN rkb_disbursements d ON d.trx_id = t.trx_id
WHERE (t.status = 'COMPLETED' AND (d.disbursement_id IS NULL OR d.type <> 'PAYOUT'
         OR d.recipient_id <> t.seller_id OR d.amount <> t.total_amount - t.service_fee))
   OR (t.status = 'REFUNDED' AND (d.disbursement_id IS NULL OR d.type <> 'REFUND'
         OR d.recipient_id <> t.buyer_id OR d.amount <> t.total_amount))
UNION ALL
-- 3f. Status sengketa tidak sejalan dengan status transaksi
SELECT 'STATUS SENGKETA TIDAK SEJALAN', t.trx_id, t.link_code, t.status
FROM rkb_transactions t
JOIN rkb_disputes dp ON dp.trx_id = t.trx_id
WHERE (dp.status = 'OPEN' AND t.status <> 'DISPUTED')
   OR (dp.resolution = 'RELEASE' AND t.status <> 'COMPLETED')
   OR (dp.resolution = 'REFUND' AND t.status <> 'REFUNDED');

-- 4. Query utama aplikasi: riwayat transaksi satu penjual dalam satu bulan (halaman "Transaksi Saya").
--    Nilai contoh: seller_id = 4 (Eko Prasetyo), Maret 2026.
CREATE OR REPLACE VIEW rkb_query_utama AS
SELECT t.trx_id, t.link_code, t.item_name, t.total_amount, t.status, t.created_at
FROM rkb_transactions t
WHERE t.seller_id = 4
  AND t.created_at >= TIMESTAMP '2026-03-01 00:00:00'
  AND t.created_at <  TIMESTAMP '2026-04-01 00:00:00';

-- Tampilkan hasilnya
SELECT * FROM rkb_lap_ringkasan ORDER BY user_id;
SELECT * FROM rkb_lap_tanpa_pasangan;
SELECT COUNT(*) AS baris_bermasalah FROM rkb_cek_validasi;
SELECT * FROM rkb_query_utama ORDER BY created_at;
