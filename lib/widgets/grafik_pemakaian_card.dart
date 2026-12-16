import 'package:flutter/material.dart';

import '../models/catatan_meteran.dart';

class GrafikPemakaianCard extends StatelessWidget {
  final List<CatatanMeteran> riwayat;

  const GrafikPemakaianCard({super.key, required this.riwayat});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '3. Grafik Pemakaian (Maks. 12 Bulan Terakhir)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (riwayat.isEmpty)
              const SizedBox(
                height: 120,
                child: Center(
                  child: Text(
                    'Grafik akan muncul setelah minimal 1 bulan dicatat.',
                  ),
                ),
              )
            else
              _buildBarChart(),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    final data12Bulan = riwayat.length > 12
        ? riwayat.sublist(riwayat.length - 12)
        : riwayat;

    final int maxKwh = data12Bulan.fold<int>(
      1,
      (maks, item) => item.pemakaianKwh > maks ? item.pemakaianKwh : maks,
    );

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data12Bulan.map((item) {
          final double rasio = item.pemakaianKwh / maxKwh;
          final double tinggiBatang = (rasio * 115).clamp(8.0, 115.0);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${item.pemakaianKwh}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: tinggiBatang,
                    decoration: BoxDecoration(
                      color: item.isLonjakan
                          ? Colors.orange.shade600
                          : const Color(0xFF0F766E),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.bulanTahun.split(' ').first,
                    style: const TextStyle(fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
