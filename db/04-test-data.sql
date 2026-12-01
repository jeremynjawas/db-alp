-- 04 Test data untuk optimasi (Lab sesi 23)
-- 50.000 transaksi dengan penanda UJI, disebar ke 500 penjual test dan 500 pembeli test.
-- Parent test terpisah (email *.uji.*) supaya laporan data SIM tidak berubah. Semua constraint tetap berlaku.
-- Baris UJI hanya mengisi RKB_TRANSACTIONS (tanpa payment/shipment/ledger); view laporan dan validasi
-- mengecualikan link_code 'UJI-%' untuk aturan yang butuh tabel child.

-- 1. Parent test: 500 penjual + 500 pembeli
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
SELECT 'Penjual UJI ' || LPAD(LEVEL, 4, '0'),
       'penjual.uji.' || LPAD(LEVEL, 4, '0') || '@example.com',
       '0898' || LPAD(LEVEL, 8, '0'),
       'HASH-SIMULASI-BUKAN-PASSWORD', 'SELLER',
       'UJI1' || LPAD(LEVEL, 9, '0'),
       MOD(LEVEL, 2),
       TIMESTAMP '2024-12-01 08:00:00'
FROM dual CONNECT BY LEVEL <= 500;

INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
SELECT 'Pembeli UJI ' || LPAD(LEVEL, 4, '0'),
       'pembeli.uji.' || LPAD(LEVEL, 4, '0') || '@example.com',
       '0899' || LPAD(LEVEL, 8, '0'),
       'HASH-SIMULASI-BUKAN-PASSWORD', 'BUYER',
       'UJI2' || LPAD(LEVEL, 9, '0'),
       0,
       TIMESTAMP '2024-12-01 08:00:00'
FROM dual CONNECT BY LEVEL <= 500;

-- 2. 50.000 transaksi UJI, tanggal tersebar 2025-01-01 s.d. 2026-03-31
--    Status: 60% COMPLETED, 10% SHIPPED, 10% PAID, 10% WAITING_PAYMENT, 10% EXPIRED
INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, price, shipping_fee, service_fee, total_amount, status,
  payment_expires_at, ship_deadline_at, auto_release_at, paid_at, shipped_at, closed_at, created_at, updated_at)
SELECT g.link_code, g.seller_id, g.buyer_id, g.item_name,
       g.price, g.shipping_fee, g.service_fee, g.price + g.shipping_fee + g.service_fee, g.status,
       g.created_at + INTERVAL '1' DAY,
       CASE WHEN g.status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN g.created_at + INTERVAL '1' HOUR + INTERVAL '3' DAY END,
       CASE WHEN g.status IN ('SHIPPED', 'COMPLETED') THEN g.created_at + INTERVAL '8' DAY END,
       CASE WHEN g.status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN g.created_at + INTERVAL '1' HOUR END,
       CASE WHEN g.status IN ('SHIPPED', 'COMPLETED') THEN g.created_at + INTERVAL '1' DAY END,
       CASE g.status WHEN 'COMPLETED' THEN g.created_at + INTERVAL '4' DAY
                     WHEN 'EXPIRED'   THEN g.created_at + INTERVAL '1' DAY END,
       g.created_at,
       g.created_at + INTERVAL '1' DAY
FROM (
  SELECT 'UJI-' || LPAD(n.lvl, 6, '0') AS link_code,
         s.user_id AS seller_id,
         b.user_id AS buyer_id,
         'Barang UJI ' || n.lvl AS item_name,
         50000 + MOD(n.lvl * 7919, 4950) * 1000 AS price,
         15000 + MOD(n.lvl, 4) * 5000 AS shipping_fee,
         CASE WHEN 50000 + MOD(n.lvl * 7919, 4950) * 1000 < 1000000 THEN 5000 ELSE 10000 END AS service_fee,
         CASE WHEN MOD(n.lvl, 10) < 6 THEN 'COMPLETED'
              WHEN MOD(n.lvl, 10) = 6 THEN 'SHIPPED'
              WHEN MOD(n.lvl, 10) = 7 THEN 'PAID'
              WHEN MOD(n.lvl, 10) = 8 THEN 'WAITING_PAYMENT'
              ELSE 'EXPIRED' END AS status,
         TIMESTAMP '2025-01-01 08:00:00'
           + NUMTODSINTERVAL(MOD(n.lvl * 37, 455), 'DAY')
           + NUMTODSINTERVAL(MOD(n.lvl, 600), 'MINUTE') AS created_at
  FROM (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 50000) n
  JOIN rkb_app_users s ON s.email = 'penjual.uji.' || LPAD(MOD(n.lvl, 500) + 1, 4, '0') || '@example.com'
  JOIN rkb_app_users b ON b.email = 'pembeli.uji.' || LPAD(MOD(n.lvl * 7, 500) + 1, 4, '0') || '@example.com'
) g;

COMMIT;

-- 3. Statistik
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'RKB_APP_USERS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'RKB_TRANSACTIONS');
END;
/
