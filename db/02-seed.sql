-- 02 Data contoh (Lab sesi 22)
-- Data simulasi saja: kode bertanda SIM, email example.com, password_hash berisi teks placeholder.
-- Minimal 3 baris per tabel. Satu data parent sengaja belum punya pasangan:
--   RKB-SIM-0003 sudah dibayar (dana ditahan) tetapi belum punya baris RKB_SHIPMENTS (dipakai laporan sesi 23).
-- Urutan insert: parent dulu. Id tidak ditulis manual; FK dicari lewat email / link_code.
-- Karena 01-ddl.sql membuat ulang tabel, user_id selalu 1..6 sesuai urutan di bawah (dipakai rkb_query_utama).
--
-- Ringkasan skenario (semua Maret 2026):
--   0001 COMPLETED        batik, sudah dicairkan ke penjual
--   0002 SHIPPED          HP bekas, menunggu konfirmasi pembeli (dipakai 06-transaksi.sql skenario A)
--   0003 PAID             kemeja, dana ditahan, penjual BELUM kirim (data tanpa pasangan, 06 skenario B)
--   0004 WAITING_PAYMENT  laptop, VA sudah terbit, belum dibayar
--   0005 CREATED          link sudah dibuat penjual, belum diklaim pembeli
--   0006 REFUNDED         headphone rusak, komplain diputus REFUND
--   0007 DISPUTED         tas, komplain masih OPEN
--   0008 EXPIRED          smartwatch, VA tidak dibayar sampai lewat batas
--   0009 COMPLETED        kamera, komplain diputus RELEASE ke penjual

-- 1. Pengguna (1 admin, 2 penjual, 3 pembeli)
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Admin Rekber SIM', 'admin.sim@example.com', '081100000001', 'HASH-SIMULASI-BUKAN-PASSWORD', 'ADMIN', NULL, 0, TIMESTAMP '2026-02-01 08:00:00');
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Toko Batik Sekar SIM', 'batik.sekar.sim@example.com', '081100000002', 'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER', 'SIM1900000002', 1, TIMESTAMP '2026-02-03 09:00:00');
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Rudi Gadget Bekas SIM', 'gadget.rudi.sim@example.com', '081100000003', 'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER', 'SIM1900000003', 0, TIMESTAMP '2026-02-05 10:00:00');
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Andi Pratama SIM', 'andi.sim@example.com', '081100000004', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', 'SIM1900000004', 0, TIMESTAMP '2026-02-10 11:00:00');
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Sari Wulandari SIM', 'sari.sim@example.com', '081100000005', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', 'SIM1900000005', 0, TIMESTAMP '2026-02-12 12:00:00');
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
VALUES ('Budi Santoso SIM', 'budi.sim@example.com', '081100000006', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', 'SIM1900000006', 0, TIMESTAMP '2026-02-15 13:00:00');

-- 2. Transaksi rekber. Aturan tenggat: bayar 24 jam setelah diklaim, kirim 3 hari setelah dibayar,
--    auto-release 7 hari setelah dikirim. total_amount = price + shipping_fee + service_fee.
INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0001',
  (SELECT user_id FROM rkb_app_users WHERE email = 'batik.sekar.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'andi.sim@example.com'),
  'Kain batik tulis motif parang', 'Kain batik tulis 2 x 1,15 m, pewarna alami', 'https://example.com/sim/item/0001.jpg',
  350000, 20000, 5000, 375000, 'COMPLETED',
  TIMESTAMP '2026-03-03 09:20:00', TIMESTAMP '2026-03-05 10:15:00', TIMESTAMP '2026-03-10 14:00:00',
  TIMESTAMP '2026-03-02 10:15:00', TIMESTAMP '2026-03-03 14:00:00', TIMESTAMP '2026-03-05 16:00:00',
  TIMESTAMP '2026-03-02 09:00:00', TIMESTAMP '2026-03-05 16:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0002',
  (SELECT user_id FROM rkb_app_users WHERE email = 'gadget.rudi.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'sari.sim@example.com'),
  'HP Android bekas 128 GB', 'Pemakaian 1 tahun, fullset, baterai 89%', 'https://example.com/sim/item/0002.jpg',
  2500000, 25000, 10000, 2535000, 'SHIPPED',
  TIMESTAMP '2026-03-05 08:20:00', TIMESTAMP '2026-03-07 09:30:00', TIMESTAMP '2026-03-12 11:00:00',
  TIMESTAMP '2026-03-04 09:30:00', TIMESTAMP '2026-03-05 11:00:00', NULL,
  TIMESTAMP '2026-03-04 08:00:00', TIMESTAMP '2026-03-05 11:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0003',
  (SELECT user_id FROM rkb_app_users WHERE email = 'batik.sekar.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi.sim@example.com'),
  'Kemeja batik pria lengan panjang', 'Ukuran L, katun primisima', 'https://example.com/sim/item/0003.jpg',
  200000, 15000, 5000, 220000, 'PAID',
  TIMESTAMP '2026-03-07 13:20:00', TIMESTAMP '2026-03-09 14:00:00', NULL,
  TIMESTAMP '2026-03-06 14:00:00', NULL, NULL,
  TIMESTAMP '2026-03-06 13:00:00', TIMESTAMP '2026-03-06 14:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0004',
  (SELECT user_id FROM rkb_app_users WHERE email = 'gadget.rudi.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'andi.sim@example.com'),
  'Laptop bekas 14 inci', 'RAM 16 GB, SSD 512 GB, ada lecet halus', 'https://example.com/sim/item/0004.jpg',
  7500000, 50000, 15000, 7565000, 'WAITING_PAYMENT',
  TIMESTAMP '2026-03-09 10:20:00', NULL, NULL,
  NULL, NULL, NULL,
  TIMESTAMP '2026-03-08 10:00:00', TIMESTAMP '2026-03-08 10:20:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0005',
  (SELECT user_id FROM rkb_app_users WHERE email = 'batik.sekar.sim@example.com'),
  NULL,
  'Selendang batik sutra', 'Selendang 2 m, motif kawung', 'https://example.com/sim/item/0005.jpg',
  150000, 15000, 5000, 170000, 'CREATED',
  NULL, NULL, NULL,
  NULL, NULL, NULL,
  TIMESTAMP '2026-03-09 15:00:00', TIMESTAMP '2026-03-09 15:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0006',
  (SELECT user_id FROM rkb_app_users WHERE email = 'gadget.rudi.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi.sim@example.com'),
  'Headphone bluetooth bekas', 'Noise cancelling, kotak masih ada', 'https://example.com/sim/item/0006.jpg',
  900000, 20000, 5000, 925000, 'REFUNDED',
  TIMESTAMP '2026-03-11 09:20:00', TIMESTAMP '2026-03-13 10:00:00', TIMESTAMP '2026-03-18 10:00:00',
  TIMESTAMP '2026-03-10 10:00:00', TIMESTAMP '2026-03-11 10:00:00', TIMESTAMP '2026-03-15 11:00:00',
  TIMESTAMP '2026-03-10 09:00:00', TIMESTAMP '2026-03-15 11:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0007',
  (SELECT user_id FROM rkb_app_users WHERE email = 'batik.sekar.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'sari.sim@example.com'),
  'Tas anyaman pandan', 'Tas jinjing 35 x 25 cm, warna natural', 'https://example.com/sim/item/0007.jpg',
  450000, 20000, 5000, 475000, 'DISPUTED',
  TIMESTAMP '2026-03-13 10:20:00', TIMESTAMP '2026-03-15 11:00:00', TIMESTAMP '2026-03-20 09:00:00',
  TIMESTAMP '2026-03-12 11:00:00', TIMESTAMP '2026-03-13 09:00:00', NULL,
  TIMESTAMP '2026-03-12 10:00:00', TIMESTAMP '2026-03-16 10:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0008',
  (SELECT user_id FROM rkb_app_users WHERE email = 'gadget.rudi.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'sari.sim@example.com'),
  'Smartwatch bekas', 'Strap ganti baru, layar mulus', 'https://example.com/sim/item/0008.jpg',
  1200000, 20000, 5000, 1225000, 'EXPIRED',
  TIMESTAMP '2026-03-15 10:20:00', NULL, NULL,
  NULL, NULL, TIMESTAMP '2026-03-15 10:20:00',
  TIMESTAMP '2026-03-14 10:00:00', TIMESTAMP '2026-03-15 10:20:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-SIM-0009',
  (SELECT user_id FROM rkb_app_users WHERE email = 'gadget.rudi.sim@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'andi.sim@example.com'),
  'Kamera mirrorless bekas', 'Body + lensa kit, shutter count 8.000', 'https://example.com/sim/item/0009.jpg',
  3200000, 30000, 10000, 3240000, 'COMPLETED',
  TIMESTAMP '2026-03-17 08:20:00', TIMESTAMP '2026-03-19 09:00:00', TIMESTAMP '2026-03-24 10:00:00',
  TIMESTAMP '2026-03-16 09:00:00', TIMESTAMP '2026-03-17 10:00:00', TIMESTAMP '2026-03-21 15:00:00',
  TIMESTAMP '2026-03-16 08:00:00', TIMESTAMP '2026-03-21 15:00:00');

-- 3. Pembayaran BNI Virtual Account (0005 belum punya VA karena link belum diklaim)
INSERT INTO rkb_payments (trx_id, va_number, amount, status, callback_ref, paid_at, created_at)
SELECT t.trx_id, p.va_number, t.total_amount, p.status,
       CASE WHEN p.status = 'PAID' THEN 'SIM-CB-' || SUBSTR(t.link_code, -4) END,
       CASE WHEN p.status = 'PAID' THEN t.paid_at END,
       t.created_at + INTERVAL '20' MINUTE
FROM (
  SELECT 'RKB-SIM-0001' AS link_code, 'SIM988000000001' AS va_number, 'PAID'    AS status FROM dual UNION ALL
  SELECT 'RKB-SIM-0002', 'SIM988000000002', 'PAID'    FROM dual UNION ALL
  SELECT 'RKB-SIM-0003', 'SIM988000000003', 'PAID'    FROM dual UNION ALL
  SELECT 'RKB-SIM-0004', 'SIM988000000004', 'WAITING' FROM dual UNION ALL
  SELECT 'RKB-SIM-0006', 'SIM988000000006', 'PAID'    FROM dual UNION ALL
  SELECT 'RKB-SIM-0007', 'SIM988000000007', 'PAID'    FROM dual UNION ALL
  SELECT 'RKB-SIM-0008', 'SIM988000000008', 'EXPIRED' FROM dual UNION ALL
  SELECT 'RKB-SIM-0009', 'SIM988000000009', 'PAID'    FROM dual
) p
JOIN rkb_transactions t ON t.link_code = p.link_code;

-- 4. Pengiriman (0003 sengaja belum ada)
INSERT INTO rkb_shipments (trx_id, courier, tracking_no, shipped_at)
SELECT t.trx_id, s.courier, s.tracking_no, t.shipped_at
FROM (
  SELECT 'RKB-SIM-0001' AS link_code, 'JNE' AS courier, 'SIMJNE0001' AS tracking_no FROM dual UNION ALL
  SELECT 'RKB-SIM-0002', 'SICEPAT',  'SIMSCP0002' FROM dual UNION ALL
  SELECT 'RKB-SIM-0006', 'JNT',      'SIMJNT0006' FROM dual UNION ALL
  SELECT 'RKB-SIM-0007', 'POS',      'SIMPOS0007' FROM dual UNION ALL
  SELECT 'RKB-SIM-0009', 'ANTERAJA', 'SIMATR0009' FROM dual
) s
JOIN rkb_transactions t ON t.link_code = s.link_code;

-- 5. Komplain (sebelum ledger/disbursement karena putusannya menentukan arah dana)
INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, resolution, resolved_by, admin_note, created_at, resolved_at)
SELECT trx_id, buyer_id, 'DAMAGED',
       'Headphone diterima dengan earcup kiri pecah dan tidak mau menyala.',
       'RESOLVED', 'REFUND', (SELECT user_id FROM rkb_app_users WHERE email = 'admin.sim@example.com'),
       'Foto unboxing pembeli menunjukkan kerusakan sejak paket dibuka. Dana dikembalikan.',
       TIMESTAMP '2026-03-13 09:00:00', TIMESTAMP '2026-03-15 11:00:00'
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0006';

INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, created_at)
SELECT trx_id, buyer_id, 'NOT_AS_DESCRIBED',
       'Warna tas jauh lebih gelap dari foto di link pembayaran.',
       'OPEN', TIMESTAMP '2026-03-16 10:00:00'
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0007';

INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, resolution, resolved_by, admin_note, created_at, resolved_at)
SELECT trx_id, buyer_id, 'NOT_AS_DESCRIBED',
       'Shutter count kamera lebih tinggi dari yang tertulis.',
       'RESOLVED', 'RELEASE', (SELECT user_id FROM rkb_app_users WHERE email = 'admin.sim@example.com'),
       'Foto penjual sebelum kirim menunjukkan shutter count sesuai deskripsi. Dana dilepas ke penjual.',
       TIMESTAMP '2026-03-19 12:00:00', TIMESTAMP '2026-03-21 15:00:00'
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0009';

-- 6. Bukti komplain dari pembeli dan penjual
INSERT INTO rkb_dispute_evidence (dispute_id, uploaded_by, file_url, note, created_at)
SELECT d.dispute_id,
       CASE e.uploader WHEN 'BUYER' THEN t.buyer_id ELSE t.seller_id END,
       e.file_url, e.note, d.created_at + NUMTODSINTERVAL(e.menit, 'MINUTE')
FROM (
  SELECT 'RKB-SIM-0006' AS link_code, 'BUYER' AS uploader, 'https://example.com/sim/evidence/0006-unboxing.mp4' AS file_url,
         'Video unboxing, earcup kiri pecah' AS note, 5 AS menit FROM dual UNION ALL
  SELECT 'RKB-SIM-0006', 'SELLER', 'https://example.com/sim/evidence/0006-packing.jpg', 'Foto packing sebelum dikirim', 180 FROM dual UNION ALL
  SELECT 'RKB-SIM-0007', 'BUYER',  'https://example.com/sim/evidence/0007-warna.jpg',   'Perbandingan warna dengan foto link', 10 FROM dual UNION ALL
  SELECT 'RKB-SIM-0009', 'BUYER',  'https://example.com/sim/evidence/0009-shutter.jpg', 'Tangkapan layar shutter count', 15 FROM dual UNION ALL
  SELECT 'RKB-SIM-0009', 'SELLER', 'https://example.com/sim/evidence/0009-sebelum-kirim.jpg', 'Shutter count sebelum dikirim', 240 FROM dual
) e
JOIN rkb_transactions t ON t.link_code = e.link_code
JOIN rkb_disputes d ON d.trx_id = t.trx_id;

-- 7. Ledger escrow: HOLD saat dibayar, lalu FEE + RELEASE (ke penjual) atau REFUND penuh (ke pembeli)
INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
SELECT trx_id, 'HOLD', total_amount, total_amount, paid_at
FROM rkb_transactions
WHERE link_code LIKE 'RKB-SIM-%' AND paid_at IS NOT NULL;

INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
SELECT trx_id, 'FEE', service_fee, total_amount - service_fee, closed_at
FROM rkb_transactions
WHERE link_code LIKE 'RKB-SIM-%' AND status = 'COMPLETED';

INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
SELECT trx_id, 'RELEASE', price + shipping_fee, 0, closed_at + INTERVAL '1' SECOND
FROM rkb_transactions
WHERE link_code LIKE 'RKB-SIM-%' AND status = 'COMPLETED';

INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
SELECT trx_id, 'REFUND', total_amount, 0, closed_at
FROM rkb_transactions
WHERE link_code LIKE 'RKB-SIM-%' AND status = 'REFUNDED';

-- 8. Pencairan dana ke rekening BNI (jumlah sama dengan RELEASE / REFUND di ledger)
INSERT INTO rkb_disbursements (trx_id, recipient_id, type, amount, dest_account_no, status, disbursed_at)
SELECT t.trx_id, u.user_id,
       CASE t.status WHEN 'COMPLETED' THEN 'PAYOUT' ELSE 'REFUND' END,
       CASE t.status WHEN 'COMPLETED' THEN t.price + t.shipping_fee ELSE t.total_amount END,
       u.bni_account_no, 'SUCCESS', t.closed_at + INTERVAL '5' MINUTE
FROM rkb_transactions t
JOIN rkb_app_users u ON u.user_id = CASE t.status WHEN 'COMPLETED' THEN t.seller_id ELSE t.buyer_id END
WHERE t.link_code LIKE 'RKB-SIM-%' AND t.status IN ('COMPLETED', 'REFUNDED');

-- 9. Audit log status, diturunkan dari timestamp transaksi dan komplain
-- a. Link dibuat penjual
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, seller_id, 'SELLER', NULL, 'CREATED', 'Penjual membuat link rekber', created_at
FROM rkb_transactions WHERE link_code LIKE 'RKB-SIM-%';

-- b. Link diklaim pembeli, VA diterbitkan
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, buyer_id, 'BUYER', 'CREATED', 'WAITING_PAYMENT', 'Pembeli klaim link, VA BNI diterbitkan', created_at + INTERVAL '20' MINUTE
FROM rkb_transactions WHERE link_code LIKE 'RKB-SIM-%' AND buyer_id IS NOT NULL;

-- c. Callback BNI VA: dana masuk escrow
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, NULL, 'SYSTEM', 'WAITING_PAYMENT', 'PAID', 'Callback BNI VA diterima, dana ditahan', paid_at
FROM rkb_transactions WHERE link_code LIKE 'RKB-SIM-%' AND paid_at IS NOT NULL;

-- d. Penjual input resi
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, seller_id, 'SELLER', 'PAID', 'SHIPPED', 'Penjual input nomor resi', shipped_at
FROM rkb_transactions WHERE link_code LIKE 'RKB-SIM-%' AND shipped_at IS NOT NULL;

-- e. Pembeli membuka komplain
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, opened_by, 'BUYER', 'SHIPPED', 'DISPUTED', 'Pembeli membuka komplain', created_at
FROM rkb_disputes;

-- f. Admin memutus komplain
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, resolved_by, 'ADMIN', 'DISPUTED',
       CASE resolution WHEN 'RELEASE' THEN 'COMPLETED' ELSE 'REFUNDED' END,
       'Admin memutus komplain: ' || resolution, resolved_at
FROM rkb_disputes WHERE status = 'RESOLVED';

-- g. Penutupan tanpa komplain
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, buyer_id, 'BUYER', 'SHIPPED', 'COMPLETED', 'Pembeli konfirmasi barang diterima', closed_at
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0001';

INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT trx_id, NULL, 'SYSTEM', 'WAITING_PAYMENT', 'EXPIRED', 'VA tidak dibayar sampai batas waktu', closed_at
FROM rkb_transactions WHERE link_code = 'RKB-SIM-0008';

COMMIT;
