import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/catatan_meteran.dart';

class StorageService {
  static const String _keyNomorMeteran = 'nomor_meteran';
  static const String _keyGolonganDaya = 'golongan_daya';
  static const String _keyMeteranAwal = 'meteran_awal';
  static const String _keyRiwayat = 'riwayat_meteran';

  Future<Map<String, dynamic>> muatPengaturan() async {

    final prefs = await SharedPreferences.getInstance();
    return {
      'nomorMeteran': prefs.getString(_keyNomorMeteran) ?? '14230987654',
      'golonganDaya': prefs.getString(_keyGolonganDaya) ?? '1.300 VA',
      'meteranAwal': prefs.getInt(_keyMeteranAwal) ?? 1000,
    };
  }

  Future<void> simpanPengaturan({
    required String nomorMeteran,
    required String golonganDaya,
    required int meteranAwal,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNomorMeteran, nomorMeteran);
    await prefs.setString(_keyGolonganDaya, golonganDaya);
    await prefs.setInt(_keyMeteranAwal, meteranAwal);
  }

  Future<List<CatatanMeteran>> muatRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRiwayat);
    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => CatatanMeteran.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> simpanRiwayat(List<CatatanMeteran> riwayat) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(riwayat.map((e) => e.toJson()).toList());
    await prefs.setString(_keyRiwayat, encoded);
  }

  Future<void> hapusRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRiwayat);
  }
}
