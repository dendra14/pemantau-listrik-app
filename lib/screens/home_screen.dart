import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/listrik_controller.dart';
import '../models/catatan_meteran.dart';
import '../widgets/grafik_pemakaian_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _bgColor = Color(0xFFF5F6F3);
  static const _heroDark = Color(0xFF1A2A26);
  static const _heroTeal = Color(0xFF10423B);
  static const _primary = Color(0xFF0F766E);
  static const _primarySoft = Color(0xFFE7F4F1);
  static const _inputFill = Color(0xFFF2F4F2);
  static const _hairline = Color(0xFFEEF1EE);
  static const _textPrimary = Color(0xFF17211E);
  static const _textMuted = Color(0xFF6B7773);
  static const _warning = Color(0xFFEA580C);
  static const _warningSoft = Color(0xFFFFF1E7);

  static const _softShadow = [
    BoxShadow(color: Color(0x0B152420), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x05152420), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const _dockShadow = [
    BoxShadow(color: Color(0x14152420), blurRadius: 24, offset: Offset(0, 8)),
  ];

  final ListrikController _controller = ListrikController();
  final _nomorMeteranCtrl = TextEditingController();
  final _meteranAwalCtrl = TextEditingController();
  final _meteranIniCtrl = TextEditingController();

  int _tabIndex = 0;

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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          backgroundColor: isError ? Colors.red.shade700 : _heroDark,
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
      _tampilkanSnackBar('Pengaturan meteran berhasil disimpan.');
    }
  }

  Future<void> _handleCatatBulanan() async {
    final hasil = await _controller.catatMeteranBulanan(_meteranIniCtrl.text);
    if (!mounted || hasil == null) return;

    _meteranIniCtrl.clear();
    setState(() => _tabIndex = 0);

    if (hasil.isLonjakan) {
      _tampilkanSnackBar(
        'Lonjakan terdeteksi: ${hasil.pemakaianKwh} kWh (>30% dari rata-rata ${hasil.rataRata3Bulan?.toStringAsFixed(1)} kWh).',
        isError: true,
      );
    } else {
      _tampilkanSnackBar(
        '${hasil.bulanTahun} tersimpan • ${_controller.formatRupiah(hasil.estimasiTagihan)}',
      );
    }
  }

  Future<void> _handleSimulasi() async {
    await _controller.muatSimulasiContohUji();
    if (!mounted) return;
    _meteranAwalCtrl.text = _controller.meteranAwal.toString();
    _meteranIniCtrl.clear();
    setState(() => _tabIndex = 0);
    _tampilkanSnackBar(
      'Simulasi 3 bulan (rata-rata 100 kWh) siap. Stand terakhir: 1300.',
    );
  }

  Future<void> _konfirmasiReset() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset semua riwayat?'),
        content: const Text(
          'Semua catatan bulanan akan dihapus dan stand meter awal bisa diubah kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;
    await _controller.resetSemuaData();
    if (!mounted) return;
    _meteranIniCtrl.clear();
    _meteranAwalCtrl.text = _controller.meteranAwal.toString();
    setState(() => _tabIndex = 0);
    _tampilkanSnackBar('Seluruh riwayat berhasil direset.');
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    String? helper,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
      filled: true,
      fillColor: _inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _primary, width: 1.4),
      ),
    );
  }

  BoxDecoration _softCard({double radius = 22}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: _softShadow,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Scaffold(
            backgroundColor: _bgColor,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final Widget currentPage = switch (_tabIndex) {
          0 => _buildBerandaTab(),
          1 => _buildCatatTab(),
          2 => _buildGrafikTab(),
          _ => _buildMeteranTab(),
        };

        return Scaffold(
          backgroundColor: _bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.025),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey('tab-$_tabIndex'),
                      child: currentPage,
                    ),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: _buildFloatingNavBar(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingNavBar() {
    const items = [
      (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Beranda'),
      (
        icon: Icons.edit_note_outlined,
        active: Icons.edit_note_rounded,
        label: 'Catat',
      ),
      (
        icon: Icons.bar_chart_outlined,
        active: Icons.bar_chart_rounded,
        label: 'Grafik',
      ),
      (
        icon: Icons.speed_outlined,
        active: Icons.speed_rounded,
        label: 'Meteran',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: _dockShadow,
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final selected = _tabIndex == i;
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => setState(() => _tabIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? _heroDark : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? item.active : item.icon,
                        size: 21,
                        color: selected ? Colors.white : _textMuted,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected ? Colors.white : _textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBerandaTab() {
    final CatatanMeteran? latest = _controller.riwayat.isEmpty
        ? null
        : _controller.riwayat.last;
    final double? rataRata3Bulan = _controller.hitungRataRata3BulanSebelumnya();
    final terbaru3 = _controller.riwayat.reversed.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(latest),
        const SizedBox(height: 20),
        _buildHeroCard(latest),
        const SizedBox(height: 16),
        _buildProgressCard(latest, rataRata3Bulan),
        const SizedBox(height: 24),
        const Text(
          'Aksi Cepat',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 14),
        _buildQuickActions(),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat Terbaru',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _tabIndex = 2),
              style: TextButton.styleFrom(
                foregroundColor: _primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Lihat Semua',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (terbaru3.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
            decoration: _softCard(),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: _primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 28,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada catatan bulanan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: _textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Catat angka meteran pertama atau muat simulasi untuk melihat tren pemakaian.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _textMuted,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _heroDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  onPressed: () => setState(() => _tabIndex = 1),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Catat Bulan Pertama'),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: _softCard(),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(terbaru3.length, (i) {
                final item = terbaru3[i];
                return Column(
                  children: [
                    _buildRiwayatRow(item),
                    if (i != terbaru3.length - 1)
                      const Divider(
                        height: 1,
                        indent: 68,
                        endIndent: 16,
                        color: _hairline,
                      ),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(CatatanMeteran? latest) {
    final adaLonjakan = latest?.isLonjakan == true;
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Bulanan',
                style: TextStyle(
                  fontSize: 12.5,
                  color: _textMuted,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2),
              Text(
                'Pemantau Listrik Rumah',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                  letterSpacing: -0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: _softShadow,
              ),
              child: IconButton(
                tooltip: 'Status Pemakaian',
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: _textPrimary,
                  size: 21,
                ),
                onPressed: () {
                  if (latest == null) {
                    _tampilkanSnackBar(
                      'Belum ada catatan. Mulai dari menu Catat untuk bulan pertama.',
                    );
                  } else if (adaLonjakan) {
                    _tampilkanSnackBar(
                      'Waspada: ${latest.bulanTahun} melonjak ke ${latest.pemakaianKwh} kWh (>30% rata-rata 3 bulan).',
                      isError: true,
                    );
                  } else {
                    _tampilkanSnackBar(
                      'Pemakaian ${latest.bulanTahun} normal (${latest.pemakaianKwh} kWh).',
                    );
                  }
                },
              ),
            ),
            if (adaLonjakan)
              Positioned(
                right: 11,
                top: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _warning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: _heroDark,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.bolt_rounded,
            color: Color(0xFF5EEAD4),
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(CatatanMeteran? latest) {
    final periode =
        latest?.bulanTahun ??
        '${_controller.bulanTerpilih} ${_controller.tahunTerpilih}';
    final nominal = latest != null
        ? _controller.formatRupiah(latest.estimasiTagihan)
        : 'Rp0';
    final subInfo = latest != null
        ? 'Stand ${latest.meteranLalu} → ${latest.meteranIni} • ${latest.golonganDaya}'
        : 'Stand awal ${_controller.meteranTerakhir} kWh • ${_controller.golonganTerpilih}';
    final pemakaianText = latest != null
        ? '${latest.pemakaianKwh} kWh'
        : '0 kWh';
    final statusLonjakan = latest?.isLonjakan == true;
    final statusText = latest == null
        ? 'Siap Catat'
        : (statusLonjakan ? 'Lonjakan' : 'Normal');

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_heroDark, _heroTeal],
        ),
        boxShadow: [
          BoxShadow(
            color: _heroDark.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -45,
              child: Container(
                width: 165,
                height: 165,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -55,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.045),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          latest != null
                              ? 'Tagihan Bulan Terakhir'
                              : 'Estimasi Tagihan',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.74),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          periode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      nominal,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subInfo,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.68),
                      fontSize: 12.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildHeroKpi(
                          icon: Icons.bolt_rounded,
                          iconBg: const Color(0xFF2DD4BF)
                              .withValues(alpha: 0.2),
                          iconColor: const Color(0xFF5EEAD4),
                          label: 'Pemakaian',
                          value: pemakaianText,
                          valueColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildHeroKpi(
                          icon: statusLonjakan
                              ? Icons.warning_amber_rounded
                              : Icons.verified_outlined,
                          iconBg:
                              (statusLonjakan
                                      ? const Color(0xFFFB923C)
                                      : const Color(0xFF4ADE80))
                                  .withValues(alpha: 0.2),
                          iconColor: statusLonjakan
                              ? const Color(0xFFFDBA74)
                              : const Color(0xFF86EFAC),
                          label: 'Status',
                          value: statusText,
                          valueColor: statusLonjakan
                              ? const Color(0xFFFDBA74)
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroKpi({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: valueColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(CatatanMeteran? latest, double? rataRata3Bulan) {
    final double? baselineAktif = latest?.rataRata3Bulan ?? rataRata3Bulan;
    final bool hasBaseline =
        latest != null && baselineAktif != null && baselineAktif > 0;
    final bool sedangLonjakan =
        latest != null &&
        baselineAktif != null &&
        baselineAktif > 0 &&
        latest.isLonjakan;

    final double progress;
    final String persenLabel;
    final String infoKiri;
    final String infoKanan;
    final Color barColor;
    final Color rightColor;

    if (latest != null && baselineAktif != null && baselineAktif > 0) {
      final batas = baselineAktif * 1.3;
      final rasio = latest.pemakaianKwh / batas;
      progress = rasio.clamp(0.0, 1.0);
      persenLabel = '${(rasio * 100).round()}%';
      infoKiri =
          '${latest.pemakaianKwh} dari batas ${batas.toStringAsFixed(1)} kWh';
      if (latest.isLonjakan) {
        final lebih = latest.pemakaianKwh - batas;
        infoKanan = 'Melebihi +${lebih.toStringAsFixed(0)} kWh';
        barColor = _warning;
        rightColor = _warning;
      } else {
        infoKanan = 'Masih aman';
        barColor = _heroDark;
        rightColor = _primary;
      }
    } else {
      final jumlah = _controller.riwayat.length.clamp(0, 3);
      progress = jumlah / 3.0;
      persenLabel = '$jumlah/3 bln';
      infoKiri = 'Mengumpulkan baseline 3 bulan';
      infoKanan = '${3 - jumlah} bulan lagi';
      barColor = _primary;
      rightColor = _textMuted;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _softCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Batas Aman Pemakaian',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                persenLabel,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: hasBaseline && sedangLonjakan
                      ? _warning
                      : _textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: const Color(0xFFEAEEEC),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                infoKiri,
                style: const TextStyle(fontSize: 11.5, color: _textMuted),
              ),
              Text(
                infoKanan,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: rightColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final aksi = [
      (
        icon: Icons.add_chart_rounded,
        label: 'Catat Baru',
        highlight: true,
        onTap: () => setState(() => _tabIndex = 1),
      ),
      (
        icon: Icons.science_outlined,
        label: 'Simulasi',
        highlight: false,
        onTap: _handleSimulasi,
      ),
      (
        icon: Icons.bolt_rounded,
        label: 'Atur Daya',
        highlight: false,
        onTap: () => setState(() => _tabIndex = 3),
      ),
      (
        icon: Icons.restart_alt_rounded,
        label: 'Reset',
        highlight: false,
        onTap: _konfirmasiReset,
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(aksi.length, (i) {
        final item = aksi[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == aksi.length - 1 ? 0 : 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1.08,
                  child: Material(
                    color: item.highlight ? _heroDark : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    shadowColor: const Color(0x14152420),
                    elevation: item.highlight ? 3 : 1,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: item.onTap,
                      child: Center(
                        child: Icon(
                          item.icon,
                          color: item.highlight ? Colors.white : _textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRiwayatRow(CatatanMeteran item, {bool detailMode = false}) {
    final parts = item.bulanTahun.trim().split(' ');
    final bulanPendek = parts.isNotEmpty && parts.first.isNotEmpty
        ? parts.first.toUpperCase()
        : 'BLN';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.isLonjakan ? _warningSoft : _primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  bulanPendek,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.isLonjakan ? _warning : _primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.bulanTahun,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.meteranLalu} → ${item.meteranIni} • ${item.pemakaianKwh} kWh',
                      style: const TextStyle(fontSize: 12, color: _textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _controller.formatRupiah(item.estimasiTagihan),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: item.isLonjakan
                          ? _warningSoft
                          : const Color(0xFFEAF7EF),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      item.isLonjakan ? 'Lonjakan' : 'Normal',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: item.isLonjakan
                            ? _warning
                            : const Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (detailMode) ...[
            const SizedBox(height: 8),
            Text(
              '${item.golonganDaya} • ${_controller.formatRupiah(item.tarifPerKwh)}/kWh + PPJ 5%',
              style: const TextStyle(fontSize: 11.5, color: _textMuted),
            ),
            if (item.isLonjakan) ...[
              const SizedBox(height: 4),
              Text(
                'Peringatan Lonjakan (>30% di atas rata-rata 3 bulan: ${item.rataRata3Bulan?.toStringAsFixed(1)} kWh)',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: _warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCatatTab() {
    final int? previewInput = int.tryParse(_meteranIniCtrl.text.trim());
    final bool validPreview =
        previewInput != null && previewInput >= _controller.meteranTerakhir;
    final int previewKwh = validPreview
        ? (previewInput - _controller.meteranTerakhir)
        : 0;
    final int previewTarif = _controller.ambilTarifPerKwh(
      _controller.golonganTerpilih,
    );
    final int previewDasar = previewKwh * previewTarif;
    final int previewTagihan = validPreview
        ? _controller.hitungTagihan(previewKwh, _controller.golonganTerpilih)
        : 0;
    final int previewPpj = validPreview ? (previewTagihan - previewDasar) : 0;
    final double? rataRata3Bulan = _controller.hitungRataRata3BulanSebelumnya();
    final bool previewLonjakan =
        validPreview && _controller.cekLonjakan(previewKwh);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Catat Meteran',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Masukkan angka meteran bulan ini untuk menghitung pemakaian dan estimasi tagihan.',
          style: TextStyle(fontSize: 13, color: _textMuted, height: 1.4),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_heroDark, _heroTeal],
            ),
            boxShadow: [
              BoxShadow(
                color: _heroDark.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stand Bulan Lalu',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_controller.meteranTerakhir} kWh',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _controller.golonganTerpilih,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      '${_controller.formatRupiah(previewTarif)}/kWh + PPJ',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.76),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _softCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(_controller.bulanTerpilih),
                      initialValue: _controller.bulanTerpilih,
                      isExpanded: true,
                      decoration: _inputDecoration(label: 'Bulan'),
                      items: ListrikController.daftarBulan
                          .map(
                            (b) => DropdownMenuItem(
                              value: b,
                              child: Text(
                                b,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) _controller.ubahBulan(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: ValueKey(_controller.tahunTerpilih),
                      initialValue: _controller.tahunTerpilih,
                      isExpanded: true,
                      decoration: _inputDecoration(label: 'Tahun'),
                      items: [2025, 2026, 2027]
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(
                                '$t',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) _controller.ubahTahun(val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('meteranIniField'),
                controller: _meteranIniCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {
                  _controller.bersihkanError();
                }),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                decoration: _inputDecoration(
                  label: 'Angka Meteran Bulan Ini',
                  hint: 'Min. ${_controller.meteranTerakhir}',
                  prefixIcon: Icons.electric_meter_outlined,
                ),
              ),
              if (_controller.pesanError != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _controller.pesanError!,
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (validPreview) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: previewLonjakan ? _warningSoft : _primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreviewRow('Pemakaian', '$previewKwh kWh'),
                      const SizedBox(height: 6),
                      _buildPreviewRow(
                        'Biaya Dasar',
                        _controller.formatRupiah(previewDasar),
                      ),
                      const SizedBox(height: 6),
                      _buildPreviewRow(
                        'PPJ (5%)',
                        _controller.formatRupiah(previewPpj),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Divider(
                          height: 1,
                          color: (previewLonjakan ? _warning : _primary)
                              .withValues(alpha: 0.16),
                        ),
                      ),
                      _buildPreviewRow(
                        'Perkiraan Tagihan',
                        _controller.formatRupiah(previewTagihan),
                        bold: true,
                      ),
                      if (rataRata3Bulan != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          previewLonjakan
                              ? 'Lonjakan: $previewKwh kWh melewati batas ${(rataRata3Bulan * 1.3).toStringAsFixed(1)} kWh (>30% dari rata-rata ${rataRata3Bulan.toStringAsFixed(1)} kWh).'
                              : 'Normal terhadap rata-rata 3 bulan sebelumnya (${rataRata3Bulan.toStringAsFixed(1)} kWh).',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: previewLonjakan ? _warning : _primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _heroDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _handleCatatBulanan,
                  icon: const Icon(Icons.add_chart_rounded, size: 20),
                  label: const Text(
                    'Catat & Hitung Tagihan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: const Text(
            'Tarif: 900 VA Rp1.352/kWh • ≥1.300 VA Rp1.445/kWh • PPJ 5% dibulatkan ke rupiah terdekat • Peringatan lonjakan aktif di atas 30% rata-rata 3 bulan.',
            style: TextStyle(fontSize: 11.5, color: _textMuted, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewRow(String label, String value, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 13.5 : 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: _textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15.5 : 12.5,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: _textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildGrafikTab() {
    final rataRata = _controller.hitungRataRata3BulanSebelumnya();
    final totalBulan = _controller.riwayat.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Grafik & Riwayat',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pantau tren pemakaian hingga 12 bulan terakhir beserta riwayat tagihan.',
          style: TextStyle(fontSize: 13, color: _textMuted, height: 1.4),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: _softCard(radius: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rata-rata 3 Bln',
                      style: TextStyle(fontSize: 12, color: _textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rataRata != null
                          ? '${rataRata.toStringAsFixed(1)} kWh'
                          : '-',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: _softCard(radius: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Tercatat',
                      style: TextStyle(fontSize: 12, color: _textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$totalBulan bulan',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GrafikPemakaianCard(riwayat: _controller.riwayat),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Semua Riwayat',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (_controller.riwayat.isNotEmpty)
              TextButton.icon(
                onPressed: () async {
                  await _controller.hapusCatatanTerakhir();
                  if (!mounted) return;
                  _tampilkanSnackBar('Catatan terakhir dihapus.');
                },
                style: TextButton.styleFrom(
                  foregroundColor: _primary,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.undo_rounded, size: 17),
                label: const Text('Hapus Terakhir'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_controller.riwayat.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: _softCard(),
            child: const Center(
              child: Text(
                'Belum ada catatan meteran bulanan.',
                style: TextStyle(color: _textMuted),
              ),
            ),
          )
        else
          Container(
            decoration: _softCard(),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _controller.riwayat.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: _hairline,
              ),
              itemBuilder: (context, index) {
                final item =
                    _controller.riwayat[_controller.riwayat.length - 1 - index];
                return _buildRiwayatRow(item, detailMode: true);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildMeteranTab() {
    final tarifAktif = _controller.ambilTarifPerKwh(
      _controller.golonganTerpilih,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Pengaturan Meteran',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kelola nomor meteran, golongan daya, dan data simulasi pengujian.',
          style: TextStyle(fontSize: 13, color: _textMuted, height: 1.4),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_heroDark, _heroTeal],
            ),
            boxShadow: [
              BoxShadow(
                color: _heroDark.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned(
                  right: -25,
                  bottom: -35,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.09),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.electric_meter_rounded,
                            color: Color(0xFF5EEAD4),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ID Meteran',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _controller.nomorMeteran.isEmpty
                              ? 'Belum diisi'
                              : _controller.nomorMeteran,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daya: ${_controller.golonganTerpilih}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${_controller.formatRupiah(tarifAktif)}/kWh',
                            style: const TextStyle(
                              color: Color(0xFF5EEAD4),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _softCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nomorMeteranCtrl,
                decoration: _inputDecoration(
                  label: 'ID / Nomor Meteran',
                  prefixIcon: Icons.tag_rounded,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: ValueKey(_controller.golonganTerpilih),
                initialValue: _controller.golonganTerpilih,
                isExpanded: true,
                decoration: _inputDecoration(
                  label: 'Golongan Daya',
                  prefixIcon: Icons.bolt_rounded,
                ),
                items: ListrikController.opsiGolongan
                    .map(
                      (g) => DropdownMenuItem(
                        value: g,
                        child: Text(
                          '$g (${_controller.formatRupiah(_controller.ambilTarifPerKwh(g))}/kWh)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) _controller.ubahGolongan(val);
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _meteranAwalCtrl,
                enabled: _controller.riwayat.isEmpty,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDecoration(
                  label: 'Stand Meter Awal (kWh)',
                  helper: _controller.riwayat.isEmpty
                      ? 'Pembanding untuk catatan bulan pertama'
                      : 'Terkunci karena riwayat sudah tercatat',
                  prefixIcon: Icons.speed_rounded,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _heroDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _handleSimpanPengaturan,
                  icon: const Icon(Icons.save_outlined, size: 20),
                  label: const Text(
                    'Simpan Pengaturan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: _softCard(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.science_outlined,
                    color: _primary,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Isi Simulasi Rata-rata 100 kWh',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                subtitle: const Text(
                  'Muat 3 bulan dummy (Sep–Nov) untuk demo lonjakan',
                  style: TextStyle(fontSize: 12, color: _textMuted),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: _textMuted,
                ),
                onTap: _handleSimulasi,
              ),
              const Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: _hairline,
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade700,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Reset Semua Riwayat',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: Colors.red.shade700,
                  ),
                ),
                subtitle: const Text(
                  'Hapus semua catatan dan buka kunci stand awal',
                  style: TextStyle(fontSize: 12, color: _textMuted),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: _textMuted,
                ),
                onTap: _konfirmasiReset,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
