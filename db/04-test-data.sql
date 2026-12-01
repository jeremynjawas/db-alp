-- 04 Test data untuk optimasi (Lab sesi 23)
-- 500 penjual uji + 50.000 transaksi uji (link_code 'UJI-%') supaya plan query utama bisa dibandingkan.
-- Parent test terpisah (email penjual-uji-XXXX@example.com) supaya laporan data contoh tidak berubah;
-- view rkb_lap_ringkasan membuang transaksi 'UJI-%'.
-- Status hanya CREATED / CANCELLED (link belum dibayar) sehingga tidak butuh payment, ledger, resi,
-- atau pencairan, dan rkb_cek_validasi tetap 0 baris. Semua constraint tetap berlaku.
-- Aman dijalankan ulang lewat 00-run-all.sql karena 01-ddl.sql membuat ulang tabel.

-- 1. Parent test: 500 penjual uji
INSERT INTO rkb_app_users (full_name, email, phone, password_hash, role, bni_account_no, is_merchant, created_at)
SELECT 'Penjual UJI ' || LPAD(LEVEL, 4, '0'),
       'penjual-uji-' || LPAD(LEVEL, 4, '0') || '@example.com',
       '0899' || LPAD(LEVEL, 8, '0'),
       'HASH-SIMULASI-BUKAN-PASSWORD',
       'SELLER',
       '99' || LPAD(LEVEL, 8, '0'),
       MOD(LEVEL, 2),
       TIMESTAMP '2024-12-01 08:00:00'
FROM dual CONNECT BY LEVEL <= 500;

-- 2. 50.000 transaksi uji, tersebar rata ke 500 penjual (±100 per penjual)
--    dan ke 455 hari (1 Jan 2025 - 31 Mar 2026)
INSERT INTO rkb_transactions (link_code, seller_id, buyer_id, item_name, price, shipping_fee, service_fee,
                              total_amount, status, created_at, updated_at, closed_at)
SELECT 'UJI-' || LPAD(n.lvl, 6, '0'),
       u.user_id,
       NULL,
       'Barang UJI ' || n.lvl,
       n.price,
       10000,
       2500,
       n.price + 10000 + 2500,
       CASE WHEN MOD(n.lvl, 10) = 0 THEN 'CANCELLED' ELSE 'CREATED' END,
       n.created_at,
       n.created_at,
       CASE WHEN MOD(n.lvl, 10) = 0 THEN n.created_at + INTERVAL '1' DAY END
FROM (
  SELECT LEVEL AS lvl,
         50000 + MOD(LEVEL * 7919, 9950000) AS price,
         TIMESTAMP '2025-01-01 08:00:00'
           + NUMTODSINTERVAL(MOD(LEVEL * 37, 455), 'DAY')
           + NUMTODSINTERVAL(MOD(LEVEL, 600), 'MINUTE') AS created_at
  FROM dual CONNECT BY LEVEL <= 50000
) n
JOIN rkb_app_users u
  ON u.email = 'penjual-uji-' || LPAD(MOD(n.lvl, 500) + 1, 4, '0') || '@example.com';

COMMIT;

-- 3. Statistik supaya optimizer tahu ukuran tabel yang baru
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'RKB_APP_USERS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'RKB_TRANSACTIONS');
END;
/

-- Cek: 50.000 baris uji, 500 penjual, ±100 transaksi per penjual
SELECT COUNT(*) AS trx_uji,
       COUNT(DISTINCT seller_id) AS penjual_uji,
       ROUND(COUNT(*) / COUNT(DISTINCT seller_id)) AS rata_per_penjual,
       MIN(created_at) AS awal,
       MAX(created_at) AS akhir
FROM rkb_transactions
WHERE link_code LIKE 'UJI-%';
