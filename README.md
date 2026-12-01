# wondr Rekber · ALP Database Group <nama-group>

Ide: `wondr Rekber (rekening bersama di wondr by BNI)` · Tema: `E-commerce` · Awalan tabel: `RKB_` · Anggota: `Muhammad Makinul Iman, Fikri Baswara A, Jeremy Raymond, Firda Ayu`

Repo ini berisi database ALP group dari sesi 21-23, dipresentasikan di akhir sesi 24, lalu diserahkan ke pengajar backend (Node.js/Express). Titik awalnya folder starter ide dari instruktur (`docs/product-brief.md`, `docs/erd.drawio.png`, `docs/data-dictionary.md`). Semua data simulasi: email `example.com`, tanpa data nasabah atau data internal bank.

Isi setiap bagian bertanda `TODO`. Hapus baris petunjuk (`> ...`) setelah bagian terisi.

## Alur project

Hasil tiap sesi masuk ke repo ini, lalu repo diserahkan ke sesi backend:

```mermaid
---
config:
  look: classic
  flowchart:
    wrappingWidth: 260
---
flowchart LR
  s21["Sesi 21<br/>Tahap 1<br/>ERD + data dictionary"]
  s22["Sesi 22<br/>Tahap 2<br/>tabel + data contoh"]
  s23["Sesi 23<br/>Tahap 3<br/>laporan + index"]
  s24["Sesi 24<br/>16.00<br/>presentasi group"]
  be["Sesi backend<br/>Node.js/Express"]
  s21 -->|data dictionary| s22
  s22 -->|tabel + data| s23
  s23 -->|README + bukti cek| s24
  s24 -->|repo group| be
  style s21 fill:#1C4587,color:#fff,stroke:#1C4587
  style s22 fill:#F06634,color:#fff,stroke:#F06634
  style s23 fill:#1C4587,color:#fff,stroke:#1C4587
  style s24 fill:#F06634,color:#fff,stroke:#F06634
  style be fill:#1C4587,color:#fff,stroke:#1C4587
```

## Masalah dan pengguna

**Ide:** Jual-beli online (media sosial, marketplace kecil) rawan penipuan: pembeli takut transfer duluan, penjual takut kirim duluan. wondr Rekber adalah rekening bersama di dalam wondr by BNI. Pembeli membayar lewat BNI Virtual Account, dana ditahan BNI sampai barang diterima, lalu dicairkan ke rekening BNI penjual. Sengketa diputus admin BNI.

| Posisi ide | Isi |
| --- | --- |
| Jenis ide | `Integrasi produk BNI yang sudah ada` |
| Produk BNI yang dikaitkan | wondr by BNI, BNI Virtual Account |
| Titik integrasi di database | `RKB_PAYMENTS.va_number` (BNI VA), `RKB_APP_USERS.bni_account_no` dan `RKB_DISBURSEMENTS.dest_account_no` (rekening BNI tujuan pencairan) |

Integrasi disimulasikan di database group dengan data contoh, tanpa API atau data nasabah sungguhan.

| Pengguna | Kebutuhan |
| --- | --- |
| Pembeli (`BUYER`) | Bayar dengan aman, uang kembali bila barang tidak sampai atau tidak sesuai |
| Penjual (`SELLER`) | Kepastian pembeli sudah bayar sebelum kirim, dana cair otomatis ke rekening BNI |
| Admin BNI (`ADMIN`) | Memutus sengketa berdasarkan bukti, memantau dana yang ditahan |

## Fitur MVP

1. Login dengan role `BUYER`, `SELLER`, `ADMIN`.
2. Penjual membuat link rekber (harga maksimal Rp50 juta, ongkir, biaya layanan).
3. Pembeli membuka link dan membayar lewat BNI Virtual Account dengan batas waktu bayar.
4. Dana masuk dicatat di buku besar escrow (`HOLD`).
5. Penjual mengisi kurir dan nomor resi sebelum batas waktu kirim.
6. Pembeli konfirmasi terima (atau auto-release), dana cair ke rekening BNI penjual (`RELEASE` + `FEE`).
7. Pembeli mengajukan sengketa dengan bukti; admin memutuskan `RELEASE` atau `REFUND`.
8. Riwayat perubahan status transaksi (audit log).

## Cara menjalankan

1. Pastikan container `oracle-alp` jalan (`docker ps` menunjukkan `(healthy)`).
2. Buka `db/00-run-all.sql` di VS Code, pasang koneksi `ALP_DEV @ FREEPDB1`, tekan **F5**.
3. Hasil akhir: `RKB_APP_USERS` 506 (6 contoh + 500 penjual UJI) · `RKB_TRANSACTIONS` 50.007 (7 contoh + 50.000 UJI) · `RKB_PAYMENTS` 6 · `RKB_SHIPMENTS` 4 · `RKB_ESCROW_LEDGER` 10 · `RKB_DISBURSEMENTS` 3 · `RKB_DISPUTES` 3 · `RKB_DISPUTE_EVIDENCE` 4 · `RKB_AUDIT_LOGS` 29.
4. Test aturan data: `db/03-test-invalid.sql`, **F5**. Semua perintah harus ditolak.
5. Test transaksi: `db/06-transaksi.sql`, **F5**.

Isi folder `db/` dan urutan yang dipanggil `00-run-all.sql`:

```mermaid
---
config:
  look: classic
  flowchart:
    wrappingWidth: 260
---
flowchart TB
  run["00-run-all.sql · F5"]
  run -->|1| f01["01-ddl.sql<br/>tabel + constraint · sesi 22"]
  run -->|2| f02["02-seed.sql<br/>data contoh · sesi 22"]
  run -->|3| f04["04-test-data.sql<br/>test data · sesi 23"]
  run -->|4| f05["05-laporan.sql<br/>4 view · sesi 23"]
  run -->|5| f07["07-index.sql<br/>index · sesi 23"]
  subgraph sendiri["Dijalankan sendiri, tidak lewat 00-run-all.sql"]
    f03["03-test-invalid.sql<br/>harus ditolak · sesi 22"]
    f06["06-transaksi.sql<br/>COMMIT dan ROLLBACK · sesi 23"]
  end
  f04 ~~~ sendiri
  style sendiri fill:#EEF3FA,stroke:#1C4587,color:#1B3868
  style run fill:#1C4587,color:#fff,stroke:#1C4587
  style f01 fill:#1C4587,color:#fff,stroke:#1C4587
  style f02 fill:#1C4587,color:#fff,stroke:#1C4587
  style f04 fill:#F06634,color:#fff,stroke:#F06634
  style f05 fill:#F06634,color:#fff,stroke:#F06634
  style f07 fill:#F06634,color:#fff,stroke:#F06634
  style f03 fill:#1C4587,color:#fff,stroke:#1C4587
  style f06 fill:#F06634,color:#fff,stroke:#F06634
```

## ERD

![ERD](docs/erd.drawio.png)

Perubahan dari starter: [docs/starter-changes.md](docs/starter-changes.md). Detail kolom: [docs/data-dictionary.md](docs/data-dictionary.md).

| Relasi | Arti |
| --- | --- |
| `RKB_APP_USERS 1:N RKB_TRANSACTIONS` (`seller_id`) | Satu penjual bisa membuat banyak link rekber |
| `RKB_APP_USERS 0..1:N RKB_TRANSACTIONS` (`buyer_id`) | Satu pembeli bisa punya banyak transaksi; pembeli kosong sampai link dibuka |
| `RKB_TRANSACTIONS 1:N RKB_PAYMENTS` | Satu transaksi bisa punya beberapa VA bila VA sebelumnya kedaluwarsa |
| `RKB_TRANSACTIONS 1:N RKB_ESCROW_LEDGER` | Setiap pergerakan dana (HOLD, RELEASE, REFUND, FEE) dicatat per transaksi |
| `RKB_TRANSACTIONS 1:0..1 RKB_SHIPMENTS` | Satu transaksi dikirim sekali dengan satu resi |
| `RKB_TRANSACTIONS 1:0..1 RKB_DISBURSEMENTS` | Satu transaksi berakhir dengan satu pencairan: payout ke penjual atau refund ke pembeli |
| `RKB_APP_USERS 1:N RKB_DISBURSEMENTS` (`recipient_id`) | Satu pengguna bisa menerima banyak pencairan |
| `RKB_TRANSACTIONS 1:0..1 RKB_DISPUTES` | Satu transaksi paling banyak punya satu sengketa |
| `RKB_APP_USERS 1:N RKB_DISPUTES` (`opened_by`, `resolved_by`) | Pembeli/penjual membuka sengketa, admin menyelesaikannya |
| `RKB_DISPUTES 1:N RKB_DISPUTE_EVIDENCE` | Satu sengketa bisa punya banyak file bukti |
| `RKB_APP_USERS 1:N RKB_DISPUTE_EVIDENCE` (`uploaded_by`) | Setiap bukti tercatat pengunggahnya |
| `RKB_TRANSACTIONS 1:N RKB_AUDIT_LOGS` | Setiap perubahan status transaksi tercatat |
| `RKB_APP_USERS 0..1:N RKB_AUDIT_LOGS` (`actor_id`) | Pelaku perubahan status; kosong bila dilakukan SYSTEM (mis. auto-release) |

## Aturan data penting

| Aturan | Constraint | Alasan bisnis |
| --- | --- | --- |
| Harga barang > 0 dan maksimal Rp50 juta | `ck_rkb_transactions_price` | Batas risiko escrow per transaksi untuk MVP |
| Total = harga + ongkir + biaya layanan | `ck_rkb_transactions_total` | Nominal VA harus sama dengan yang ditahan escrow |
| Penjual tidak boleh menjadi pembeli transaksinya sendiri | `ck_rkb_transactions_buyer` | Mencegah transaksi fiktif untuk memutar dana |
| Satu email / nomor HP untuk satu akun | `uq_rkb_app_users_email`, `uq_rkb_app_users_phone` | Login unik dan mencegah akun ganda |
| Satu transaksi paling banyak satu resi, satu sengketa, satu pencairan | `uq_rkb_shipments_trx`, `uq_rkb_disputes_trx`, `uq_rkb_disbursements_trx` | Dana tidak boleh cair dua kali |
| Sengketa `RESOLVED` wajib punya keputusan `RELEASE`/`REFUND` | `ck_rkb_disputes_resolved` | Admin tidak boleh menutup sengketa tanpa keputusan dana |
| Status pembayaran `PAID` wajib punya `paid_at` | `ck_rkb_payments_paid_at` | Bukti waktu pembayaran untuk rekonsiliasi VA |

## Peta fitur → tabel → query

| Fitur MVP | Tabel | Query / pola | Endpoint usulan |
| --- | --- | --- | --- |
| 1. Login + role | `RKB_APP_USERS` | `SELECT user_id, password_hash, role FROM rkb_app_users WHERE email = :email` | `POST /auth/login` |
| 2. Penjual buat link rekber | `RKB_TRANSACTIONS`, `RKB_AUDIT_LOGS` | `INSERT INTO rkb_transactions (...)` + `INSERT INTO rkb_audit_logs (...)` | `POST /transactions` |
| 3. Pembeli buka link + bayar VA | `RKB_TRANSACTIONS`, `RKB_PAYMENTS` | `SELECT ... WHERE link_code = :code`; `INSERT INTO rkb_payments (...)`; callback: `UPDATE rkb_payments SET status = 'PAID' WHERE va_number = :va` | `GET /transactions/:code`, `POST /transactions/:code/pay`, `POST /payments/callback` |
| 4. Dana ditahan escrow | `RKB_ESCROW_LEDGER` | `INSERT ... entry_type = 'HOLD'` di transaksi yang sama dengan callback | (bagian dari callback) |
| 5. Penjual input resi | `RKB_SHIPMENTS`, `RKB_TRANSACTIONS` | `db/06-transaksi.sql` skenario A | `POST /transactions/:id/shipment` |
| 6. Konfirmasi terima / auto-release + pencairan | `RKB_TRANSACTIONS`, `RKB_ESCROW_LEDGER`, `RKB_DISBURSEMENTS` | `UPDATE status = 'COMPLETED'` + ledger `RELEASE`/`FEE` + `INSERT rkb_disbursements` | `POST /transactions/:id/confirm` (job auto-release) |
| 7. Sengketa + bukti + putusan admin | `RKB_DISPUTES`, `RKB_DISPUTE_EVIDENCE` | `INSERT rkb_disputes`; `INSERT rkb_dispute_evidence`; `UPDATE rkb_disputes SET status = 'RESOLVED'` | `POST /transactions/:id/disputes`, `POST /disputes/:id/evidence`, `PATCH /admin/disputes/:id` |
| 8. Riwayat status | `RKB_AUDIT_LOGS` | `SELECT ... WHERE trx_id = :id ORDER BY created_at` | `GET /transactions/:id/history` |
| Transaksi Saya (penjual) | `RKB_TRANSACTIONS` | `rkb_query_utama` (`seller_id = :id` + rentang bulan, index `rkb_idx_trx_seller_created`) | `GET /sellers/me/transactions?month=2026-03` |
| Dashboard admin | `RKB_APP_USERS`, `RKB_TRANSACTIONS` | `rkb_lap_ringkasan`, `rkb_lap_tanpa_pasangan`, `rkb_cek_validasi` | `GET /admin/dashboard` |

## Laporan untuk dashboard

> TODO: hasil di bawah adalah hasil yang diharapkan dari data contoh. Cocokkan dengan output `05-laporan.sql` di database.

`SELECT * FROM rkb_lap_ringkasan`:

| Penjual | Jumlah transaksi | Selesai | Sengketa | Dana ditahan | Nilai selesai |
| --- | --- | --- | --- | --- | --- |
| Dewi Anggraini | 3 | 1 | 1 | 0 | 7.500.000 |
| Eko Prasetyo | 4 | 1 | 1 | 5.392.500 | 150.000 |

| View | Hasil |
| --- | --- |
| `RKB_LAP_TANPA_PASANGAN` | 1 baris: Gita Permata (penjual tanpa transaksi) |
| `RKB_CEK_VALIDASI` | 0 baris |
| `RKB_QUERY_UTAMA` | 4 baris: RKB-0002, RKB-0004, RKB-0006, RKB-0007 (Eko Prasetyo, Maret 2026) |

## Pertanyaan bisnis

| Pertanyaan | Dijawab oleh |
| --- | --- |
| Berapa dana yang sedang ditahan escrow per penjual, dan berapa transaksi yang berakhir sengketa? | `rkb_lap_ringkasan` |
| Penjual mana yang sudah mendaftar tapi belum pernah memakai rekber? | `rkb_lap_tanpa_pasangan` |
| Adakah transaksi yang dananya tidak cocok antara VA, buku besar escrow, dan pencairan? | `rkb_cek_validasi` (harus 0 baris) |

## Bukti cek

> TODO sebelum presentasi: jalankan ketiga cek, tempel baris "Subtotal otomatis" dan hasil plan.

| Cek | Skor |
| --- | --- |
| `cek-erd.mjs` (sesi 21) | TODO / 80 |
| `cek-lab.sql` sesi 22 | TODO / 80 |
| `cek-lab.sql` sesi 23 | TODO / 80 |
| `00-run-all.sql` dua kali berturut-turut | TODO |
| Plan query utama | cost TODO → TODO (`INDEX RANGE SCAN` ...) |

## Alur presentasi (5 menit)

1. Masalah, ide dan produk BNI yang dikaitkan, fitur MVP (30 detik).
2. ERD: entity pusat, relasi, tabel user + role, perubahan dari starter beserta alasannya, satu aturan data penting.
3. Demo: `00-run-all.sql`, satu perintah dari `03-test-invalid.sql`, view `rkb_lap_ringkasan`.
4. Peta fitur: 2-3 endpoint pertama.

## Checklist sebelum presentasi

- [ ] `00-run-all.sql` jalan dua kali berturut-turut tanpa error, di laptop yang dipakai presentasi.
- [ ] ERD punya tabel user + role; ERD dan data dictionary sama dengan tabel di database.
- [ ] Bagian "Perubahan dari starter" di `docs/starter-changes.md` terisi.
- [ ] `03-test-invalid.sql` minimal 3 perintah ditolak, kode ORA dicatat di komentar.
- [ ] Empat view Lab 23 ada; `rkb_cek_validasi` 0 baris.
- [ ] Bagian "Bukti cek" terisi.
- [ ] Posisi ide terhadap produk BNI terisi dan titik integrasinya ada di ERD.
- [ ] Semua bagian `TODO` di README terisi.
