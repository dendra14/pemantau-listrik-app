import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const PemantauListrikApp());
}

class PemantauListrikApp extends StatelessWidget {
  const PemantauListrikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pemantau Listrik Rumah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
