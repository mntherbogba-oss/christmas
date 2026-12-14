import 'package:flutter/material.dart';
import 'screens/home_tabs.dart';

// نقطة البداية: هذا السطر يشغّل التطبيق كله (Lab 2: runApp)
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سوق الجامعة',
      debugShowCheckedModeBanner: false,
      // الثيم: لون أساسي واحد وFlutter يطلع منه باقي الألوان
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      // نخلي كل التطبيق من اليمين لليسار لأن اللغة عربية
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const HomeTabs(),
    );
  }
}
