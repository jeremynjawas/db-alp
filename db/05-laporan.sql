-- 05 View laporan untuk dashboard dan backend (Lab sesi 23)
-- Nama view WAJIB persis: rkb_lap_ringkasan, rkb_lap_tanpa_pasangan, rkb_cek_validasi, rkb_query_utama.

-- 1. Laporan ringkasan untuk dashboard admin: kinerja per penjual (data SIM saja)
CREATE OR REPLACE VIEW rkb_lap_ringkasan AS
SELECT u.user_id,
       u.full_name                                                                   AS penjual,
       CASE u.is_merchant WHEN 1 THEN 'wondr Merchant' ELSE 'Perorangan' END         AS jenis_penjual,
       COUNT(t.trx_id)                                                               AS jumlah_transaksi,
       SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END)                       AS jumlah_selesai,
       COUNT(d.dispute_id)                                                           AS jumlah_komplain,
       SUM(CASE WHEN t.status = 'COMPLETED' THEN t.price ELSE 0 END)                 AS nilai_barang_selesai,
       SUM(CASE WHEN t.status IN ('PAID', 'SHIPPED', 'DISPUTED') THEN t.total_amount ELSE 0 END) AS dana_ditahan,
       SUM(CASE WHEN t.status = 'COMPLETED' THEN t.service_fee ELSE 0 END)           AS pendapatan_fee
FROM rkb_app_users u
JOIN rkb_transactions t ON t.seller_id = u.user_id
LEFT JOIN rkb_disputes d ON d.trx_id = t.trx_id
WHERE t.link_code NOT LIKE 'UJI-%'
GROUP BY u.user_id, u.full_name, u.is_merchant;

-- 2. Data tanpa pasangan: dana sudah ditahan (PAID) tetapi penjual belum input pengiriman
CREATE OR REPLACE VIEW rkb_lap_tanpa_pasangan AS
SELECT t.trx_id,
       t.link_code,
       t.item_name,
       pj.full_name       AS penjual,
       pb.full_name      AS pembeli,
       t.total_amount,
       t.paid_at,
       t.ship_deadline_at,
       CASE WHEN t.ship_deadline_at < SYSTIMESTAMP THEN 'LEWAT TENGGAT - SIAP REFUND' ELSE 'MASIH DALAM TENGGAT' END AS status_tenggat
FROM rkb_transactions t
JOIN rkb_app_users pj ON pj.user_id = t.seller_id
JOIN rkb_app_users pb ON pb.user_id = t.buyer_id
LEFT JOIN rkb_shipments s ON s.trx_id = t.trx_id
WHERE t.status = 'PAID'
  AND s.shipment_id IS NULL
  AND t.link_code NOT LIKE 'UJI-%';

-- 3. Validasi lintas tabel (aturan yang tidak bisa ditulis sebagai CHECK). Data sehat = 0 baris.
CREATE OR REPLACE VIEW rkb_cek_validasi AS
-- a. Penjual/pembeli di transaksi harus punya role yang sesuai
SELECT 'ROLE_TIDAK_SESUAI' AS aturan, t.trx_id, t.link_code,
       'seller role ' || s.role || ', buyer role ' || NVL(b.role, '-') AS keterangan
FROM rkb_transactions t
JOIN rkb_app_users s ON s.user_id = t.seller_id
LEFT JOIN rkb_app_users b ON b.user_id = t.buyer_id
WHERE s.role <> 'SELLER' OR b.role <> 'BUYER'
UNION ALL
-- b. Nominal VA yang dibayar harus sama dengan total transaksi
SELECT 'NOMINAL_VA_BEDA', t.trx_id, t.link_code,
       'VA ' || p.va_number || ' = ' || p.amount || ', total = ' || t.total_amount
FROM rkb_payments p
JOIN rkb_transactions t ON t.trx_id = p.trx_id
WHERE p.status = 'PAID' AND p.amount <> t.total_amount
UNION ALL
-- c. Transaksi yang sudah melewati tahap bayar harus punya pembayaran PAID
SELECT 'DIBAYAR_TANPA_VA_PAID', t.trx_id, t.link_code, 'status ' || t.status
FROM rkb_transactions t
WHERE t.status IN ('PAID', 'SHIPPED', 'DISPUTED', 'COMPLETED', 'REFUNDED')
  AND t.link_code NOT LIKE 'UJI-%'
  AND NOT EXISTS (SELECT 1 FROM rkb_payments p WHERE p.trx_id = t.trx_id AND p.status = 'PAID')
UNION ALL
-- d. Transaksi yang tercatat dikirim harus punya baris pengiriman (resi)
SELECT 'DIKIRIM_TANPA_RESI', t.trx_id, t.link_code, 'status ' || t.status
FROM rkb_transactions t
WHERE t.shipped_at IS NOT NULL
  AND t.link_code NOT LIKE 'UJI-%'
  AND NOT EXISTS (SELECT 1 FROM rkb_shipments s WHERE s.trx_id = t.trx_id)
UNION ALL
-- e. Saldo escrow: dana ditahan = total transaksi; transaksi selesai/refund saldonya 0
SELECT 'SALDO_ESCROW_SALAH', t.trx_id, t.link_code,
       'status ' || t.status || ', saldo ' || NVL(l.saldo, 0) || ', total ' || t.total_amount
FROM rkb_transactions t
LEFT JOIN (SELECT trx_id, SUM(CASE WHEN entry_type = 'HOLD' THEN amount ELSE -amount END) AS saldo
           FROM rkb_escrow_ledger GROUP BY trx_id) l ON l.trx_id = t.trx_id
WHERE t.link_code NOT LIKE 'UJI-%'
  AND ((t.status IN ('PAID', 'SHIPPED', 'DISPUTED') AND NVL(l.saldo, 0) <> t.total_amount)
    OR (t.status IN ('COMPLETED', 'REFUNDED') AND NVL(l.saldo, 0) <> 0)
    OR (t.status IN ('CREATED', 'WAITING_PAYMENT', 'EXPIRED') AND l.saldo IS NOT NULL))
UNION ALL
-- f. balance_after harus sama dengan saldo berjalan ledger
SELECT 'BALANCE_AFTER_SALAH', r.trx_id, NULL,
       'ledger ' || r.ledger_id || ': ' || r.balance_after || ' <> ' || r.saldo_berjalan
FROM (SELECT ledger_id, trx_id, balance_after,
             SUM(CASE WHEN entry_type = 'HOLD' THEN amount ELSE -amount END)
               OVER (PARTITION BY trx_id ORDER BY created_at, ledger_id) AS saldo_berjalan
      FROM rkb_escrow_ledger) r
WHERE r.balance_after <> r.saldo_berjalan
UNION ALL
-- g. PAYOUT hanya ke penjual, REFUND hanya ke pembeli
SELECT 'PENERIMA_DANA_SALAH', t.trx_id, t.link_code, d.type || ' ke user ' || d.recipient_id
FROM rkb_disbursements d
JOIN rkb_transactions t ON t.trx_id = d.trx_id
WHERE (d.type = 'PAYOUT' AND d.recipient_id <> t.seller_id)
   OR (d.type = 'REFUND' AND d.recipient_id <> t.buyer_id)
UNION ALL
-- h. Komplain hanya boleh diputus admin, dan hanya pembeli/penjual transaksi yang boleh membuka komplain
SELECT 'KOMPLAIN_AKTOR_SALAH', t.trx_id, t.link_code,
       'opened_by ' || dp.opened_by || ', resolved_by ' || NVL(TO_CHAR(dp.resolved_by), '-')
FROM rkb_disputes dp
JOIN rkb_transactions t ON t.trx_id = dp.trx_id
LEFT JOIN rkb_app_users a ON a.user_id = dp.resolved_by
WHERE dp.opened_by NOT IN (t.seller_id, t.buyer_id)
   OR (dp.resolved_by IS NOT NULL AND a.role <> 'ADMIN')
UNION ALL
-- i. Komplain OPEN berarti transaksi berstatus DISPUTED (dan sebaliknya)
SELECT 'STATUS_KOMPLAIN_TIDAK_SINKRON', t.trx_id, t.link_code,
       'transaksi ' || t.status || ', komplain ' || NVL(dp.status, '-')
FROM rkb_transactions t
LEFT JOIN rkb_disputes dp ON dp.trx_id = t.trx_id
WHERE (dp.status = 'OPEN' AND t.status <> 'DISPUTED')
   OR (t.status = 'DISPUTED' AND (dp.status IS NULL OR dp.status <> 'OPEN'));

-- 4. Query yang paling sering dipakai aplikasi: daftar transaksi milik satu penjual dalam satu bulan
--    (halaman "Transaksi Saya" di wondr untuk penjual). seller_id = 2 adalah Toko Batik Sekar SIM.
CREATE OR REPLACE VIEW rkb_query_utama AS
SELECT t.trx_id, t.link_code, t.item_name, t.total_amount, t.status, t.created_at
FROM rkb_transactions t
WHERE t.seller_id = 2
  AND t.created_at >= TIMESTAMP '2026-03-01 00:00:00'
  AND t.created_at <  TIMESTAMP '2026-04-01 00:00:00';

-- Tampilkan hasilnya
SELECT * FROM rkb_lap_ringkasan ORDER BY user_id;
SELECT * FROM rkb_lap_tanpa_pasangan;
SELECT COUNT(*) AS baris_bermasalah FROM rkb_cek_validasi;
SELECT * FROM rkb_query_utama ORDER BY created_at;
