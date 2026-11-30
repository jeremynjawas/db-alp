-- 06 Proses bisnis sebagai transaksi (Lab sesi 23)
-- Tidak dipanggil 00-run-all.sql. Jalankan dengan F5 SETELAH 00-run-all.sql
-- (skenario A mengubah data RKB-0004, jadi jalankan 00-run-all.sql lagi sebelum mengulang file ini).

-- =====================================================================
-- Skenario A: penjual menginput resi untuk RKB-0004 -> COMMIT
--   1) INSERT resi ke rkb_shipments
--   2) UPDATE status transaksi PAID -> SHIPPED + jadwal auto-release 7 hari
--   3) INSERT riwayat ke rkb_audit_logs
-- =====================================================================

-- Sebelum
SELECT t.link_code, t.status, t.shipped_at, t.auto_release_at,
       (SELECT COUNT(*) FROM rkb_shipments s WHERE s.trx_id = t.trx_id) AS jumlah_resi
FROM rkb_transactions t
WHERE t.link_code = 'RKB-0004';

INSERT INTO rkb_shipments (trx_id, courier, tracking_no, shipped_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0004'),
        'JNE', 'RESI-0004', TIMESTAMP '2026-03-11 10:00:00');

UPDATE rkb_transactions
SET status = 'SHIPPED',
    shipped_at = TIMESTAMP '2026-03-11 10:00:00',
    auto_release_at = TIMESTAMP '2026-03-11 10:00:00' + INTERVAL '7' DAY,
    updated_at = TIMESTAMP '2026-03-11 10:00:00'
WHERE link_code = 'RKB-0004'
  AND status = 'PAID';

INSERT INTO rkb_audit_logs (trx_id, actor_id, actor_type, from_status, to_status, note, created_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0004'),
        (SELECT user_id FROM rkb_app_users WHERE email = 'eko@example.com'),
        'SELLER', 'PAID', 'SHIPPED', 'Resi diinput', TIMESTAMP '2026-03-11 10:00:00');

COMMIT;

-- Sesudah: status SHIPPED, jumlah_resi 1
SELECT t.link_code, t.status, t.shipped_at, t.auto_release_at,
       (SELECT COUNT(*) FROM rkb_shipments s WHERE s.trx_id = t.trx_id) AS jumlah_resi
FROM rkb_transactions t
WHERE t.link_code = 'RKB-0004';

-- =====================================================================
-- Skenario B: admin memutus sengketa RKB-0002 sebagai REFUND, tapi nominal refund
-- salah ketik (lebih Rp1.000 dari dana yang ditahan) -> ditolak -> ROLLBACK
--   1) UPDATE sengketa OPEN -> RESOLVED / REFUND        (berhasil)
--   2) INSERT ledger REFUND dengan saldo akhir negatif  (ditolak)
-- =====================================================================

-- Sebelum
SELECT dp.status AS status_sengketa, dp.resolution, t.status AS status_transaksi,
       (SELECT COUNT(*) FROM rkb_escrow_ledger l WHERE l.trx_id = t.trx_id) AS baris_ledger
FROM rkb_disputes dp
JOIN rkb_transactions t ON t.trx_id = dp.trx_id
WHERE t.link_code = 'RKB-0002';

UPDATE rkb_disputes
SET status = 'RESOLVED', resolution = 'REFUND',
    resolved_by = (SELECT user_id FROM rkb_app_users WHERE email = 'fajar@example.com'),
    admin_note = 'Paket tidak sampai, dana dikembalikan',
    resolved_at = TIMESTAMP '2026-03-12 10:00:00'
WHERE trx_id = (SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0002');

-- Expected: ORA-02290 (CK_RKB_ESCROW_LEDGER_BALANCE), saldo 867.500 - 868.500 = -1.000
INSERT INTO rkb_escrow_ledger (trx_id, entry_type, amount, balance_after, created_at)
VALUES ((SELECT trx_id FROM rkb_transactions WHERE link_code = 'RKB-0002'),
        'REFUND', 868500, 867500 - 868500, TIMESTAMP '2026-03-12 10:00:00');

ROLLBACK;

-- Sesudah ROLLBACK: sengketa kembali OPEN, resolution kosong, ledger tetap 1 baris
SELECT dp.status AS status_sengketa, dp.resolution, t.status AS status_transaksi,
       (SELECT COUNT(*) FROM rkb_escrow_ledger l WHERE l.trx_id = t.trx_id) AS baris_ledger
FROM rkb_disputes dp
JOIN rkb_transactions t ON t.trx_id = dp.trx_id
WHERE t.link_code = 'RKB-0002';

SELECT COUNT(*) AS baris_bermasalah FROM rkb_cek_validasi;
