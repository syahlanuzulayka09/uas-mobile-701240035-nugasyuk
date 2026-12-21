
import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_701240035_nugasyuk/main.dart';

void main() {
  testWidgets('NugasYuk start page test', (WidgetTester tester) async {
    await tester.pumpWidget(const NugasYukApp());

    expect(find.text('NugasYuk'), findsOneWidget);
    expect(find.text('Your cozy study companion'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Pengguna'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });
}
