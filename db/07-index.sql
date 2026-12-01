-- 07 Index untuk query utama + bukti plan (Lab sesi 23)
-- Query utama: transaksi milik satu penjual (seller_id =) dalam rentang created_at.
-- Index composite: kolom filter "=" dulu (seller_id), kolom rentang (created_at) sesudahnya.
-- Oracle tidak otomatis membuat index untuk FK, jadi sebelum index ini query melakukan full scan.

DROP INDEX IF EXISTS rkb_idx_trx_seller_created;

-- Sebelum index
EXPLAIN PLAN SET STATEMENT_ID = 'RKB_SEBELUM' FOR SELECT * FROM rkb_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'RKB_SEBELUM', 'BASIC +COST +ROWS'));

CREATE INDEX rkb_idx_trx_seller_created ON rkb_transactions (seller_id, created_at);

-- Sesudah index
EXPLAIN PLAN SET STATEMENT_ID = 'RKB_SESUDAH' FOR SELECT * FROM rkb_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'RKB_SESUDAH', 'BASIC +COST +ROWS'));

DELETE FROM plan_table WHERE statement_id IN ('RKB_SEBELUM', 'RKB_SESUDAH');
COMMIT;
