import 'package:flutter/foundation.dart';

import '../models/catatan_meteran.dart';
import '../services/storage_service.dart';

class ListrikController extends ChangeNotifier {
  final StorageService _storage = StorageService();

  static const List<String> opsiGolongan = [
    '900 VA',
    '1.300 VA',
    '2.200 VA',
    '3.500 VA ke atas',
  ];

  static const List<String> daftarBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String nomorMeteran = '14230987654';
  String golonganTerpilih = '1.300 VA';
  int meteranAwal = 1000;
  String bulanTerpilih = 'Des';
  int tahunTerpilih = 2026;

  List<CatatanMeteran> riwayat = [];
  String? pesanError;
  bool isLoading = true;

  int get meteranTerakhir =>
      riwayat.isEmpty ? meteranAwal : riwayat.last.meteranIni;

  int ambilTarifPerKwh(String golongan) {
    return golongan == '900 VA' ? 1352 : 1445;
  }

  int hitungTagihan(int pemakaianKwh, String golongan) {
    final tarif = ambilTarifPerKwh(golongan);
    final totalDenganPpj = (pemakaianKwh * tarif) * 1.05;
    return totalDenganPpj.round();
  }

  double? hitungRataRata3BulanSebelumnya() {
    if (riwayat.length < 3) return null;
    final tigaTerakhir = riwayat.sublist(riwayat.length - 3);
    final total = tigaTerakhir.fold<int>(
      0,
      (sum, item) => sum + item.pemakaianKwh,
    );
    return total / 3.0;
  }

  bool cekLonjakan(int pemakaianKwh) {
    final rataRata = hitungRataRata3BulanSebelumnya();
    if (rataRata == null) return false;
    return pemakaianKwh > (rataRata * 1.3);
  }

  String formatRupiah(int nominal) {
    final teks = nominal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < teks.length; i++) {
      final posisiDariBelakang = teks.length - i;
      buffer.write(teks[i]);
      if (posisiDariBelakang > 1 && posisiDariBelakang % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }

  Future<void> muatData() async {
    isLoading = true;
    notifyListeners();

    final pengaturan = await _storage.muatPengaturan();
    nomorMeteran = pengaturan['nomorMeteran'] as String;
    golonganTerpilih = pengaturan['golonganDaya'] as String;
    meteranAwal = pengaturan['meteranAwal'] as int;
    riwayat = await _storage.muatRiwayat();

    isLoading = false;
    notifyListeners();
  }

  void ubahGolongan(String golongan) {
    golonganTerpilih = golongan;
    notifyListeners();
  }

  void ubahBulan(String bulan) {
    bulanTerpilih = bulan;
    notifyListeners();
  }

  void ubahTahun(int tahun) {
    tahunTerpilih = tahun;
    notifyListeners();
  }

  void bersihkanError() {
    if (pesanError != null) {
      pesanError = null;
      notifyListeners();
    }
  }

  Future<String?> simpanPengaturanMeteran({
    required String nomorBaru,
    required String teksMeteranAwal,
  }) async {
    final awalBaru = int.tryParse(teksMeteranAwal.trim());
    if (awalBaru == null || awalBaru < 0) {
      return 'Angka meteran awal tidak valid.';
    }

    nomorMeteran = nomorBaru.trim();
    meteranAwal = awalBaru;
    pesanError = null;

    await _storage.simpanPengaturan(
      nomorMeteran: nomorMeteran,
      golonganDaya: golonganTerpilih,
      meteranAwal: meteranAwal,
    );

    notifyListeners();
    return null;
  }

  Future<CatatanMeteran?> catatMeteranBulanan(String teksMeteranIni) async {
    final inputIni = int.tryParse(teksMeteranIni.trim());
    if (inputIni == null) {
      pesanError = 'Masukkan angka meteran bulan ini dalam bentuk angka.';
      notifyListeners();
      return null;
    }

    final meteranLalu = meteranTerakhir;
    if (inputIni < meteranLalu) {
      pesanError =
          'Ditolak: Angka meteran bulan ini ($inputIni) tidak boleh lebih kecil dari bulan lalu ($meteranLalu).';
      notifyListeners();
      return null;
    }

    final pemakaian = inputIni - meteranLalu;
    final tarif = ambilTarifPerKwh(golonganTerpilih);
    final tagihan = hitungTagihan(pemakaian, golonganTerpilih);
    final rataRata3Bulan = hitungRataRata3BulanSebelumnya();
    final isLonjakan = cekLonjakan(pemakaian);

    final catatanBaru = CatatanMeteran(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      bulanTahun: '$bulanTerpilih $tahunTerpilih',
      meteranLalu: meteranLalu,
      meteranIni: inputIni,
      pemakaianKwh: pemakaian,
      golonganDaya: golonganTerpilih,
      tarifPerKwh: tarif,
      estimasiTagihan: tagihan,
      isLonjakan: isLonjakan,
      rataRata3Bulan: rataRata3Bulan,
    );

    riwayat = [...riwayat, catatanBaru];
    await _storage.simpanRiwayat(riwayat);

    pesanError = null;
    final idxBulan = daftarBulan.indexOf(bulanTerpilih);
    if (idxBulan == 11) {
      bulanTerpilih = daftarBulan[0];
      tahunTerpilih += 1;
    } else {
      bulanTerpilih = daftarBulan[idxBulan + 1];
    }

    notifyListeners();
    return catatanBaru;
  }

  Future<void> hapusCatatanTerakhir() async {
    if (riwayat.isEmpty) return;
    riwayat = [...riwayat]..removeLast();
    await _storage.simpanRiwayat(riwayat);
    pesanError = null;
    notifyListeners();
  }

  Future<void> muatSimulasiContohUji() async {
    const awal = 1000;
    const golongan = '1.300 VA';
    final tarif = ambilTarifPerKwh(golongan);
    final tagihan100 = hitungTagihan(100, golongan);

    riwayat = [
      CatatanMeteran(
        id: 'sim-1',
        bulanTahun: 'Sep 2026',
        meteranLalu: 1000,
        meteranIni: 1100,
        pemakaianKwh: 100,
        golonganDaya: golongan,
        tarifPerKwh: tarif,
        estimasiTagihan: tagihan100,
        isLonjakan: false,
      ),
      CatatanMeteran(
        id: 'sim-2',
        bulanTahun: 'Okt 2026',
        meteranLalu: 1100,
        meteranIni: 1200,
        pemakaianKwh: 100,
        golonganDaya: golongan,
        tarifPerKwh: tarif,
        estimasiTagihan: tagihan100,
        isLonjakan: false,
      ),
      CatatanMeteran(
        id: 'sim-3',
        bulanTahun: 'Nov 2026',
        meteranLalu: 1200,
        meteranIni: 1300,
        pemakaianKwh: 100,
        golonganDaya: golongan,
        tarifPerKwh: tarif,
        estimasiTagihan: tagihan100,
        isLonjakan: false,
      ),
    ];

    golonganTerpilih = golongan;
    meteranAwal = awal;
    bulanTerpilih = 'Des';
    tahunTerpilih = 2026;
    pesanError = null;

    await _storage.simpanPengaturan(
      nomorMeteran: nomorMeteran,
      golonganDaya: golongan,
      meteranAwal: awal,
    );
    await _storage.simpanRiwayat(riwayat);
    notifyListeners();
  }

  Future<void> resetSemuaData() async {
    await _storage.hapusRiwayat();
    riwayat = [];
    pesanError = null;
    notifyListeners();
  }
}
