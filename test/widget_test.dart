import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:souq_aljamea/main.dart';
import 'package:souq_aljamea/widgets/book_card.dart';

void main() {
  testWidgets('الشاشة الرئيسية تعرض الإعلانات', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('سوق الجامعة'), findsOneWidget);
    expect(find.byType(BookCard), findsWidgets);
  });

  testWidgets('البحث يفلتر النتائج', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField), 'شبكات');
    await tester.pump();
    expect(find.text('أساسيات شبكات الحاسوب'), findsOneWidget);
    expect(find.text('برمجة بلغة C++'), findsNothing);
  });

  testWidgets('إضافة إعلان بحقول فارغة يطلع رسالة خطأ', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('نشر الإعلان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نشر الإعلان'));
    await tester.pump();
    expect(find.text('رجاءً املأ كل الحقول المطلوبة (*)'), findsOneWidget);
  });
}
