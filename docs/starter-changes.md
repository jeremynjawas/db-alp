# Perubahan dari Starter

Lab 21 · catatan perubahan ERD group terhadap ERD starter ide dari instruktur. Satu baris per perubahan: tabel atau kolom yang ditambah, diubah, atau dihapus, dan alasannya (fitur MVP yang membutuhkan). ERD dan data dictionary harus sudah mengikuti setiap perubahan di sini.

Starter yang dipakai: placeholder `AWALAN_APP_USERS` dari template (`user_id`, `username`, `password_hash`, `role`, `created_at`).

| Perubahan | Alasan (fitur MVP) |
| --- | --- |
| Awalan `AWALAN_` diganti `RKB_` (Rekber) di semua tabel | Supaya tidak bentrok dengan tabel Tabungan UMKM |
| `RKB_APP_USERS`: `username` diganti `email` (UQ) dan `phone` (UQ) | Fitur 1 Login: pengguna wondr masuk dengan email atau nomor HP |
| `RKB_APP_USERS`: tambah `full_name` | Nama ditampilkan ke lawan transaksi di link rekber |
| `RKB_APP_USERS`: `role` dibatasi `CK` `BUYER` / `SELLER` / `ADMIN` | Fitur 1 Login dengan role |
| `RKB_APP_USERS`: tambah `bni_account_no` | Fitur 6 dan 7: tujuan pencairan dana / refund ke rekening BNI (titik integrasi wondr) |
| `RKB_APP_USERS`: tambah `is_merchant` | Membedakan penjual perorangan dan merchant wondr |
| Tambah tabel `RKB_TRANSACTIONS` (entity pusat) | Fitur 2: penjual membuat link rekber; harga dibatasi `CK` 0 < price ≤ Rp50 juta |
| Tambah tabel `RKB_PAYMENTS` | Fitur 3: pembayaran lewat BNI Virtual Account (titik integrasi `va_number`) |
| Tambah tabel `RKB_ESCROW_LEDGER` | Fitur 4 dan 6: catat dana masuk, keluar, refund, dan biaya layanan |
| Tambah tabel `RKB_SHIPMENTS` | Fitur 5: penjual mengisi kurir dan nomor resi |
| Tambah tabel `RKB_DISBURSEMENTS` | Fitur 6 dan 7: pencairan ke penjual (`PAYOUT`) atau pengembalian ke pembeli (`REFUND`) |
| Tambah tabel `RKB_DISPUTES` | Fitur 7: pembeli mengajukan sengketa, admin memutuskan |
| Tambah tabel `RKB_DISPUTE_EVIDENCE` | Fitur 7: unggah bukti sengketa |
| Tambah tabel `RKB_AUDIT_LOGS` | Fitur 8: riwayat perubahan status transaksi |
| Semua kolom uang memakai `NUMBER(15,2)` | Aturan data dictionary: uang tidak boleh `FLOAT` / `NUMBER` tanpa skala |
