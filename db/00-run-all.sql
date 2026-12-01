-- 00 Bangun ulang database group dari nol
-- Buka file ini di VS Code, pasang koneksi ALP_DEV @ FREEPDB1, tekan F5 (Run Script).
-- Harus aman dijalankan berkali-kali: 01-ddl.sql menghapus objek lama dulu.
-- 03-test-invalid.sql dan 06-transaksi.sql tidak dipanggil di sini (sengaja memicu error); jalankan terpisah.
-- File yang belum diisi (hanya komentar) tetap aman dipanggil.

@@01-ddl.sql
@@02-seed.sql
@@04-test-data.sql
@@05-laporan.sql
@@07-index.sql

-- Ringkasan jumlah baris tiap tabel ALP group (SIM + UJI)
SELECT 'RKB_APP_USERS' AS tabel, COUNT(*) AS jumlah FROM rkb_app_users
UNION ALL SELECT 'RKB_TRANSACTIONS', COUNT(*) FROM rkb_transactions
UNION ALL SELECT 'RKB_PAYMENTS', COUNT(*) FROM rkb_payments
UNION ALL SELECT 'RKB_SHIPMENTS', COUNT(*) FROM rkb_shipments
UNION ALL SELECT 'RKB_ESCROW_LEDGER', COUNT(*) FROM rkb_escrow_ledger
UNION ALL SELECT 'RKB_DISBURSEMENTS', COUNT(*) FROM rkb_disbursements
UNION ALL SELECT 'RKB_DISPUTES', COUNT(*) FROM rkb_disputes
UNION ALL SELECT 'RKB_DISPUTE_EVIDENCE', COUNT(*) FROM rkb_dispute_evidence
UNION ALL SELECT 'RKB_AUDIT_LOGS', COUNT(*) FROM rkb_audit_logs;
