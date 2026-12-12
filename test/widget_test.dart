
import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_701240035_nugasyuk/main.dart';

void main() {
  testWidgets('NugasYuk home screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const NugasYukApp());

    expect(find.text('NugasYuk ♡'), findsOneWidget);
    expect(find.text('Find your cozy study spot.'), findsOneWidget);
  });
}
