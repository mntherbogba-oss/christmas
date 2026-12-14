// هذا الملف يحتوي "شكل" الكتاب (الكلاس) + البيانات الأولية.

class Book {
  final String title; // اسم الكتاب أو الملزمة
  final String subject; // المادة
  final String department; // القسم
  final int price; // السعر بالدينار (0 إذا كان تبادل)
  final String condition; // الحالة: جديد / جيد / مستعمل
  final bool isExchange; // true = تبادل ، false = بيع
  final String sellerName; // اسم صاحب الإعلان
  final String sellerPhone; // رقم الهاتف
  final String description; // وصف إضافي
  bool isFavorite; // مو final لأن المستخدم يغيّرها (مفضّلة أو لا)

  Book({
    required this.title,
    required this.subject,
    required this.department,
    required this.price,
    required this.condition,
    required this.isExchange,
    required this.sellerName,
    required this.sellerPhone,
    this.description = '',
    this.isFavorite = false,
  });

  // نص السعر اللي يظهر بالشاشة
  String get priceText => isExchange ? 'تبادل' : formatPrice(price);
}

// يحوّل 15000 إلى "15,000 د.ع"
String formatPrice(int price) {
  String digits = price.toString();
  String result = '';
  for (int i = 0; i < digits.length; i++) {
    // نحط فارزة كل 3 أرقام من اليمين
    if (i > 0 && (digits.length - i) % 3 == 0) {
      result += ',';
    }
    result += digits[i];
  }
  return '$result د.ع';
}

// الأقسام وحالات الكتاب (ثابتة)
const List<String> departments = [
  'علوم الحاسوب',
  'الأمن السيبراني',
  'نظم المعلومات',
  'هندسة البرمجيات',
];

const List<String> conditions = ['جديد', 'جيد', 'مستعمل'];

// القائمة الرئيسية للإعلانات.
// حالياً محفوظة بالذاكرة فقط (تنمسح إذا سكّرنا التطبيق).
// بالمحاضرة 6 (حفظ البيانات) نقدر نخليها تنحفظ بقاعدة بيانات.
List<Book> books = [
  Book(
    title: 'أساسيات شبكات الحاسوب',
    subject: 'الشبكات',
    department: 'الأمن السيبراني',
    price: 15000,
    condition: 'جيد',
    isExchange: false,
    sellerName: 'أحمد علي',
    sellerPhone: '07700000001',
    description: 'الكتاب نظيف، بيه تأشير بسيط بالقلم الرصاص.',
  ),
  Book(
    title: 'برمجة بلغة C++',
    subject: 'البرمجة المهيكلة',
    department: 'علوم الحاسوب',
    price: 10000,
    condition: 'مستعمل',
    isExchange: false,
    sellerName: 'زينب حسين',
    sellerPhone: '07700000002',
  ),
  Book(
    title: 'ملزمة تطبيقات الموبايل',
    subject: 'تطبيقات الموبايل',
    department: 'نظم المعلومات',
    price: 0,
    condition: 'جديد',
    isExchange: true,
    sellerName: 'مصطفى كريم',
    sellerPhone: '07700000003',
    description: 'أبدّلها بملزمة قواعد البيانات.',
  ),
  Book(
    title: 'مقدمة في التشفير',
    subject: 'التشفير',
    department: 'الأمن السيبراني',
    price: 20000,
    condition: 'جديد',
    isExchange: false,
    sellerName: 'سارة محمد',
    sellerPhone: '07700000004',
  ),
  Book(
    title: 'قواعد البيانات SQL',
    subject: 'قواعد البيانات',
    department: 'علوم الحاسوب',
    price: 0,
    condition: 'جيد',
    isExchange: true,
    sellerName: 'علي جاسم',
    sellerPhone: '07700000005',
  ),
  Book(
    title: 'هياكل البيانات والخوارزميات',
    subject: 'هياكل البيانات',
    department: 'هندسة البرمجيات',
    price: 12000,
    condition: 'مستعمل',
    isExchange: false,
    sellerName: 'نور الهدى',
    sellerPhone: '07700000006',
  ),
];
