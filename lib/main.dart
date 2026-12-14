import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const UniversityMarketApp());
}

const Color primaryColor = Color(0xFF315C4B);
const Color backgroundColor = Color(0xFFF6F7F4);

// يحوّل الأرقام العربية (٠-٩) والفارسية (۰-۹) إلى أرقام إنكليزية (0-9).
String normalizeDigits(String input) {
  final StringBuffer buffer = StringBuffer();
  for (final int code in input.runes) {
    if (code >= 0x0660 && code <= 0x0669) {
      buffer.writeCharCode(code - 0x0660 + 0x30);
    } else if (code >= 0x06F0 && code <= 0x06F9) {
      buffer.writeCharCode(code - 0x06F0 + 0x30);
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}

// توحيد الحروف المتشابهة حتى يكون البحث أسهل (أ/إ/آ ← ا، ة ← ه، ى ← ي).
String normalizeArabic(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
}

// تنسيق السعر بفواصل الآلاف، مثال: 10000 ← 10,000 د.ع
String formatPrice(int price) {
  if (price == 0) return 'مجاناً';
  final String digits = price.toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '$buffer د.ع';
}

// يقبل الأرقام فقط، ويحوّل الأرقام العربية تلقائياً إلى إنكليزية أثناء الكتابة.
class DigitsOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String digits =
        normalizeDigits(newValue.text).replaceAll(RegExp(r'[^0-9]'), '');
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

// نموذج بيانات الكتاب أو الملزمة.
class Book {
  final int id;
  final String title;
  final String subject;
  final String category;
  final String seller;
  final String phone;
  final int price;
  final String condition;
  final String description;
  final String emoji;

  const Book({
    required this.id,
    required this.title,
    required this.subject,
    required this.category,
    required this.seller,
    required this.phone,
    required this.price,
    required this.condition,
    required this.description,
    required this.emoji,
  });
}

class UniversityMarketApp extends StatefulWidget {
  const UniversityMarketApp({super.key});

  @override
  State<UniversityMarketApp> createState() => _UniversityMarketAppState();
}

class _UniversityMarketAppState extends State<UniversityMarketApp> {
  int _selectedTab = 0;
  int _nextId = 6;
  // يزداد عند إضافة إعلان، حتى تمسح الرئيسية البحث والفلتر ويظهر الإعلان الجديد.
  int _booksVersion = 0;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  final List<Book> _books = [
    const Book(
      id: 1,
      title: 'أساسيات البرمجة بلغة C++',
      subject: 'برمجة',
      category: 'كتب برمجة',
      seller: 'أحمد محمد',
      phone: '07700000001',
      price: 10000,
      condition: 'جيد جداً',
      description: 'كتاب مفيد للمبتدئين، نظيف ولا توجد به كتابات كثيرة.',
      emoji: '💻',
    ),
    const Book(
      id: 2,
      title: 'ملزمة شبكات الحاسوب',
      subject: 'شبكات',
      category: 'شبكات',
      seller: 'علي حسن',
      phone: '07700000002',
      price: 5000,
      condition: 'ممتاز',
      description: 'ملزمة مرتبة تشمل أساسيات LAN وMAN وWAN وPAN.',
      emoji: '🌐',
    ),
    const Book(
      id: 3,
      title: 'الرياضيات للمرحلة الأولى',
      subject: 'رياضيات',
      category: 'رياضيات',
      seller: 'زينب كريم',
      phone: '07700000003',
      price: 7500,
      condition: 'جيد',
      description: 'مناسبة للمراجعة قبل الامتحان.',
      emoji: '📐',
    ),
    const Book(
      id: 4,
      title: 'English Grammar Notes',
      subject: 'لغة إنكليزية',
      category: 'لغة إنكليزية',
      seller: 'مصطفى سعد',
      phone: '07700000004',
      price: 6000,
      condition: 'جيد جداً',
      description: 'ملاحظات وقواعد أساسية مع أمثلة.',
      emoji: '📘',
    ),
    const Book(
      id: 5,
      title: 'ملزمة أساسيات الحاسوب',
      subject: 'حاسوب',
      category: 'ملازم',
      seller: 'نور علي',
      phone: '07700000005',
      price: 4000,
      condition: 'ممتاز',
      description: 'ملزمة مختصرة وواضحة للقراءة والمراجعة.',
      emoji: '🖥️',
    ),
  ];

  final Set<int> _favoriteIds = {};

  void _toggleFavorite(int bookId) {
    setState(() {
      if (_favoriteIds.contains(bookId)) {
        _favoriteIds.remove(bookId);
      } else {
        _favoriteIds.add(bookId);
      }
    });
  }

  void _addBook({
    required String title,
    required String subject,
    required String category,
    required String seller,
    required String phone,
    required int price,
    required String condition,
    required String description,
  }) {
    final Book book = Book(
      id: _nextId++,
      title: title,
      subject: subject,
      category: category,
      seller: seller,
      phone: phone,
      price: price,
      condition: condition,
      description: description,
      emoji: category == 'شبكات'
          ? '🌐'
          : category == 'كتب برمجة'
              ? '💻'
              : category == 'رياضيات'
                  ? '📐'
                  : category == 'لغة إنكليزية'
                      ? '📘'
                      : '📚',
    );

    setState(() {
      _books.insert(0, book);
      _booksVersion++;
      _selectedTab = 0;
    });
  }

  void _openDetails(Book book) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => BookDetailsPage(
          book: book,
          onFavoritePressed: () => _toggleFavorite(book.id),
          getIsFavorite: () => _favoriteIds.contains(book.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        books: _books,
        booksVersion: _booksVersion,
        favoriteIds: _favoriteIds,
        onFavoritePressed: _toggleFavorite,
        onBookPressed: _openDetails,
      ),
      FavoritesPage(
        books: _books,
        favoriteIds: _favoriteIds,
        onFavoritePressed: _toggleFavorite,
        onBookPressed: _openDetails,
      ),
      AddBookPage(onSubmit: _addBook),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      title: 'سوق الجامعة',
      // اللغة العربية لكل التطبيق: اتجاه من اليمين لليسار في كل الصفحات
      // والقوائم المنسدلة والنوافذ، ونصوص النظام بالعربي.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          surface: backgroundColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: Color(0xFF20352B),
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE8ECE8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
        ),
      ),
      home: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _selectedTab,
            children: pages,
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (index) {
            setState(() => _selectedTab = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'أضف إعلاناً',
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<Book> books;
  final int booksVersion;
  final Set<int> favoriteIds;
  final ValueChanged<int> onFavoritePressed;
  final ValueChanged<Book> onBookPressed;

  const HomePage({
    super.key,
    required this.books,
    required this.booksVersion,
    required this.favoriteIds,
    required this.onFavoritePressed,
    required this.onBookPressed,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'الكل';

  final List<String> _categories = const [
    'الكل',
    'كتب برمجة',
    'شبكات',
    'رياضيات',
    'لغة إنكليزية',
    'ملازم',
  ];

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // عند إضافة إعلان جديد: نمسح البحث والفلتر حتى يظهر الإعلان أول القائمة.
    if (oldWidget.booksVersion != widget.booksVersion) {
      _searchController.clear();
      _selectedCategory = 'الكل';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String query = normalizeArabic(_searchController.text.trim());
    final List<Book> filteredBooks = widget.books.where((book) {
      final bool matchesCategory =
          _selectedCategory == 'الكل' || book.category == _selectedCategory;
      final String searchable =
          normalizeArabic('${book.title} ${book.subject} ${book.seller}');
      final bool matchesSearch = query.isEmpty || searchable.contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سوق الجامعة',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'كتبك وملازمك بين إيدين الطلبة',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.school_outlined, color: primaryColor, size: 28),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE5EEE8),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'وفّر، بيع، واستفاد 📚',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF234637),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'اكتشف الكتب والملازم المستعملة من طلبة جامعتك.',
                  style: TextStyle(color: Color(0xFF496458), height: 1.5),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'ابحث عن كتاب أو مادة أو بائع...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 45,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final String category = _categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (_) => setState(() => _selectedCategory = category),
                selectedColor: const Color(0xFFDCE9E0),
                side: BorderSide.none,
                labelStyle: TextStyle(
                  color: _selectedCategory == category
                      ? primaryColor
                      : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            children: [
              const Text(
                'أحدث الإعلانات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${filteredBooks.length} إعلان',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredBooks.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'ما لقينا نتائج',
                  message: 'جرّب كلمة بحث ثانية أو غيّر التصنيف.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    final Book book = filteredBooks[index];
                    return BookCard(
                      book: book,
                      isFavorite: widget.favoriteIds.contains(book.id),
                      onFavoritePressed: () =>
                          widget.onFavoritePressed(book.id),
                      onTap: () => widget.onBookPressed(book),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final List<Book> books;
  final Set<int> favoriteIds;
  final ValueChanged<int> onFavoritePressed;
  final ValueChanged<Book> onBookPressed;

  const FavoritesPage({
    super.key,
    required this.books,
    required this.favoriteIds,
    required this.onFavoritePressed,
    required this.onBookPressed,
  });

  @override
  Widget build(BuildContext context) {
    final List<Book> favorites =
        books.where((book) => favoriteIds.contains(book.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 22, 20, 16),
          child: Text(
            'المفضلة',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: favorites.isEmpty
              ? const EmptyState(
                  icon: Icons.favorite_border,
                  title: 'قائمتك فارغة حالياً',
                  message: 'اضغط على علامة القلب لحفظ إعلان هنا.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final Book book = favorites[index];
                    return BookCard(
                      book: book,
                      isFavorite: true,
                      onFavoritePressed: () => onFavoritePressed(book.id),
                      onTap: () => onBookPressed(book),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class AddBookPage extends StatefulWidget {
  final void Function({
    required String title,
    required String subject,
    required String category,
    required String seller,
    required String phone,
    required int price,
    required String condition,
    required String description,
  }) onSubmit;

  const AddBookPage({super.key, required this.onSubmit});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _sellerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _category = 'ملازم';
  String _condition = 'جيد جداً';

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _sellerController.dispose();
    _phoneController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    return null;
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSubmit(
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      category: _category,
      seller: _sellerController.text.trim(),
      phone: normalizeDigits(_phoneController.text.trim()),
      price: int.parse(normalizeDigits(_priceController.text.trim())),
      condition: _condition,
      description: _descriptionController.text.trim().isEmpty
          ? 'لا يوجد وصف إضافي.'
          : _descriptionController.text.trim(),
    );

    _formKey.currentState!.reset();
    _titleController.clear();
    _subjectController.clear();
    _sellerController.clear();
    _phoneController.clear();
    _priceController.clear();
    _descriptionController.clear();
    setState(() {
      _category = 'ملازم';
      _condition = 'جيد جداً';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة إعلانك بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'إضافة إعلان جديد',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 15),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'املأ المعلومات حتى يشوف الطلبة إعلانك.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                _field(
                  controller: _titleController,
                  label: 'اسم الكتاب أو الملزمة',
                  hint: 'مثال: أساسيات الشبكات',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 13),
                _field(
                  controller: _subjectController,
                  label: 'المادة أو التخصص',
                  hint: 'مثال: شبكات الحاسوب',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 13),
                _field(
                  controller: _sellerController,
                  label: 'اسم البائع',
                  hint: 'اسمك',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 13),
                _field(
                  controller: _phoneController,
                  label: 'رقم الهاتف',
                  hint: '07XXXXXXXXX',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    DigitsOnlyFormatter(),
                    LengthLimitingTextInputFormatter(11),
                  ],
                  validator: (value) {
                    final String phone = normalizeDigits(value?.trim() ?? '');
                    if (phone.isEmpty) return 'أدخل رقم الهاتف';
                    // رقم عراقي: يبدأ بـ 07 ومكوّن من 11 رقماً.
                    if (!RegExp(r'^07\d{9}$').hasMatch(phone)) {
                      return 'أدخل رقماً عراقياً صحيحاً (11 رقماً يبدأ بـ 07)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 13),
                _field(
                  controller: _priceController,
                  label: 'السعر بالدينار العراقي',
                  hint: 'مثال: 5000 (اكتب 0 إذا مجاناً)',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    DigitsOnlyFormatter(),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  validator: (value) {
                    final String price = normalizeDigits(value?.trim() ?? '');
                    if (price.isEmpty) return 'أدخل السعر';
                    if (int.tryParse(price) == null) return 'أدخل سعراً صحيحاً';
                    return null;
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                  items: const [
                    'ملازم',
                    'كتب برمجة',
                    'شبكات',
                    'رياضيات',
                    'لغة إنكليزية',
                  ].map((item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  )).toList(),
                  onChanged: (value) => setState(() => _category = value!),
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: _condition,
                  decoration: const InputDecoration(labelText: 'حالة الكتاب'),
                  items: const ['ممتاز', 'جيد جداً', 'جيد', 'مقبول']
                      .map((item) => DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _condition = value!),
                ),
                const SizedBox(height: 13),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'وصف إضافي (اختياري)',
                    hintText: 'اكتب تفاصيل عن الكتاب...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.publish_rounded),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 13),
                    child: Text('نشر الإعلان'),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onFavoritePressed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE9EDE9)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 66,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0EB),
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(book.emoji, style: const TextStyle(fontSize: 31)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${book.category} • ${book.condition}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      formatPrice(book.price),
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoritePressed,
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : Colors.black38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookDetailsPage extends StatefulWidget {
  final Book book;
  final VoidCallback onFavoritePressed;
  final bool Function() getIsFavorite;

  const BookDetailsPage({
    super.key,
    required this.book,
    required this.onFavoritePressed,
    required this.getIsFavorite,
  });

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final Book book = widget.book;

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الإعلان')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: const Color(0xFFE5EEE8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(book.emoji, style: const TextStyle(fontSize: 82)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            book.title,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            formatPrice(book.price),
            style: const TextStyle(
              fontSize: 21,
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          _detailRow(Icons.category_outlined, 'التصنيف', book.category),
          _detailRow(Icons.menu_book_outlined, 'المادة', book.subject),
          _detailRow(Icons.star_outline, 'الحالة', book.condition),
          _detailRow(Icons.person_outline, 'البائع', book.seller),
          _detailRow(Icons.phone_outlined, 'رقم الهاتف', book.phone),
          const SizedBox(height: 12),
          const Text(
            'الوصف',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 7),
          Text(
            book.description,
            style: const TextStyle(color: Colors.black87, height: 1.7),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: book.phone));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ رقم البائع')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('نسخ رقم البائع'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              widget.onFavoritePressed();
              setState(() {});
            },
            icon: Icon(
              widget.getIsFavorite()
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
            label: Text(
              widget.getIsFavorite()
                  ? 'إزالة من المفضلة'
                  : 'إضافة إلى المفضلة',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 20),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(color: Colors.black54)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 58, color: Colors.black26),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
