class CatatanMeteran {
  final String id;
  final String bulanTahun;
  final int meteranLalu;
  final int meteranIni;
  final int pemakaianKwh;
  final String golonganDaya;
  final int tarifPerKwh;
  final int estimasiTagihan;
  final bool isLonjakan;
  final double? rataRata3Bulan;

  CatatanMeteran({
    required this.id,
    required this.bulanTahun,
    required this.meteranLalu,
    required this.meteranIni,
    required this.pemakaianKwh,
    required this.golonganDaya,
    required this.tarifPerKwh,
    required this.estimasiTagihan,
    required this.isLonjakan,
    this.rataRata3Bulan,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'bulanTahun': bulanTahun,
    'meteranLalu': meteranLalu,
    'meteranIni': meteranIni,
    'pemakaianKwh': pemakaianKwh,
    'golonganDaya': golonganDaya,
    'tarifPerKwh': tarifPerKwh,
    'estimasiTagihan': estimasiTagihan,
    'isLonjakan': isLonjakan,
    'rataRata3Bulan': rataRata3Bulan,
  };

  factory CatatanMeteran.fromJson(Map<String, dynamic> json) {
    return CatatanMeteran(
      id: json['id'] as String,
      bulanTahun: json['bulanTahun'] as String,
      meteranLalu: json['meteranLalu'] as int,
      meteranIni: json['meteranIni'] as int,
      pemakaianKwh: json['pemakaianKwh'] as int,
      golonganDaya: json['golonganDaya'] as String,
      tarifPerKwh: json['tarifPerKwh'] as int,
      estimasiTagihan: json['estimasiTagihan'] as int,
      isLonjakan: json['isLonjakan'] as bool,
      rataRata3Bulan: (json['rataRata3Bulan'] as num?)?.toDouble(),
    );
  }
}
