import 'package:flutter_test/flutter_test.dart';
import 'package:pemantau_listrik_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PemantauListrikApp());
  });
}
