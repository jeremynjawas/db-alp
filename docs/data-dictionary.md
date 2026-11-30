# Data Dictionary · ERD Group

Lab 21 · isi satu tabel per bagian, salin bagian "Tabel" untuk setiap entity di ERD group. Data dictionary ini dipakai langsung di sesi 22 untuk menulis `CREATE TABLE`, jadi lengkapi sampai tidak ada sel kosong.

Group: `<nama-group>` · Tanggal: `2026-11-30`

`cek-erd.mjs` (lab sesi 21) membaca file ini: judul bagian tetap berbentuk ``## Tabel: `NAMA_TABEL` `` (sama dengan judul tabel di ERD) dan nama kolom tabel markdown tidak diubah.

## Cara mengisi

| Kolom | Isi |
| --- | --- |
| Kolom | Nama kolom `snake_case`, sama persis dengan di ERD |
| Tipe Oracle | `NUMBER`, `NUMBER(15,2)` untuk uang, `VARCHAR2(n)`, `DATE` atau `TIMESTAMP` |
| Wajib diisi? | `YA` (`NOT NULL`) atau `TIDAK` (boleh kosong) |
| Constraint | `PK`, `FK -> TABEL.kolom`, `UQ`, atau `CK` disertai aturannya; kosongkan bila tidak ada |
| Default | `DEFAULT` bila ada, mis. `SYSTIMESTAMP` atau `'AKTIF'` |
| Contoh nilai | Satu contoh data simulasi (email `example.com`) |

## Tabel: `RKB_APP_USERS`

Fungsi tabel (satu kalimat): `Akun pengguna wondr Rekber beserta role (pembeli, penjual, admin) dan rekening BNI untuk pencairan dana.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `user_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `full_name` | `VARCHAR2(100)` | YA | | | `Budi Santoso` |
| `email` | `VARCHAR2(100)` | YA | `UQ` | | `budi@example.com` |
| `phone` | `VARCHAR2(20)` | YA | `UQ` | | `081200000001` |
| `password_hash` | `VARCHAR2(200)` | YA | | | `HASH-SIMULASI-BUKAN-PASSWORD` |
| `role` | `VARCHAR2(20)` | YA | `CK role IN ('BUYER','SELLER','ADMIN')` | `'BUYER'` | `SELLER` |
| `bni_account_no` | `VARCHAR2(20)` | TIDAK | | | `1720000001` |
| `is_merchant` | `NUMBER(1)` | YA | `CK is_merchant IN (0,1)` | `0` | `1` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 08:00:00` |

Relasi dari tabel ini: `RKB_APP_USERS 1:N RKB_TRANSACTIONS` lewat kolom `seller_id` dan `buyer_id`; `RKB_APP_USERS 1:N RKB_DISBURSEMENTS` lewat `recipient_id`; `RKB_APP_USERS 1:N RKB_DISPUTES` lewat `opened_by` dan `resolved_by`; `RKB_APP_USERS 1:N RKB_DISPUTE_EVIDENCE` lewat `uploaded_by`; `RKB_APP_USERS 1:N RKB_AUDIT_LOGS` lewat `actor_id`

## Tabel: `RKB_TRANSACTIONS`

Fungsi tabel (satu kalimat): `Satu transaksi rekber (link) untuk satu barang, dari dibuat penjual sampai dana cair atau dikembalikan.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `trx_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `link_code` | `VARCHAR2(30)` | YA | `UQ` | | `RKB-0001` |
| `seller_id` | `NUMBER` | YA | `FK -> RKB_APP_USERS.user_id` | | `2` |
| `buyer_id` | `NUMBER` | TIDAK | `FK -> RKB_APP_USERS.user_id`; `CK buyer_id <> seller_id` | | `1` |
| `item_name` | `VARCHAR2(150)` | YA | | | `Kamera Mirrorless` |
| `item_description` | `VARCHAR2(1000)` | TIDAK | | | `Bekas, mulus, lengkap dus` |
| `item_photo_url` | `VARCHAR2(500)` | TIDAK | | | `https://img.example.com/rekber/kamera.jpg` |
| `price` | `NUMBER(15,2)` | YA | `CK price > 0 AND price <= 50000000` | | `7500000` |
| `shipping_fee` | `NUMBER(15,2)` | YA | `CK shipping_fee >= 0` | `0` | `25000` |
| `service_fee` | `NUMBER(15,2)` | YA | `CK service_fee >= 0` | `0` | `5000` |
| `total_amount` | `NUMBER(15,2)` | YA | `CK total_amount = price + shipping_fee + service_fee` | | `7530000` |
| `status` | `VARCHAR2(20)` | YA | `CK status IN ('CREATED','WAITING_PAYMENT','PAID','SHIPPED','COMPLETED','DISPUTED','REFUNDED','EXPIRED','CANCELLED')` | `'CREATED'` | `PAID` |
| `payment_expires_at` | `TIMESTAMP` | TIDAK | | | `2026-03-02 08:00:00` |
| `ship_deadline_at` | `TIMESTAMP` | TIDAK | | | `2026-03-04 08:00:00` |
| `auto_release_at` | `TIMESTAMP` | TIDAK | | | `2026-03-09 08:00:00` |
| `paid_at` | `TIMESTAMP` | TIDAK | | | `2026-03-01 10:15:00` |
| `shipped_at` | `TIMESTAMP` | TIDAK | | | `2026-03-02 09:00:00` |
| `closed_at` | `TIMESTAMP` | TIDAK | | | `2026-03-05 12:00:00` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 08:00:00` |
| `updated_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 10:15:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:N RKB_PAYMENTS` lewat kolom `trx_id`; `RKB_TRANSACTIONS 1:N RKB_ESCROW_LEDGER` lewat `trx_id`; `RKB_TRANSACTIONS 1:N RKB_AUDIT_LOGS` lewat `trx_id`; `RKB_TRANSACTIONS 1:0..1 RKB_SHIPMENTS`, `RKB_DISBURSEMENTS`, `RKB_DISPUTES` lewat `trx_id` (UQ)

## Tabel: `RKB_PAYMENTS`

Fungsi tabel (satu kalimat): `Tagihan BNI Virtual Account untuk sebuah transaksi; VA baru dibuat bila VA lama kedaluwarsa.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `payment_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id` | | `1` |
| `va_number` | `VARCHAR2(20)` | YA | `UQ` | | `9880000000000001` |
| `amount` | `NUMBER(15,2)` | YA | `CK amount > 0` | | `7530000` |
| `status` | `VARCHAR2(10)` | YA | `CK status IN ('WAITING','PAID','EXPIRED')` | `'WAITING'` | `PAID` |
| `callback_ref` | `VARCHAR2(50)` | TIDAK | `UQ` | | `CB-0001` |
| `paid_at` | `TIMESTAMP` | TIDAK | `CK (status = 'PAID' AND paid_at IS NOT NULL) OR (status <> 'PAID' AND paid_at IS NULL)` | | `2026-03-01 10:15:00` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 08:05:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:N RKB_PAYMENTS` lewat kolom `trx_id`

## Tabel: `RKB_SHIPMENTS`

Fungsi tabel (satu kalimat): `Data pengiriman barang (kurir dan nomor resi) yang diisi penjual setelah transaksi dibayar.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `shipment_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id`; `UQ` | | `1` |
| `courier` | `VARCHAR2(30)` | YA | | | `JNE` |
| `tracking_no` | `VARCHAR2(50)` | YA | | | `RESI-0001` |
| `shipped_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-02 09:00:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:0..1 RKB_SHIPMENTS` lewat kolom `trx_id`

## Tabel: `RKB_ESCROW_LEDGER`

Fungsi tabel (satu kalimat): `Buku besar dana yang ditahan per transaksi: masuk (HOLD), keluar ke penjual (RELEASE), kembali ke pembeli (REFUND), dan biaya layanan (FEE).`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `ledger_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id` | | `1` |
| `entry_type` | `VARCHAR2(10)` | YA | `CK entry_type IN ('HOLD','RELEASE','REFUND','FEE')` | | `HOLD` |
| `amount` | `NUMBER(15,2)` | YA | `CK amount > 0` | | `7530000` |
| `balance_after` | `NUMBER(15,2)` | YA | `CK balance_after >= 0` | | `7530000` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 10:15:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:N RKB_ESCROW_LEDGER` lewat kolom `trx_id`

## Tabel: `RKB_DISBURSEMENTS`

Fungsi tabel (satu kalimat): `Pencairan dana akhir sebuah transaksi ke rekening BNI penjual (PAYOUT) atau pembeli (REFUND).`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `disbursement_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id`; `UQ` | | `1` |
| `recipient_id` | `NUMBER` | YA | `FK -> RKB_APP_USERS.user_id` | | `2` |
| `type` | `VARCHAR2(10)` | YA | `CK type IN ('PAYOUT','REFUND')` | | `PAYOUT` |
| `amount` | `NUMBER(15,2)` | YA | `CK amount > 0` | | `7525000` |
| `dest_account_no` | `VARCHAR2(20)` | YA | | | `1720000002` |
| `status` | `VARCHAR2(10)` | YA | `CK status IN ('PENDING','SUCCESS','FAILED')` | `'PENDING'` | `SUCCESS` |
| `disbursed_at` | `TIMESTAMP` | TIDAK | | | `2026-03-05 12:05:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:0..1 RKB_DISBURSEMENTS` lewat kolom `trx_id`; `RKB_APP_USERS 1:N RKB_DISBURSEMENTS` lewat `recipient_id`

## Tabel: `RKB_DISPUTES`

Fungsi tabel (satu kalimat): `Sengketa yang diajukan atas sebuah transaksi dan keputusan admin (lepas ke penjual atau kembalikan ke pembeli).`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `dispute_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id`; `UQ` | | `3` |
| `opened_by` | `NUMBER` | YA | `FK -> RKB_APP_USERS.user_id` | | `1` |
| `reason` | `VARCHAR2(30)` | YA | `CK reason IN ('NOT_RECEIVED','NOT_AS_DESCRIBED','DAMAGED','OTHER')` | | `NOT_AS_DESCRIBED` |
| `description` | `CLOB` | TIDAK | | | `Warna barang berbeda dari foto` |
| `status` | `VARCHAR2(10)` | YA | `CK status IN ('OPEN','RESOLVED')` | `'OPEN'` | `RESOLVED` |
| `resolution` | `VARCHAR2(10)` | TIDAK | `CK resolution IN ('RELEASE','REFUND')`; `CK (status = 'OPEN' AND resolution IS NULL) OR (status = 'RESOLVED' AND resolution IS NOT NULL)` | | `REFUND` |
| `resolved_by` | `NUMBER` | TIDAK | `FK -> RKB_APP_USERS.user_id` | | `3` |
| `admin_note` | `VARCHAR2(500)` | TIDAK | | | `Bukti foto valid, dana dikembalikan` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-04 10:00:00` |
| `resolved_at` | `TIMESTAMP` | TIDAK | | | `2026-03-05 15:00:00` |

Relasi dari tabel ini: `RKB_DISPUTES 1:N RKB_DISPUTE_EVIDENCE` lewat kolom `dispute_id`; `RKB_TRANSACTIONS 1:0..1 RKB_DISPUTES` lewat `trx_id`; `RKB_APP_USERS 1:N RKB_DISPUTES` lewat `opened_by` dan `resolved_by`

## Tabel: `RKB_DISPUTE_EVIDENCE`

Fungsi tabel (satu kalimat): `File bukti (foto, video, chat) yang diunggah pembeli, penjual, atau admin untuk sebuah sengketa.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `evidence_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `dispute_id` | `NUMBER` | YA | `FK -> RKB_DISPUTES.dispute_id` | | `1` |
| `uploaded_by` | `NUMBER` | YA | `FK -> RKB_APP_USERS.user_id` | | `1` |
| `file_url` | `VARCHAR2(500)` | YA | | | `https://files.example.com/rekber/bukti-01.jpg` |
| `note` | `VARCHAR2(500)` | TIDAK | | | `Foto barang saat diterima` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-04 10:05:00` |

Relasi dari tabel ini: `RKB_DISPUTES 1:N RKB_DISPUTE_EVIDENCE` lewat kolom `dispute_id`

## Tabel: `RKB_AUDIT_LOGS`

Fungsi tabel (satu kalimat): `Riwayat setiap perubahan status transaksi, siapa pelakunya (pengguna atau SYSTEM), dan kapan.`

| Kolom | Tipe Oracle | Wajib diisi? | Constraint | Default | Contoh nilai |
| --- | --- | --- | --- | --- | --- |
| `log_id` | `NUMBER` | YA | `PK` | identity | `1` |
| `trx_id` | `NUMBER` | YA | `FK -> RKB_TRANSACTIONS.trx_id` | | `1` |
| `actor_id` | `NUMBER` | TIDAK | `FK -> RKB_APP_USERS.user_id`; `CK (actor_type = 'SYSTEM' AND actor_id IS NULL) OR (actor_type <> 'SYSTEM' AND actor_id IS NOT NULL)` | | `1` |
| `actor_type` | `VARCHAR2(10)` | YA | `CK actor_type IN ('BUYER','SELLER','ADMIN','SYSTEM')` | | `BUYER` |
| `from_status` | `VARCHAR2(20)` | TIDAK | | | `WAITING_PAYMENT` |
| `to_status` | `VARCHAR2(20)` | YA | | | `PAID` |
| `note` | `VARCHAR2(500)` | TIDAK | | | `Pembayaran VA diterima` |
| `created_at` | `TIMESTAMP` | YA | | `SYSTIMESTAMP` | `2026-03-01 10:15:00` |

Relasi dari tabel ini: `RKB_TRANSACTIONS 1:N RKB_AUDIT_LOGS` lewat kolom `trx_id`; `RKB_APP_USERS 1:N RKB_AUDIT_LOGS` lewat `actor_id`

## Pemeriksaan sebelum sesi 22

- [x] Setiap tabel di ERD punya satu bagian di data dictionary ini.
- [x] Setiap tabel punya tepat satu `PK`.
- [x] Setiap `FK` menyebut tabel dan kolom yang ditunjuk.
- [x] Kolom uang memakai `NUMBER(15,2)`, bukan `FLOAT`.
- [x] Kolom yang nilainya dibatasi (status, jenis, kategori) punya `CK` dengan daftar nilainya.
- [x] Setiap kolom punya satu contoh nilai simulasi.
