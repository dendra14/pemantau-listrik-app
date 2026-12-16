import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/listrik_controller.dart';
import '../widgets/grafik_pemakaian_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ListrikController _controller = ListrikController();
  final _nomorMeteranCtrl = TextEditingController();
  final _meteranAwalCtrl = TextEditingController();
  final _meteranIniCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _controller.muatData();
    if (!mounted) return;
    _nomorMeteranCtrl.text = _controller.nomorMeteran;
    _meteranAwalCtrl.text = _controller.meteranAwal.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    _nomorMeteranCtrl.dispose();
    _meteranAwalCtrl.dispose();
    _meteranIniCtrl.dispose();
    super.dispose();
  }

  void _tampilkanSnackBar(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: isError
            ? Colors.red.shade700
            : const Color(0xFF0F766E),
      ),
    );
  }

  Future<void> _handleSimpanPengaturan() async {
    final error = await _controller.simpanPengaturanMeteran(
      nomorBaru: _nomorMeteranCtrl.text,
      teksMeteranAwal: _meteranAwalCtrl.text,
    );
    if (!mounted) return;
    if (error != null) {
      _tampilkanSnackBar(error, isError: true);
    } else {
      _tampilkanSnackBar('Data meteran dan golongan daya berhasil disimpan.');
    }
  }

  Future<void> _handleCatatBulanan() async {
    final hasil = await _controller.catatMeteranBulanan(_meteranIniCtrl.text);
    if (!mounted || hasil == null) return;

    _meteranIniCtrl.clear();
    if (hasil.isLonjakan) {
      _tampilkanSnackBar(
        'Peringatan: Pemakaian ${hasil.pemakaianKwh} kWh melonjak >30% dari rata-rata 3 bulan (${hasil.rataRata3Bulan?.toStringAsFixed(1)} kWh)!',
        isError: true,
      );
    } else {
      _tampilkanSnackBar('Catatan meteran berhasil disimpan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final int? previewInput = int.tryParse(_meteranIniCtrl.text.trim());
        final bool validPreview =
            previewInput != null && previewInput >= _controller.meteranTerakhir;
        final int previewKwh = validPreview
            ? (previewInput - _controller.meteranTerakhir)
            : 0;
        final int previewTagihan = validPreview
            ? _controller.hitungTagihan(
                previewKwh,
                _controller.golonganTerpilih,
              )
            : 0;
        final double? rataRata3Bulan = _controller
            .hitungRataRata3BulanSebelumnya();
        final bool previewLonjakan =
            validPreview && _controller.cekLonjakan(previewKwh);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pemantau Listrik Rumah'),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'Opsi Pengujian',
                onSelected: (value) async {
                  if (value == 'simulasi') {
                    await _controller.muatSimulasiContohUji();
                    if (!mounted) return;
                    _meteranAwalCtrl.text = _controller.meteranAwal.toString();
                    _meteranIniCtrl.clear();
                    _tampilkanSnackBar(
                      'Simulasi 3 bulan (rata-rata 100 kWh) dimuat. Stand terakhir: 1300.',
                    );
                  } else if (value == 'reset') {
                    await _controller.resetSemuaData();
                    if (!mounted) return;
                    _meteranIniCtrl.clear();
                    _tampilkanSnackBar('Seluruh riwayat berhasil direset.');
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'simulasi',
                    child: Text('Isi Simulasi Rata-rata 100 kWh (3 Bulan)'),
                  ),
                  PopupMenuItem(
                    value: 'reset',
                    child: Text('Reset Semua Riwayat'),
                  ),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Data Meteran & Golongan Daya
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '1. Data Meteran & Golongan Daya',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _nomorMeteranCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'ID / Nomor Meteran',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey(_controller.golonganTerpilih),
                                    initialValue: _controller.golonganTerpilih,
                                    decoration: const InputDecoration(
                                      labelText: 'Golongan Daya',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    items: ListrikController.opsiGolongan
                                        .map(
                                          (g) => DropdownMenuItem(
                                            value: g,
                                            child: Text(
                                              '$g (${_controller.formatRupiah(_controller.ambilTarifPerKwh(g))}/kWh)',
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        _controller.ubahGolongan(val);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _meteranAwalCtrl,
                                    enabled: _controller.riwayat.isEmpty,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: InputDecoration(
                                      labelText: 'Stand Meter Awal (kWh)',
                                      helperText: _controller.riwayat.isEmpty
                                          ? 'Dipakai sebagai pembanding catatan pertama'
                                          : 'Terkunci karena riwayat sudah tercatat',
                                      border: const OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                FilledButton.icon(
                                  onPressed: _handleSimpanPengaturan,
                                  icon: const Icon(Icons.save_outlined),
                                  label: const Text('Simpan Pengaturan'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 2. Catat Angka Meteran Bulanan
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '2. Catat Angka Meteran Bulanan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Angka meteran bulan lalu: ${_controller.meteranTerakhir} kWh  •  Tarif aktif: ${_controller.formatRupiah(_controller.ambilTarifPerKwh(_controller.golonganTerpilih))}/kWh (+ PPJ 5%)',
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey(_controller.bulanTerpilih),
                                    initialValue: _controller.bulanTerpilih,
                                    decoration: const InputDecoration(
                                      labelText: 'Bulan',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    items: ListrikController.daftarBulan
                                        .map(
                                          (b) => DropdownMenuItem(
                                            value: b,
                                            child: Text(b),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        _controller.ubahBulan(val);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<int>(
                                    key: ValueKey(_controller.tahunTerpilih),
                                    initialValue: _controller.tahunTerpilih,
                                    decoration: const InputDecoration(
                                      labelText: 'Tahun',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    items: [2025, 2026, 2027]
                                        .map(
                                          (t) => DropdownMenuItem(
                                            value: t,
                                            child: Text('$t'),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        _controller.ubahTahun(val);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: _meteranIniCtrl,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (_) => setState(() {
                                      _controller.bersihkanError();
                                    }),
                                    decoration: const InputDecoration(
                                      labelText: 'Angka Meteran Bulan Ini',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_controller.pesanError != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.red.shade300,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _controller.pesanError!,
                                        style: TextStyle(
                                          color: Colors.red.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (validPreview) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: previewLonjakan
                                      ? Colors.orange.shade50
                                      : Colors.teal.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: previewLonjakan
                                        ? Colors.orange.shade300
                                        : Colors.teal.shade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Pemakaian: $previewKwh kWh',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Perkiraan Tagihan: ${_controller.formatRupiah(previewTagihan)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (rataRata3Bulan != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        previewLonjakan
                                            ? 'PERINGATAN LONJAKAN: Pemakaian ($previewKwh kWh) melebihi 30% di atas rata-rata 3 bulan (${rataRata3Bulan.toStringAsFixed(1)} kWh, batas ${(rataRata3Bulan * 1.3).toStringAsFixed(1)} kWh).'
                                            : 'Status normal terhadap rata-rata 3 bulan sebelumnya (${rataRata3Bulan.toStringAsFixed(1)} kWh).',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: previewLonjakan
                                              ? Colors.orange.shade900
                                              : Colors.teal.shade900,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: _handleCatatBulanan,
                                icon: const Icon(Icons.add_chart),
                                label: const Text('Catat & Hitung Tagihan'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3. Bonus: Grafik Pemakaian 12 Bulan
                    GrafikPemakaianCard(riwayat: _controller.riwayat),

                    const SizedBox(height: 16),

                    // 4. Riwayat Pemakaian & Peringatan Lonjakan
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  '4. Riwayat Pemakaian & Tagihan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (_controller.riwayat.isNotEmpty)
                                  TextButton.icon(
                                    onPressed: () async {
                                      await _controller.hapusCatatanTerakhir();
                                      if (!mounted) return;
                                      _tampilkanSnackBar(
                                        'Catatan terakhir dihapus.',
                                      );
                                    },
                                    icon: const Icon(Icons.undo, size: 18),
                                    label: const Text('Hapus Terakhir'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_controller.riwayat.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: Text(
                                    'Belum ada catatan meteran bulanan.',
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _controller.riwayat.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final item =
                                      _controller.riwayat[_controller
                                              .riwayat
                                              .length -
                                          1 -
                                          index];
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundColor: item.isLonjakan
                                          ? Colors.orange.shade100
                                          : Colors.teal.shade100,
                                      child: Icon(
                                        item.isLonjakan
                                            ? Icons.warning_amber_rounded
                                            : Icons.bolt,
                                        color: item.isLonjakan
                                            ? Colors.orange.shade800
                                            : Colors.teal.shade800,
                                      ),
                                    ),
                                    title: Text(
                                      '${item.bulanTahun} • ${item.pemakaianKwh} kWh (${_controller.formatRupiah(item.estimasiTagihan)})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Meteran: ${item.meteranLalu} → ${item.meteranIni} • ${item.golonganDaya} (${_controller.formatRupiah(item.tarifPerKwh)}/kWh + PPJ 5%)',
                                        ),
                                        if (item.isLonjakan)
                                          Text(
                                            'Peringatan Lonjakan (>30% di atas rata-rata 3 bulan: ${item.rataRata3Bulan?.toStringAsFixed(1)} kWh)',
                                            style: TextStyle(
                                              color: Colors.orange.shade900,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
