# Riset CP1 — wondr Rekber: Rekening Bersama Terintegrasi BNI

Nov 29, 2026 · @makinul

## Project brief

wondr Rekber adalah fitur rekening bersama (escrow) di dalam wondr by BNI: dana pembeli ditahan BNI dan baru cair ke penjual setelah barang diterima.

| Elemen | Isi |
| --- | --- |
| Industri | Perbankan (dengan kasus penggunaan e-commerce) |
| Masalah | Jual beli online di luar marketplace (media sosial, WhatsApp, forum) tidak punya perlindungan dana; pembeli takut transfer duluan, penjual takut kirim duluan, dan rekber informal sering palsu |
| Target pengguna | Pembeli dan penjual perorangan/UMKM yang bertransaksi di media sosial; admin BNI yang menangani sengketa |
| Solusi | Link transaksi rekber dari wondr: pembeli bayar via VA, dana ditahan di rekening escrow BNI, dirilis setelah konfirmasi atau auto-release, refund bila gagal |
| Tujuan produk | Menurunkan risiko penipuan transaksi belanja, menambah fee-based income dan dana murah (escrow) bagi BNI, menarik nasabah baru lewat pembeli dari bank lain |
| Tujuan proyek (ALP) | MVP satu alur end-to-end: buat transaksi → bayar → kirim → konfirmasi → dana cair, plus sengketa sederhana dan dashboard admin |
| Scope MVP | Login/JWT + role (pembeli, penjual, admin), CRUD transaksi, simulasi pembayaran VA, input resi manual, konfirmasi/komplain, panel sengketa admin, dashboard analitik |
| Di luar scope | Integrasi nyata dengan core banking BNI dan API ekspedisi (disimulasikan/mock), KYC e-KTP sungguhan, notifikasi push, fitur katalog/marketplace |
| Teknologi | Node.js + Express, Oracle, React (web admin + penjual), React Native (mobile pembeli + penjual) |

## Riset masalah

Penipuan transaksi belanja online adalah modus scam yang paling banyak dilaporkan ke OJK, dan sebagian besar terjadi karena pembeli harus transfer langsung ke penjual yang tidak dikenal.

| Temuan | Angka | Sumber |
| --- | --- | --- |
| Laporan penipuan transaksi belanja ke IASC OJK | 62.999 laporan, rata-rata kerugian Rp16,97 juta per kasus (data hingga akhir Nov 2025) | [Bisnis.com](https://teknologi.bisnis.com/read/20251201/84/1933167/ojk-penipuan-modus-transaksi-belanja-merajalela-total-kerugian-rp111-triliun) |
| Posisi modus belanja online | Modus dengan laporan terbanyak, di atas fake call dan investasi bodong | [Fortune IDN](https://www.fortuneidn.com/finance/kerugian-dari-penipuan-capai-rp7-3-t-modus-transaksi-belanja-hingga-investasi-00-my5jv-f141kr/amp) |
| Total kerugian semua modus scam (IASC) | Rp9,1 triliun, >411.000 laporan (Nov 2024 – Des 2025) | [Katadata](https://katadata.co.id/amp/digital/fintech/6aba49763a193/pemerintah-dan-industri-bahas-penguatan-penanganan-penipuan-online) |
| Aduan rekening ke Komdigi | Jual-beli online jadi kategori aduan terbanyak, sekitar 35.000 laporan (1 Jan – 17 Sep 2026) | [Katadata](https://katadata.co.id/amp/digital/teknologi/6aba0e6d58f6e/kerugian-akibat-penipuan-online-rp-9-triliun-uang-kabur-dalam-hitungan-menit) |
| Paparan percobaan penipuan | 66% orang dewasa Indonesia pernah mengalami percobaan penipuan online (GASA 2025) | [Katadata](https://katadata.co.id/info/6ad4eb8b03e9b/saya-merasa-paling-bodoh-kala-pejabat-siber-jadi-korban-penipuan-online) |
| Pemulihan dana korban | Dana yang diblokir Rp724,1 miliar, yang kembali ke korban baru Rp204,3 miliar (hingga Jul 2026) | [Katadata](https://katadata.co.id/info/6ad4eb8b03e9b/saya-merasa-paling-bodoh-kala-pejabat-siber-jadi-korban-penipuan-online) |

**Insight utama**

- Setelah uang terkirim, peluang kembali kecil. Pencegahan (dana ditahan sebelum barang diterima) jauh lebih efektif daripada pemulihan.
- Rekber informal tidak menyelesaikan masalah. Jasa rekber perorangan di media sosial sering palsu atau tidak berizin; tanpa badan hukum dan izin transfer dana dari Bank Indonesia, operasinya bisa melanggar UU Transfer Dana ([Hukumonline](https://www.hukumonline.com/klinik/a/tips-jika-menjadi-korban-penipuan-rekber-lt62e7a5e9aad1a/)).
- Marketplace besar sudah punya escrow sendiri, tetapi transaksi di Instagram, TikTok, WhatsApp, Facebook Marketplace, dan forum jual beli (gadget bekas, akun game, tiket) tidak terlindungi.

**Kompetitor dan alternatif**

| Alternatif | Kelebihan | Kekurangan |
| --- | --- | --- |
| Rekber perorangan/komunitas | Murah, sudah dikenal di komunitas | Rawan rekber palsu, tidak diawasi OJK/BI, dana tidak dijamin |
| Escrow marketplace (Shopee, Tokopedia) | Proses sengketa matang | Hanya untuk transaksi di platform itu; penjual harus buka toko |
| COD | Pembeli lihat barang dulu | Risiko di penjual (barang ditolak), terbatas wilayah |
| Escrow korporat bank | Aman, diawasi | Untuk transaksi besar B2B, manual, tidak cocok untuk ritel |

Celah yang diisi wondr Rekber: escrow ritel yang diawasi bank, bisa dipakai untuk transaksi di platform mana pun, cukup lewat link.

## Integrasi dengan produk BNI

wondr Rekber dirancang sebagai fitur baru di wondr by BNI, bukan aplikasi terpisah, sehingga langsung menjangkau basis pengguna wondr yang besar dan terus tumbuh.

- **Basis pengguna:** wondr mencapai 16,6 juta pengguna per September 2026, naik 58% YoY ([Kontan](https://keuangan.kontan.co.id/news/transaksi-wondr-by-bni-tembus-rp-1774-triliun-naik-25-hingga-september-2026)). BNI juga sedang memindahkan seluruh nasabah BNI Mobile Banking ke wondr hingga Desember 2026 ([Bisnis.com](https://finansial.bisnis.com/read/20261109/90/2019733/bni-bbni-tutup-layanan-mobile-banking-pada-desember-2026-nasabah-dialihkan-ke-wondr)).
- **Akuisisi nasabah baru:** 54% pengguna wondr adalah nasabah baru BNI ([Kontan](https://keuangan.kontan.co.id/news/pengguna-wondr-by-bni-tembus-151-juta-hingga-akhir-juni-2026)). Pembeli dari bank lain yang membayar rekber bisa diarahkan membuka rekening BNI.
- **Fee-based income:** fee rekber menambah pendapatan berbasis jasa, yang menurut BNI ikut ditopang pertumbuhan wondr ([Fortune IDN](https://www.fortuneidn.com/tech/transaksi-wondr-naik-110-dari-15-juta-pengguna-sokong-fee-based-bni-00-ccw2k-z3pmtj)).

| Produk BNI existing | Peran di wondr Rekber |
| --- | --- |
| [wondr by BNI](https://keuangan.kontan.co.id/news/transaksi-wondr-by-bni-tembus-rp-1774-triliun-naik-25-hingga-september-2026) | Tempat fitur: penjual membuat link, pembeli membayar, kedua pihak konfirmasi dengan PIN/biometrik |
| Virtual Account BNI / QRIS | Kanal pembayaran pembeli, termasuk dari bank lain |
| Rekening penampungan (escrow) BNI | Tempat dana ditahan selama transaksi berjalan |
| [wondr Merchant](https://finansial.bisnis.com/read/20260824/90/1998611/bni-luncurkan-wondr-merchant-settlement-dana-hingga-lima-kali-sehari) (diluncurkan 21 Agu 2026) | Penjual UMKM yang sudah jadi merchant bisa menerima pencairan rekber ke akun merchant-nya |
| KYC rekening BNI | Identitas penjual dan pembeli sudah terverifikasi, jadi tidak perlu KYC ulang |

Untuk MVP ALP, semua integrasi di atas disimulasikan lewat mock API di backend Express (VA dummy, saldo escrow di tabel Oracle).

## Persona & empathy map

Dua persona utama berikut masih berupa hipotesis dari riset sekunder; validasi dengan wawancara 5–8 calon pengguna sebelum CP1 dikumpulkan.

**Persona 1 — Raka, pembeli (24 tahun, karyawan swasta, Jakarta)**

- Sering membeli gadget bekas dan tiket konser lewat Instagram, X, dan grup Facebook.
- Pernah tertipu Rp3 juta saat membeli HP bekas; penjual memblokir setelah transfer.
- Tujuan: dapat barang sesuai foto tanpa takut uang hilang.
- Frustrasi: tidak tahu mana rekber yang asli, malas cek rekening penjual satu per satu.

**Persona 2 — Sari, penjual UMKM (31 tahun, jualan skincare dan tas via Instagram & WhatsApp, Bandung)**

- 30–50 pesanan per bulan, nasabah BNI, belum buka toko di marketplace karena potongan biaya.
- Banyak calon pembeli batal karena takut transfer ke akun yang belum dikenal.
- Tujuan: pembeli baru langsung percaya, dana cepat cair.
- Frustrasi: diminta COD, atau pembeli minta barang dikirim dulu.

**Persona pendukung — Dimas, admin sengketa BNI:** butuh satu layar berisi kronologi transaksi, bukti dari kedua pihak, dan tombol keputusan rilis/refund.

| Empathy map | Raka (pembeli) | Sari (penjual) |
| --- | --- | --- |
| Says | “Ada rekber nggak? Takut ketipu.” | “Aman kok kak, sudah banyak testimoni.” |
| Thinks | Testimoni bisa palsu; kalau ketipu, uangnya tidak kembali | Pembeli ini serius atau cuma nanya-nanya |
| Does | Cek ulasan, minta video barang, kadang batal beli | Kirim foto testimoni, tawarkan COD, terima risiko |
| Feels | Cemas saat transfer ke orang asing | Kesal ketika pembeli ragu atau membatalkan |
| Pain | Takut penipuan, rekber palsu, proses lapor ribet | Kehilangan penjualan, risiko barang dikirim tapi tidak dibayar |
| Gain | Dana aman sampai barang diterima, refund otomatis | Kepercayaan instan dari “dijamin BNI”, dana pasti cair |

## User journey

&#91;embedded content: user journey pembeli · sebelum vs sesudah wondr Rekber\]

Titik paling rawan di journey lama adalah langkah transfer: setelah itu pembeli tidak punya kendali. Di journey baru, dana baru berpindah ke penjual setelah pembeli konfirmasi, auto-release, atau keputusan sengketa.

## Problem statement & value proposition

**Problem statement (format POV)**

- Raka, pembeli di media sosial, **butuh** cara membayar penjual yang belum dikenal tanpa risiko kehilangan uang, **karena** setelah transfer langsung, uang yang hilang hampir tidak pernah kembali.
- Sari, penjual UMKM, **butuh** cara membuat pembeli baru langsung percaya, **karena** banyak pesanan batal hanya karena pembeli takut ditipu.

**How might we:** Bagaimana kita bisa membuat transaksi antara dua orang asing di media sosial seaman belanja di marketplace, tanpa memaksa penjual pindah ke marketplace?

**Value proposition**

> Untuk pembeli dan penjual yang bertransaksi di luar marketplace, wondr Rekber adalah rekening bersama resmi BNI yang menahan dana sampai barang diterima. Berbeda dengan rekber perorangan, dananya diawasi OJK dan dikelola bank, dan pembayaran bisa dari bank mana pun cukup lewat satu link.

| Untuk | Pain reliever | Gain creator |
| --- | --- | --- |
| Pembeli | Dana ditahan BNI; refund otomatis jika barang tidak dikirim | Belanja dari penjual mana pun dengan rasa aman |
| Penjual | Barang baru dikirim setelah dana terkunci; auto-release mencegah pembeli “menggantung” | Lencana “Dijamin BNI” menaikkan konversi; dana cair ke rekening BNI |
| BNI | Mengurangi rekening BNI yang dipakai untuk penipuan | Fee-based income, dana escrow, nasabah baru |

## Rencana wireframe & user testing

Wireframe low-fidelity mencakup 9 layar mobile dan 3 layar web. Uji ke minimal 5 orang (3 pembeli, 2 penjual), lalu catat feedback dan revisi sebelum pengumpulan.

| Kanal | Layar | Pengguna |
| --- | --- | --- |
| Mobile | Login | Semua |
| Mobile | Beranda rekber (daftar transaksi + status) | Pembeli, penjual |
| Mobile | Buat transaksi (nama barang, harga, foto, ongkir, batas kirim) | Penjual |
| Mobile | Bagikan link/QR transaksi | Penjual |
| Mobile | Detail transaksi + bayar (VA simulasi) | Pembeli |
| Mobile | Input nomor resi | Penjual |
| Mobile | Konfirmasi diterima / ajukan komplain | Pembeli |
| Mobile | Form komplain + upload bukti | Pembeli |
| Mobile | Riwayat & detail pencairan dana | Penjual |
| Web | Dashboard analitik (jumlah transaksi, nilai escrow, tingkat sengketa) | Admin |
| Web | Daftar & detail sengketa + tombol rilis/refund | Admin |
| Web | Manajemen transaksi penjual (tabel + filter) | Penjual |

**Skenario uji (tugas yang diminta ke responden)**

1. Sebagai penjual, buat transaksi rekber untuk HP bekas Rp2.500.000 dan bagikan link-nya.
2. Sebagai pembeli, buka link tersebut lalu bayar.
3. Sebagai penjual, input nomor resi.
4. Sebagai pembeli, ajukan komplain karena barang tidak sesuai.
5. Ceritakan: di titik mana Anda ragu atau bingung?

**Template catatan feedback**

| Responden | Peran | Tugas | Berhasil? | Temuan | Revisi |
| --- | --- | --- | --- | --- | --- |
| R1 |  |  |  |  |  |
| R2 |  |  |  |  |  |
| R3 |  |  |  |  |  |
| R4 |  |  |  |  |  |
| R5 |  |  |  |  |  |

Pertanyaan validasi tambahan: berapa fee yang wajar menurut responden (flat vs persentase), dan berapa hari batas auto-release yang terasa adil?

## Fitur MVP & acceptance criteria

MVP terdiri dari 8 fitur yang bersama-sama membentuk satu alur end-to-end dan memenuhi syarat minimum ALP (CRUD, login/JWT + role, validasi, dashboard, testing, deployment).

| ID | Fitur | Acceptance criteria |
| --- | --- | --- |
| F1 | Autentikasi & role | Login mengembalikan JWT; endpoint ditolak (401/403) tanpa token atau role yang sesuai; tiga role: buyer, seller, admin |
| F2 | Buat & kelola transaksi (CRUD) | Penjual bisa membuat, melihat, mengubah (hanya saat status PENDING\_PAYMENT), dan membatalkan transaksi; harga wajib > 0 dan ≤ Rp50 juta; link unik terbentuk |
| F3 | Pembayaran simulasi VA | Pembeli melihat nomor VA dummy; endpoint callback mengubah status ke HELD; callback ganda tidak menambah saldo dua kali (idempotent) |
| F4 | Input resi | Hanya penjual pemilik transaksi, hanya saat HELD; status berubah ke SHIPPED; resi wajib diisi |
| F5 | Konfirmasi & auto-release | Pembeli klik terima → RELEASED dan saldo escrow berpindah ke penjual; job terjadwal merilis otomatis setelah N hari tanpa komplain |
| F6 | Auto-refund & kedaluwarsa | Tidak dibayar 24 jam → EXPIRED; HELD tanpa resi lewat batas kirim → REFUNDED |
| F7 | Komplain & sengketa | Pembeli bisa komplain saat SHIPPED dengan deskripsi + bukti; admin memutuskan rilis atau refund; semua perubahan status tercatat di audit log |
| F8 | Dashboard analitik | Admin melihat jumlah transaksi per status, total dana ditahan, nilai transaksi per minggu, dan rasio sengketa; penjual melihat ringkasan penjualannya |

Kriteria lintas fitur: perpindahan status hanya mengikuti state machine (PENDING\_PAYMENT → HELD → SHIPPED → RELEASED, dengan cabang EXPIRED, REFUNDED, DISPUTED); input divalidasi di backend; API terdokumentasi (Swagger/Postman).

## Prioritized backlog (MoSCoW)

Fitur Must membentuk demo end-to-end; Should dikerjakan jika sprint 2 selesai tepat waktu; Could dan Won't disebut saat pitching sebagai roadmap.

| Prioritas | User story | Fitur |
| --- | --- | --- |
| Must | Sebagai pengguna, saya ingin login agar data transaksi saya aman | F1 |
| Must | Sebagai penjual, saya ingin membuat transaksi rekber dan membagikan link-nya | F2 |
| Must | Sebagai pembeli, saya ingin membayar lewat VA agar dana ditahan bank | F3 |
| Must | Sebagai penjual, saya ingin menginput resi agar pembeli tahu barang sudah dikirim | F4 |
| Must | Sebagai pembeli, saya ingin mengonfirmasi penerimaan agar dana cair ke penjual | F5 |
| Must | Sebagai admin, saya ingin melihat dashboard transaksi dan dana escrow | F8 |
| Should | Sebagai pembeli, saya ingin mengajukan komplain dengan bukti | F7 |
| Should | Sebagai admin, saya ingin memutuskan sengketa (rilis/refund) | F7 |
| Should | Sebagai pembeli, saya ingin refund otomatis jika penjual tidak mengirim | F6 |
| Could | Validasi resi otomatis lewat API ekspedisi (mock) | — |
| Could | Rating penjual dan pembeli setelah transaksi | — |
| Could | Notifikasi email/push setiap perubahan status | — |
| Won't (MVP) | Integrasi core banking BNI asli, KYC e-KTP, refund sebagian, retur barang | — |

## Sprint plan & pembagian peran

Rencana disusun dalam 4 sprint satu minggu. Tanggal pasti mengikuti jadwal ALP dari Hacktiv8; sesuaikan sebelum dikumpulkan.

| Sprint | Fokus | Output |
| --- | --- | --- |
| Sprint 0 (CP1) | Design thinking, wireframe, user testing, skema database | Dokumen ini, wireframe revisi, ERD Oracle |
| Sprint 1 | Fondasi: auth + role, CRUD transaksi, setup Oracle, layar login & buat transaksi | F1, F2 berjalan di web & mobile |
| Sprint 2 | Alur dana: pembayaran VA simulasi, input resi, konfirmasi, auto-release/refund | F3–F6, satu alur end-to-end bisa didemokan |
| Sprint 3 | Sengketa, dashboard analitik, testing, deployment, dokumentasi API, latihan pitching | F7, F8, unit/integration test, live demo |

| Peran | Tanggung jawab utama |
| --- | --- |
| Backend (Node.js + Express + Oracle) | Skema database, state machine transaksi, REST API, JWT + role, scheduler auto-release, dokumentasi API |
| Frontend web (React) | Dashboard admin, panel sengketa, halaman transaksi penjual |
| Frontend mobile (React Native) | Alur pembeli & penjual: buat link, bayar, input resi, konfirmasi/komplain |
| Anggota ke-4: UI/UX + QA + koordinasi | Wireframe, user testing, test case, risk register, laporan akhir, scrum master |

Ritme Scrum: sprint planning di awal minggu, daily standup 15 menit, sprint review + retro di akhir minggu.

## Risk register

Risiko terbesar untuk proyek adalah alur dana yang rumit (state machine + scheduler), jadi alur ini dikerjakan paling awal di Sprint 2.

| ID | Risiko | Kategori | Kemungkinan | Dampak | Mitigasi |
| --- | --- | --- | --- | --- | --- |
| R1 | State machine transaksi bug (status lompat, saldo dobel) | Teknis | Sedang | Tinggi | Validasi transisi terpusat di satu service, transaksi database (commit/rollback), unit test tiap transisi |
| R2 | Setup Oracle dan koneksi Node.js lambat | Teknis | Tinggi | Sedang | Siapkan Oracle (Docker/cloud) di Sprint 0, satu orang jadi penanggung jawab |
| R3 | Scope melebar (marketplace, rating, notifikasi) | Proyek | Tinggi | Sedang | Pegang backlog MoSCoW; fitur Could hanya setelah Must selesai |
| R4 | Integrasi web, mobile, dan API tidak sinkron | Teknis | Sedang | Tinggi | Kontrak API (Swagger) disepakati di awal Sprint 1; mock data untuk frontend |
| R5 | Anggota berhalangan / beban tidak merata | Tim | Sedang | Sedang | Daily standup, task board, pair programming untuk bagian kritis |
| R6 | Deployment gagal menjelang demo | Teknis | Sedang | Tinggi | Deploy awal di akhir Sprint 2, siapkan video demo sebagai cadangan |
| R7 | Panel mempertanyakan aspek regulasi (izin escrow, marketplace) | Bisnis | Sedang | Sedang | Posisikan sebagai fitur layanan keuangan BNI (bukan marketplace); siapkan slide regulasi |
| R8 | Celah keamanan (akses transaksi milik orang lain) | Keamanan | Sedang | Tinggi | Cek kepemilikan di setiap endpoint, role-based middleware, validasi input, hash password |

## Sumber

Semua sumber dikutip langsung di tabel pada bagian di atas (Riset masalah dan Integrasi dengan produk BNI). Data diakses 29 November 2026.
