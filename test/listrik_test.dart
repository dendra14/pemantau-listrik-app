import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pemantau_listrik_app/controllers/listrik_controller.dart';
import 'package:pemantau_listrik_app/models/catatan_meteran.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('CatatanMeteran bisa diubah ke JSON dan kembali lagi', () {
    final catatan = CatatanMeteran(
      id: '1',
      bulanTahun: 'Jan 2027',
      meteranLalu: 1000,
      meteranIni: 1120,
      pemakaianKwh: 120,
      golonganDaya: '1.300 VA',
      tarifPerKwh: 1445,
      estimasiTagihan: 182070,
      isLonjakan: false,
    );

    final copy = CatatanMeteran.fromJson(catatan.toJson());
    expect(copy.bulanTahun, 'Jan 2027');
    expect(copy.pemakaianKwh, 120);
    expect(copy.estimasiTagihan, 182070);
    expect(copy.isLonjakan, isFalse);
  });

  test('Tarif 1.300 VA 120 kWh = Rp182.070 dan 900 VA 100 kWh = Rp141.960', () {
    final controller = ListrikController();
    expect(controller.hitungTagihan(120, '1.300 VA'), 182070);
    expect(controller.formatRupiah(182070), 'Rp182.070');
    expect(controller.hitungTagihan(100, '900 VA'), 141960);
    expect(controller.formatRupiah(141960), 'Rp141.960');
  });

  test('Deteksi lonjakan: 135 kWh peringatan, 125 kWh normal', () async {
    final controller = ListrikController();
    await controller.muatSimulasiContohUji();

    expect(controller.hitungRataRata3BulanSebelumnya(), 100.0);
    expect(controller.cekLonjakan(125), isFalse);
    expect(controller.cekLonjakan(135), isTrue);

    final hasil = await controller.catatMeteranBulanan('1435');
    expect(hasil, isNotNull);
    expect(hasil!.pemakaianKwh, 135);
    expect(hasil.isLonjakan, isTrue);
  });

  test(
    'Angka meteran lebih kecil dari bulan lalu ditolak & data persisten',
    () async {
      final controller = ListrikController();
      await controller.muatData();

      final pertama = await controller.catatMeteranBulanan('1120');
      expect(pertama, isNotNull);
      expect(pertama!.estimasiTagihan, 182070);

      final mundur = await controller.catatMeteranBulanan('1100');
      expect(mundur, isNull);
      expect(controller.pesanError, contains('Ditolak'));

      final reloaded = ListrikController();
      await reloaded.muatData();
      expect(reloaded.riwayat.length, 1);
      expect(reloaded.riwayat.first.estimasiTagihan, 182070);
    },
  );
}
