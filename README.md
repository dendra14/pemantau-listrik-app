# Pemantau Listrik Rumah (`pemantau_listrik_app`)

Aplikasi Flutter untuk mencatat angka meteran listrik bulanan, menghitung pemakaian kWh, memperkirakan tagihan listrik beserta Pajak Penerangan Jalan (PPJ) 5%, mendeteksi lonjakan pemakaian, serta menampilkan grafik pemakaian 12 bulan terakhir.

**Identitas Mahasiswa:**
- **Nama:** I Gede Ade Hendra Juniantara Putra
- **NIM:** 2401020074
- **Mata Kuliah:** Pemrograman Mobile

## Fitur Utama
1. Pengelolaan data ID/nomor meteran, golongan daya (`900 VA` dan `1.300 VA ke atas`), dan stand meter awal.
2. Pencatatan angka meteran bulanan dengan validasi anti-mundur (angka bulan ini tidak boleh lebih kecil dari bulan lalu).
3. Perhitungan pemakaian kWh otomatis dan estimasi tagihan (`Rp1.352/kWh` untuk 900 VA, `Rp1.445/kWh` untuk ≥ 1.300 VA, ditambah PPJ 5% dibulatkan ke rupiah terdekat).
4. Riwayat pemakaian bulanan yang tersimpan lokal menggunakan `shared_preferences` beserta peringatan otomatis jika pemakaian melonjak >30% di atas rata-rata 3 bulan sebelumnya.
5. **Bonus:** Grafik batang pemakaian hingga 12 bulan terakhir.

## Struktur Folder (`lib/`)
- `models/catatan_meteran.dart` — Model data dan serialisasi JSON.
- `services/storage_service.dart` — Layanan penyimpanan lokal (`SharedPreferences`).
- `controllers/listrik_controller.dart` — Logika bisnis, perhitungan tarif/PPJ, dan deteksi lonjakan.
- `widgets/grafik_pemakaian_card.dart` — Komponen grafik pemakaian 12 bulan.
- `screens/home_screen.dart` — Antarmuka utama aplikasi.
