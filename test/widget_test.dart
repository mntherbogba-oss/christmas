import 'package:flutter_test/flutter_test.dart';
import 'package:university_market/main.dart';

void main() {
  testWidgets('تفتح الصفحة الرئيسية وتظهر الإعلانات', (tester) async {
    await tester.pumpWidget(const UniversityMarketApp());
    await tester.pumpAndSettle();

    expect(find.text('سوق الجامعة'), findsWidgets);
    expect(find.text('أحدث الإعلانات'), findsOneWidget);
  });

  test('تحويل الأرقام العربية وتنسيق السعر', () {
    expect(normalizeDigits('٠٧٧٠١٢٣٤٥٦٧'), '07701234567');
    expect(formatPrice(10000), '10,000 د.ع');
    expect(formatPrice(0), 'مجاناً');
  });
}
