-- 07 Index untuk query utama + bukti plan (Lab sesi 23)
-- Query utama (rkb_query_utama): WHERE seller_id = :x AND created_at dalam satu bulan.
-- Index composite: kolom filter "=" (seller_id) dulu, kolom rentang waktu (created_at) sesudahnya.
-- Catatan: Oracle tidak otomatis membuat index untuk kolom FK, jadi sebelum index ini query memakai full scan.
-- Perbedaan plan baru terlihat setelah tabel berisi banyak data (04-test-data.sql).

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
