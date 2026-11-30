# Product Brief · wondr Rekber

| Ringkasan | Isi |
| --- | --- |
| Tema | E-commerce (pembayaran aman jual-beli online) |
| Produk BNI yang dikembangkan | wondr by BNI, BNI Virtual Account |
| Jenis ide | Integrasi produk BNI yang sudah ada |
| Awalan tabel | `RKB_` |
| Role | `BUYER`, `SELLER`, `ADMIN` |

## Fitur usulan

wondr Rekber adalah layanan rekening bersama (escrow) di dalam wondr by BNI. Penjual membuat link transaksi untuk satu barang, pembeli membayar lewat BNI Virtual Account, dan dana ditahan BNI sampai pembeli menerima barang. Setelah pembeli konfirmasi (atau batas waktu konfirmasi lewat), dana diteruskan ke rekening BNI penjual. Jika ada masalah, pembeli mengajukan sengketa dan admin BNI memutuskan dana diteruskan ke penjual atau dikembalikan ke pembeli.

## Masalah dan pengguna

Jual-beli lewat media sosial dan marketplace kecil rawan penipuan: pembeli takut transfer duluan, penjual takut kirim barang duluan. Jasa rekber perorangan yang ada sekarang tidak diawasi bank dan juga rawan penipuan.

| Pengguna | Kebutuhan |
| --- | --- |
| Pembeli (`BUYER`) | Bayar dengan aman, uang kembali kalau barang tidak sampai atau tidak sesuai |
| Penjual (`SELLER`) | Kepastian pembeli sudah bayar sebelum kirim barang, dana cair otomatis ke rekening BNI |
| Admin BNI (`ADMIN`) | Memutus sengketa berdasarkan bukti, memantau dana yang ditahan |

## Fitur MVP

1. Login dengan role `BUYER`, `SELLER`, `ADMIN`.
2. Penjual membuat link rekber (nama barang, harga maksimal Rp50 juta, ongkir, biaya layanan).
3. Pembeli membuka link dan membayar lewat BNI Virtual Account dengan batas waktu bayar.
4. Dana yang masuk dicatat di buku besar escrow (`HOLD`).
5. Penjual mengisi kurir dan nomor resi sebelum batas waktu kirim.
6. Pembeli konfirmasi barang diterima, atau dana dilepas otomatis setelah batas waktu, lalu dana cair ke rekening BNI penjual (`RELEASE` + `FEE`).
7. Pembeli mengajukan sengketa dengan bukti; admin memutuskan `RELEASE` atau `REFUND`.
8. Riwayat perubahan status setiap transaksi (audit log).
