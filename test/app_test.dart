import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:university_market/main.dart';

// يشغّل التطبيق بحجم شاشة موبايل صغير (360×740).
Future<void> openApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(720, 1480);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const UniversityMarketApp());
  await tester.pumpAndSettle();
}

Future<void> shot(String name) =>
    expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));

void main() {
  setUpAll(() async {
    final text = FontLoader('Roboto');
    for (final file in Directory('test/fonts').listSync().whereType<File>()) {
      text.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await text.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  testWidgets('الرئيسية والتصنيف والبحث', (tester) async {
    await openApp(tester);
    expect(find.text('4 إعلان'), findsOneWidget);
    await shot('1_home');

    await tester.tap(find.widgetWithText(ChoiceChip, 'ملازم'));
    await tester.pumpAndSettle();
    expect(find.text('2 إعلان'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'رياضيات');
    await tester.pumpAndSettle();
    expect(find.text('1 إعلان'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'xyz');
    await tester.pumpAndSettle();
    expect(find.textContaining('ما لقينا'), findsOneWidget);
  });

  testWidgets('التفاصيل والمفضّلة', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('مبادئ علم التشريح'));
    await tester.pumpAndSettle();
    expect(find.text('12,000 د.ع'), findsOneWidget);
    await tester.tap(find.byTooltip('إضافة للمفضّلة'));
    await tester.pumpAndSettle();
    await shot('2_details');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('المفضّلة'));
    await tester.pumpAndSettle();
    expect(find.text('مبادئ علم التشريح'), findsOneWidget);
    await shot('3_favorites');
  });

  testWidgets('إضافة إعلان بسعر مكتوب بأرقام عربية', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField).first, 'xyz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف إعلان'));
    await tester.pumpAndSettle();
    await shot('4_add');

    Finder field(String hint) => find.ancestor(
        of: find.text(hint), matching: find.byType(TextFormField));
    Future<void> submit() async {
      await tester.scrollUntilVisible(find.text('نشر الإعلان'), 200,
          scrollable: find
              .descendant(
                  of: find.byType(AddListingPage),
                  matching: find.byType(Scrollable))
              .first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('نشر الإعلان'));
      await tester.pumpAndSettle();
    }

    await tester.enterText(field('مثال: مبادئ علم التشريح'), 'كتاب شبكات');
    await tester.enterText(field('مثال: تشريح'), 'شبكات');
    await submit();
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
    await tester.enterText(field('مثال: 10000'), 'abc');
    await submit();
    expect(find.textContaining('أرقام فقط'), findsOneWidget);
    await tester.enterText(
        find.ancestor(
            of: find.text('abc'), matching: find.byType(TextFormField)),
        '١٥٠٠٠');
    await submit();

    expect(find.text('كتاب شبكات'), findsOneWidget);
    expect(find.text('15,000 د.ع'), findsOneWidget);
    expect(find.text('5 إعلان'), findsOneWidget);
    await shot('5_after_add');

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    await shot('6_profile');
  });
}
