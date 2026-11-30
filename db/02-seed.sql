-- 02 Data contoh (Lab sesi 22)
-- Data simulasi: email example.com, password_hash placeholder.
-- Cerita data (Maret 2026):
--   RKB-0001 COMPLETED  sengketa diputus RELEASE, dana cair ke penjual
--   RKB-0002 DISPUTED   sengketa masih OPEN
--   RKB-0003 REFUNDED   sengketa diputus REFUND, dana kembali ke pembeli
--   RKB-0004 PAID       menunggu penjual kirim
--   RKB-0005 CREATED    link belum dibuka pembeli -> belum punya pembayaran (data tanpa pasangan)
--   RKB-0006 EXPIRED    VA tidak dibayar sampai batas waktu
--   RKB-0007 COMPLETED  dana dilepas otomatis oleh SYSTEM (auto-release)
-- Penjual Gita Permata sengaja belum punya transaksi (data tanpa pasangan untuk laporan sesi 23).

-- 1. Pengguna
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Budi Santoso', 'budi@example.com', '081200000001', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', '1720000001', 0);
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Citra Lestari', 'citra@example.com', '081200000002', 'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER', '1720000002', 0);
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Dewi Anggraini', 'dewi@example.com', '081200000003', 'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER', '1720000003', 1);
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Eko Prasetyo', 'eko@example.com', '081200000004', 'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER', '1720000004', 0);
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Fajar Nugroho', 'fajar@example.com', '081200000005', 'HASH-SIMULASI-BUKAN-PASSWORD', 'ADMIN', NULL, 0);
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant)
VALUES ('Gita Permata', 'gita@example.com', '081200000006', 'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER', '1720000006', 0);

-- 2. Transaksi
INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0001',
  (SELECT user_id FROM rkb_app_users WHERE email = 'dewi@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi@example.com'),
  'Kamera Mirrorless', 'Bekas, mulus, lengkap dus', 'https://img.example.com/rekber/kamera.jpg',
  7500000, 25000, 5000, 7530000, 'COMPLETED',
  TIMESTAMP '2026-03-02 08:05:00', TIMESTAMP '2026-03-03 10:15:00', TIMESTAMP '2026-03-09 09:00:00',
  TIMESTAMP '2026-03-01 10:15:00', TIMESTAMP '2026-03-02 09:00:00', TIMESTAMP '2026-03-05 15:00:00',
  TIMESTAMP '2026-03-01 08:00:00', TIMESTAMP '2026-03-05 15:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0002',
  (SELECT user_id FROM rkb_app_users WHERE email = 'eko@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'citra@example.com'),
  'Sepatu Lari', 'Ukuran 42, baru', 'https://img.example.com/rekber/sepatu.jpg',
  850000, 15000, 2500, 867500, 'DISPUTED',
  TIMESTAMP '2026-03-04 09:10:00', TIMESTAMP '2026-03-05 13:00:00', TIMESTAMP '2026-03-11 08:00:00',
  TIMESTAMP '2026-03-03 13:00:00', TIMESTAMP '2026-03-04 08:00:00', NULL,
  TIMESTAMP '2026-03-03 09:00:00', TIMESTAMP '2026-03-10 19:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0003',
  (SELECT user_id FROM rkb_app_users WHERE email = 'dewi@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'citra@example.com'),
  'Jam Tangan', 'Jam analog, garansi resmi', 'https://img.example.com/rekber/jam.jpg',
  2000000, 20000, 5000, 2025000, 'REFUNDED',
  TIMESTAMP '2026-03-06 10:05:00', TIMESTAMP '2026-03-07 11:30:00', TIMESTAMP '2026-03-13 08:30:00',
  TIMESTAMP '2026-03-05 11:30:00', TIMESTAMP '2026-03-06 08:30:00', TIMESTAMP '2026-03-09 14:00:00',
  TIMESTAMP '2026-03-05 10:00:00', TIMESTAMP '2026-03-09 14:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0004',
  (SELECT user_id FROM rkb_app_users WHERE email = 'eko@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi@example.com'),
  'Smartphone', '128 GB, bekas 6 bulan', 'https://img.example.com/rekber/hp.jpg',
  4500000, 20000, 5000, 4525000, 'PAID',
  TIMESTAMP '2026-03-11 08:05:00', TIMESTAMP '2026-03-12 09:00:00', NULL,
  TIMESTAMP '2026-03-10 09:00:00', NULL, NULL,
  TIMESTAMP '2026-03-10 08:00:00', TIMESTAMP '2026-03-10 09:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0005',
  (SELECT user_id FROM rkb_app_users WHERE email = 'dewi@example.com'),
  NULL,
  'Laptop', 'RAM 16 GB, SSD 512 GB', 'https://img.example.com/rekber/laptop.jpg',
  12000000, 30000, 10000, 12040000, 'CREATED',
  NULL, NULL, NULL, NULL, NULL, NULL,
  TIMESTAMP '2026-03-12 14:00:00', TIMESTAMP '2026-03-12 14:00:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0006',
  (SELECT user_id FROM rkb_app_users WHERE email = 'eko@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'citra@example.com'),
  'Tas Selempang', 'Kulit sintetis, hitam', 'https://img.example.com/rekber/tas.jpg',
  300000, 10000, 2000, 312000, 'EXPIRED',
  TIMESTAMP '2026-03-15 10:05:00', NULL, NULL, NULL, NULL, TIMESTAMP '2026-03-15 10:05:00',
  TIMESTAMP '2026-03-14 10:00:00', TIMESTAMP '2026-03-15 10:05:00');

INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, item_description, item_photo_url,
  price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
VALUES ('RKB-0007',
  (SELECT user_id FROM rkb_app_users WHERE email = 'eko@example.com'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi@example.com'),
  'Buku Pemrograman', 'Edisi ke-3, segel', 'https://img.example.com/rekber/buku.jpg',
  150000, 10000, 1500, 161500, 'COMPLETED',
  TIMESTAMP '2026-03-16 08:05:00', TIMESTAMP '2026-03-17 09:00:00', TIMESTAMP '2026-03-22 16:00:00',
  TIMESTAMP '2026-03-15 09:00:00', TIMESTAMP '2026-03-15 16:00:00', TIMESTAMP '2026-03-22 16:00:00',
  TIMESTAMP '2026-03-15 08:00:00', TIMESTAMP '2026-03-22 16:00:00');

-- 3. Pembayaran BNI Virtual Account (RKB-0005 sengaja tidak punya)
INSERT INTO rkb_payments (trx_id, va_number, amount, status, callback_ref, paid_at, created_at)
SELECT t.trx_id, d.va_number, t.total_amount, d.status, d.callback_ref, d.paid_at, d.created_at
FROM (
  SELECT 'RKB-0001' AS link_code, '9880000000000001' AS va_number, 'PAID' AS status, 'CB-0001' AS callback_ref,
         TIMESTAMP '2026-03-01 10:15:00' AS paid_at, TIMESTAMP '2026-03-01 08:05:00' AS created_at FROM dual UNION ALL
  SELECT 'RKB-0002', '9880000000000002', 'PAID', 'CB-0002', TIMESTAMP '2026-03-03 13:00:00', TIMESTAMP '2026-03-03 09:10:00' FROM dual UNION ALL
  SELECT 'RKB-0003', '9880000000000003', 'PAID', 'CB-0003', TIMESTAMP '2026-03-05 11:30:00', TIMESTAMP '2026-03-05 10:05:00' FROM dual UNION ALL
  SELECT 'RKB-0004', '9880000000000004', 'PAID', 'CB-0004', TIMESTAMP '2026-03-10 09:00:00', TIMESTAMP '2026-03-10 08:05:00' FROM dual UNION ALL
  SELECT 'RKB-0006', '9880000000000006', 'EXPIRED', NULL, NULL, TIMESTAMP '2026-03-14 10:05:00' FROM dual UNION ALL
  SELECT 'RKB-0007', '9880000000000007', 'PAID', 'CB-0007', TIMESTAMP '2026-03-15 09:00:00', TIMESTAMP '2026-03-15 08:05:00' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code;

-- 4. Pengiriman
INSERT INTO rkb_shipments (trx_id, courier, tracking_no, shipped_at)
SELECT t.trx_id, d.courier, d.tracking_no, t.shipped_at
FROM (
  SELECT 'RKB-0001' AS link_code, 'JNE' AS courier, 'RESI-0001' AS tracking_no FROM dual UNION ALL
  SELECT 'RKB-0002', 'JNT', 'RESI-0002' FROM dual UNION ALL
  SELECT 'RKB-0003', 'SICEPAT', 'RESI-0003' FROM dual UNION ALL
  SELECT 'RKB-0007', 'POS', 'RESI-0007' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code;

-- 5. Buku besar escrow (HOLD = total_amount; saldo akhir transaksi selesai = 0)
INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
SELECT t.trx_id, d.entry_type, d.amount, d.balance_after, d.created_at
FROM (
  SELECT 'RKB-0001' AS link_code, 'HOLD' AS entry_type, 7530000 AS amount, 7530000 AS balance_after,
         TIMESTAMP '2026-03-01 10:15:00' AS created_at FROM dual UNION ALL
  SELECT 'RKB-0001', 'RELEASE', 7525000, 5000,    TIMESTAMP '2026-03-05 15:00:00' FROM dual UNION ALL
  SELECT 'RKB-0001', 'FEE',     5000,    0,       TIMESTAMP '2026-03-05 15:00:01' FROM dual UNION ALL
  SELECT 'RKB-0002', 'HOLD',    867500,  867500,  TIMESTAMP '2026-03-03 13:00:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'HOLD',    2025000, 2025000, TIMESTAMP '2026-03-05 11:30:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'REFUND',  2025000, 0,       TIMESTAMP '2026-03-09 14:00:00' FROM dual UNION ALL
  SELECT 'RKB-0004', 'HOLD',    4525000, 4525000, TIMESTAMP '2026-03-10 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'HOLD',    161500,  161500,  TIMESTAMP '2026-03-15 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'RELEASE', 160000,  1500,    TIMESTAMP '2026-03-22 16:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'FEE',     1500,    0,       TIMESTAMP '2026-03-22 16:00:01' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code;

-- 6. Pencairan dana (rekening tujuan diambil dari rekening BNI penerima)
INSERT INTO rkb_disbursements (trx_id, recipient_id, type, amount, dest_account_no, status, disbursed_at)
SELECT t.trx_id, u.user_id, d.type, d.amount, u.bni_account_no, 'SUCCESS', d.disbursed_at
FROM (
  SELECT 'RKB-0001' AS link_code, 'dewi@example.com' AS email, 'PAYOUT' AS type, 7525000 AS amount,
         TIMESTAMP '2026-03-05 15:05:00' AS disbursed_at FROM dual UNION ALL
  SELECT 'RKB-0003', 'citra@example.com', 'REFUND', 2025000, TIMESTAMP '2026-03-09 14:05:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'eko@example.com',   'PAYOUT', 160000,  TIMESTAMP '2026-03-22 16:05:00' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code
JOIN rkb_app_users u ON u.email = d.email;

-- 7. Sengketa
INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, resolution, resolved_by, admin_note, created_at, resolved_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0001'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'budi@example.com'),
  'NOT_AS_DESCRIBED', 'Ada goresan di lensa yang tidak disebut di deskripsi', 'RESOLVED', 'RELEASE',
  (SELECT user_id FROM rkb_app_users WHERE email = 'fajar@example.com'),
  'Goresan sudah terlihat di foto listing, dana diteruskan ke penjual',
  TIMESTAMP '2026-03-04 10:00:00', TIMESTAMP '2026-03-05 15:00:00');

INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, resolution, resolved_by, admin_note, created_at, resolved_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0002'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'citra@example.com'),
  'NOT_RECEIVED', 'Resi tidak bergerak sejak 6 hari', 'OPEN', NULL, NULL, NULL,
  TIMESTAMP '2026-03-10 19:00:00', NULL);

INSERT INTO rkb_disputes (trx_id, opened_by, reason, description, status, resolution, resolved_by, admin_note, created_at, resolved_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0003'),
  (SELECT user_id FROM rkb_app_users WHERE email = 'citra@example.com'),
  'DAMAGED', 'Kaca jam retak saat paket dibuka', 'RESOLVED', 'REFUND',
  (SELECT user_id FROM rkb_app_users WHERE email = 'fajar@example.com'),
  'Video unboxing valid, dana dikembalikan ke pembeli',
  TIMESTAMP '2026-03-08 09:00:00', TIMESTAMP '2026-03-09 14:00:00');

-- 8. Bukti sengketa
INSERT INTO rkb_dispute_evidence (dispute_id, uploaded_by, file_url, note, created_at)
SELECT dp.dispute_id, u.user_id, d.file_url, d.note, d.created_at
FROM (
  SELECT 'RKB-0001' AS link_code, 'budi@example.com' AS email, 'https://files.example.com/rekber/bukti-01.jpg' AS file_url,
         'Foto goresan lensa' AS note, TIMESTAMP '2026-03-04 10:05:00' AS created_at FROM dual UNION ALL
  SELECT 'RKB-0001', 'dewi@example.com',  'https://files.example.com/rekber/bukti-02.jpg', 'Foto listing awal', TIMESTAMP '2026-03-04 13:00:00' FROM dual UNION ALL
  SELECT 'RKB-0002', 'citra@example.com', 'https://files.example.com/rekber/bukti-03.png', 'Tangkapan layar status resi', TIMESTAMP '2026-03-10 19:05:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'citra@example.com', 'https://files.example.com/rekber/bukti-04.mp4', 'Video unboxing', TIMESTAMP '2026-03-08 09:05:00' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code
JOIN rkb_disputes dp ON dp.trx_id = t.trx_id
JOIN rkb_app_users u ON u.email = d.email;

-- 9. Audit log status (email NULL = SYSTEM)
INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
SELECT t.trx_id, u.user_id, d.actor_type, d.from_status, d.to_status, d.note, d.created_at
FROM (
  SELECT 'RKB-0001' AS link_code, CAST('dewi@example.com' AS VARCHAR2(100)) AS email, 'SELLER' AS actor_type,
         CAST(NULL AS VARCHAR2(20)) AS from_status, 'CREATED' AS to_status, 'Link rekber dibuat' AS note,
         TIMESTAMP '2026-03-01 08:00:00' AS created_at FROM dual UNION ALL
  SELECT 'RKB-0001', 'budi@example.com',  'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-01 08:05:00' FROM dual UNION ALL
  SELECT 'RKB-0001', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'PAID',            'Callback VA diterima',                TIMESTAMP '2026-03-01 10:15:00' FROM dual UNION ALL
  SELECT 'RKB-0001', 'dewi@example.com',  'SELLER', 'PAID',            'SHIPPED',         'Resi diinput',                        TIMESTAMP '2026-03-02 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0001', 'budi@example.com',  'BUYER',  'SHIPPED',         'DISPUTED',        'Sengketa dibuka',                     TIMESTAMP '2026-03-04 10:00:00' FROM dual UNION ALL
  SELECT 'RKB-0001', 'fajar@example.com', 'ADMIN',  'DISPUTED',        'COMPLETED',       'Sengketa diputus RELEASE',            TIMESTAMP '2026-03-05 15:00:00' FROM dual UNION ALL
  SELECT 'RKB-0002', 'eko@example.com',   'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-03 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0002', 'citra@example.com', 'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-03 09:10:00' FROM dual UNION ALL
  SELECT 'RKB-0002', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'PAID',            'Callback VA diterima',                TIMESTAMP '2026-03-03 13:00:00' FROM dual UNION ALL
  SELECT 'RKB-0002', 'eko@example.com',   'SELLER', 'PAID',            'SHIPPED',         'Resi diinput',                        TIMESTAMP '2026-03-04 08:00:00' FROM dual UNION ALL
  SELECT 'RKB-0002', 'citra@example.com', 'BUYER',  'SHIPPED',         'DISPUTED',        'Sengketa dibuka',                     TIMESTAMP '2026-03-10 19:00:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'dewi@example.com',  'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-05 10:00:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'citra@example.com', 'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-05 10:05:00' FROM dual UNION ALL
  SELECT 'RKB-0003', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'PAID',            'Callback VA diterima',                TIMESTAMP '2026-03-05 11:30:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'dewi@example.com',  'SELLER', 'PAID',            'SHIPPED',         'Resi diinput',                        TIMESTAMP '2026-03-06 08:30:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'citra@example.com', 'BUYER',  'SHIPPED',         'DISPUTED',        'Sengketa dibuka',                     TIMESTAMP '2026-03-08 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0003', 'fajar@example.com', 'ADMIN',  'DISPUTED',        'REFUNDED',        'Sengketa diputus REFUND',             TIMESTAMP '2026-03-09 14:00:00' FROM dual UNION ALL
  SELECT 'RKB-0004', 'eko@example.com',   'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-10 08:00:00' FROM dual UNION ALL
  SELECT 'RKB-0004', 'budi@example.com',  'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-10 08:05:00' FROM dual UNION ALL
  SELECT 'RKB-0004', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'PAID',            'Callback VA diterima',                TIMESTAMP '2026-03-10 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0005', 'dewi@example.com',  'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-12 14:00:00' FROM dual UNION ALL
  SELECT 'RKB-0006', 'eko@example.com',   'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-14 10:00:00' FROM dual UNION ALL
  SELECT 'RKB-0006', 'citra@example.com', 'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-14 10:05:00' FROM dual UNION ALL
  SELECT 'RKB-0006', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'EXPIRED',         'VA kedaluwarsa',                      TIMESTAMP '2026-03-15 10:05:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'eko@example.com',   'SELLER', NULL,              'CREATED',         'Link rekber dibuat',                  TIMESTAMP '2026-03-15 08:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'budi@example.com',  'BUYER',  'CREATED',         'WAITING_PAYMENT', 'Pembeli membuka link, VA dibuat',     TIMESTAMP '2026-03-15 08:05:00' FROM dual UNION ALL
  SELECT 'RKB-0007', NULL,                    'SYSTEM', 'WAITING_PAYMENT', 'PAID',            'Callback VA diterima',                TIMESTAMP '2026-03-15 09:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', 'eko@example.com',   'SELLER', 'PAID',            'SHIPPED',         'Resi diinput',                        TIMESTAMP '2026-03-15 16:00:00' FROM dual UNION ALL
  SELECT 'RKB-0007', NULL,                    'SYSTEM', 'SHIPPED',         'COMPLETED',       'Auto-release, pembeli tidak konfirmasi', TIMESTAMP '2026-03-22 16:00:00' FROM dual
) d
JOIN rkb_transactions t ON t.link_code = d.link_code
LEFT JOIN rkb_app_users u ON u.email = d.email;

COMMIT;
