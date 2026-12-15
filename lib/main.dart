import 'package:flutter/material.dart';

void main() {
  runApp(const UniversityMarketApp());
}

const Color navy = Color(0xFF183153);
const Color green = Color(0xFF249B78);
const Color pageBackground = Color(0xFFF5F7FA);

class UniversityMarketApp extends StatelessWidget {
  const UniversityMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سوق الجامعة',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBackground,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBackground,
          foregroundColor: navy,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: Color(0xFF98A2B3)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MarketHome(),
    );
  }
}

class BookListing {
  BookListing({
    required this.id,
    required this.title,
    required this.subject,
    required this.department,
    required this.price,
    required this.condition,
    required this.description,
    required this.category,
    this.exchange = false,
  });

  final String id;
  final String title;
  final String subject;
  final String department;
  final int price;
  final String condition;
  final String description;
  final String category;
  final bool exchange;
}

class MarketHome extends StatefulWidget {
  const MarketHome({super.key});

  @override
  State<MarketHome> createState() => _MarketHomeState();
}

class _MarketHomeState extends State<MarketHome> {
  int _selectedTab = 0;
  String _query = '';
  String _selectedCategory = 'الكل';
  final Set<String> _favoriteIds = {};
  final _searchController = TextEditingController();

  final List<BookListing> _listings = [
    BookListing(
      id: '1',
      title: 'مبادئ علم التشريح',
      subject: 'تشريح',
      department: 'كلية الطب',
      price: 12000,
      condition: 'مستعمل — بحالة جيدة',
      description: 'كتاب مرتب ونظيف، توجد ملاحظات بسيطة بالقلم في بعض الصفحات. مناسب لطلبة المرحلة الأولى.',
      category: 'كتب',
    ),
    BookListing(
      id: '2',
      title: 'ملزمة أساسيات البرمجة',
      subject: 'برمجة',
      department: 'كلية علوم الحاسوب',
      price: 5000,
      condition: 'شبه جديد',
      description: 'ملزمة كاملة ومفيدة للمراجعة، مطبوعة بوضوح ولم تُستخدم إلا قليلاً.',
      category: 'ملازم',
    ),
    BookListing(
      id: '3',
      title: 'English for Engineering',
      subject: 'لغة إنكليزية',
      department: 'كلية الهندسة',
      price: 8000,
      condition: 'مستعمل — بحالة جيدة',
      description: 'كتاب الفصل الأول، مع إمكانية التبادل بكتاب رياضيات للمرحلة الأولى.',
      category: 'كتب',
      exchange: true,
    ),
    BookListing(
      id: '4',
      title: 'ملزمة رياضيات ١',
      subject: 'رياضيات',
      department: 'كلية الهندسة',
      price: 4000,
      condition: 'جديدة',
      description: 'ملزمة جديدة، لم تُستخدم. السعر قابل للتفاوض بشكل معقول.',
      category: 'ملازم',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookListing> get _visibleListings {
    final query = _query.trim().toLowerCase();
    return _listings.where((listing) {
      final matchesCategory = _selectedCategory == 'الكل' || listing.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          listing.title.toLowerCase().contains(query) ||
          listing.subject.toLowerCase().contains(query) ||
          listing.department.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

void _toggleFavorite(BookListing listing) {
    setState(() {
      if (!_favoriteIds.add(listing.id)) {
        _favoriteIds.remove(listing.id);
      }
    });
  }

  void _openListing(BookListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailsPage(
          listing: listing,
          isFavorite: _favoriteIds.contains(listing.id),
          onToggleFavorite: () => _toggleFavorite(listing),
        ),
      ),
    ).then((_) => setState(() {}));
  }

  void _addListing(BookListing listing) {
    setState(() {
      _listings.insert(0, listing);
      _selectedTab = 0;
      _selectedCategory = 'الكل';
      _query = '';
      _searchController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة إعلانك بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildHomePage(),
      _buildFavoritesPage(),
      AddListingPage(onSubmit: _addListing),
      _buildProfilePage(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedTab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: Colors.white,
        indicatorColor: green.withOpacity(0.13),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضّلة'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'أضف إعلان'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }

  Widget _buildHomePage() {
    final listings = _visibleListings;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.menu_book_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('سوق الجامعة', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: navy)),
                        Text('كتبك وملازمك… بين طلاب جامعتك', style: TextStyle(fontSize: 12, color: Color(0xFF667085))),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'حسابي',
                      onPressed: () => setState(() => _selectedTab = 3),
                      icon: const Icon(Icons.account_circle_outlined, color: navy, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text('لكَيت الكتاب اللي تدور عليه؟', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: navy)),
                const SizedBox(height: 5),
                const Text('اكتشف كتب وملازم مستعملة من طلاب جامعتك', style: TextStyle(color: Color(0xFF667085))),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن كتاب أو مادة أو قسم...',

prefixIcon: Icon(Icons.search, color: navy),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['الكل', 'كتب', 'ملازم', 'أخرى'].map((category) {
                      final selected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) => setState(() => _selectedCategory = category),
                          selectedColor: navy,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(color: selected ? Colors.white : navy, fontWeight: FontWeight.w600),
                          side: BorderSide(color: selected ? navy : const Color(0xFFE4E7EC)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Text('إعلانات الطلاب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
                    const Spacer(),
                    Text('${listings.length} إعلان', style: const TextStyle(color: Color(0xFF667085))),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (listings.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('ما لقينا إعلانات مطابقة. جرّب كلمة ثانية.', style: TextStyle(color: Color(0xFF667085)))),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => ListingCard(
                  listing: listings[index],
                  isFavorite: _favoriteIds.contains(listings[index].id),
                  onTap: () => _openListing(listings[index]),
                  onFavorite: () => _toggleFavorite(listings[index]),
                ),
                childCount: listings.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.67,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFavoritesPage() {
    final favorites = _listings.where((listing) => _favoriteIds.contains(listing.id)).toList();
    return _simpleListingPage(
      title: 'المفضّلة',
      subtitle: 'الإعلانات اللي حفظتها حتى ترجع لها بسهولة',
      listings: favorites,
      emptyMessage: 'بعدك ما ضفت إعلانات للمفضّلة',
    );
  }

Widget _simpleListingPage({required String title, required String subtitle, required List<BookListing> listings, required String emptyMessage}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Color(0xFF667085))),
          ]),
        ),
        if (listings.isEmpty)
          Expanded(child: Center(child: Text(emptyMessage, style: const TextStyle(color: Color(0xFF667085)))))
        else
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: listings.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.67),
              itemBuilder: (context, index) => ListingCard(
                listing: listings[index],
                isFavorite: _favoriteIds.contains(listings[index].id),
                onTap: () => _openListing(listings[index]),
                onFavorite: () => _toggleFavorite(listings[index]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfilePage() {
    final myListings = _listings.where((listing) => listing.id.startsWith('new-')).length;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Text('حسابي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: const Row(children: [
              CircleAvatar(radius: 28, backgroundColor: Color(0xFFE8EEF5), child: Icon(Icons.person, color: navy, size: 30)),
              SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('طالب جامعي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: navy)),
                Text('حساب تجريبي', style: TextStyle(color: Color(0xFF667085))),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Icon(Icons.sell_outlined, color: green),
              const SizedBox(width: 10),
              const Expanded(child: Text('إعلاناتي', style: TextStyle(fontWeight: FontWeight.w700, color: navy))),
              Text('$myListings', style: const TextStyle(fontWeight: FontWeight.w800, color: green)),
            ]),
          ),
          const SizedBox(height: 14),
          const Text('ملاحظة: تسجيل الدخول غير مفعّل في النسخة الأولية.', style: TextStyle(color: Color(0xFF667085))),
        ],
      ),
    );
  }
}

class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, required this.isFavorite, required this.onTap, required this.onFavorite});

  final BookListing listing;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

@override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFE6EDF5), Color(0xFFD9E8E1)], begin: Alignment.topRight, end: Alignment.bottomLeft)),
                    child: Icon(listing.category == 'ملازم' ? Icons.description_outlined : Icons.menu_book_rounded, size: 62, color: navy.withOpacity(0.62)),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.94), borderRadius: BorderRadius.circular(20)),
                      child: Text(listing.category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: navy)),
                    ),
                  ),
                  Positioned(
                    top: 3,
                    left: 3,
                    child: IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.94)),
                      onPressed: onFavorite,
                      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.redAccent : navy, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: navy)),
                    const SizedBox(height: 4),
                    Text('${listing.subject} • ${listing.department}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF667085))),
                    const Spacer(),
                    Row(children: [
                      Expanded(child: Text(listing.exchange ? 'بيع أو تبادل' : '${_formatPrice(listing.price)} د.ع', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: green, fontSize: 13))),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFF98A2B3)),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ListingDetailsPage extends StatefulWidget {
  const ListingDetailsPage({super.key, required this.listing, required this.isFavorite, required this.onToggleFavorite});

  final BookListing listing;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  State<ListingDetailsPage> createState() => _ListingDetailsPageState();
}

class _ListingDetailsPageState extends State<ListingDetailsPage> {
  late bool _isFavorite = widget.isFavorite;

@override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الإعلان'), actions: [
        IconButton(
          tooltip: 'إضافة للمفضّلة',
          onPressed: () {
            widget.onToggleFavorite();
            setState(() => _isFavorite = !_isFavorite);
          },
          icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: _isFavorite ? Colors.redAccent : navy),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            height: 230,
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE6EDF5), Color(0xFFD9E8E1)]), borderRadius: BorderRadius.circular(22)),
            child: Icon(listing.category == 'ملازم' ? Icons.description_outlined : Icons.menu_book_rounded, size: 100, color: navy.withOpacity(0.68)),
          ),
          const SizedBox(height: 20),
          Text(listing.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 7),
          Text('${listing.subject} • ${listing.department}', style: const TextStyle(color: Color(0xFF667085))),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              _InfoRow(label: 'السعر', value: listing.exchange ? 'قابل للتبادل' : '${_formatPrice(listing.price)} د.ع', valueColor: green),
              const Divider(height: 22),
              _InfoRow(label: 'الحالة', value: listing.condition),
              const Divider(height: 22),
              _InfoRow(label: 'نوع الإعلان', value: listing.exchange ? 'بيع أو تبادل' : 'للبيع'),
            ]),
          ),
          const SizedBox(height: 18),
          const Text('وصف الكتاب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 8),
          Text(listing.description, style: const TextStyle(height: 1.6, color: Color(0xFF475467))),
          const SizedBox(height: 22),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('التواصل مع البائع'),
                content: const Text('ميزة التواصل راح نضيفها بالمرحلة الجاية. حالياً هذا إعلان تجريبي.'),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام'))],
              ),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('تواصل مع صاحب الإعلان', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor = navy});
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: Color(0xFF667085)))),
        Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: valueColor)),
      ]);
}

class AddListingPage extends StatefulWidget {
  const AddListingPage({super.key, required this.onSubmit});
  final ValueChanged<BookListing> onSubmit;

  @override
  State<AddListingPage> createState() => _AddListingPageState();
}

class _AddListingPageState extends State<AddListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _department = 'كلية الهندسة';
  String _category = 'كتب';
  String _condition = 'مستعمل — بحالة جيدة';
  bool _exchange = false;

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        children: [
          const Text('أضف إعلانك', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 5),
          const Text('خلّي طلاب جامعتك يستفيدون من كتابك', style: TextStyle(color: Color(0xFF667085))),
          const SizedBox(height: 20),
          Container(
            height: 112,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE4E7EC))),
            child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_photo_alternate_outlined, color: green, size: 30), SizedBox(height: 6), Text('إضافة صورة (لاحقاً)', style: TextStyle(color: Color(0xFF667085))) ])),
          ),
          const SizedBox(height: 16),
          _field(label: 'اسم الكتاب أو الملزمة', hint: 'مثال: مبادئ علم التشريح', controller: _titleController),
          const SizedBox(height: 12),
          _field(label: 'المادة', hint: 'مثال: تشريح', controller: _subjectController),
          const SizedBox(height: 12),
          _dropdown(label: 'الكلية أو القسم', value: _department, options: const ['كلية الهندسة', 'كلية الطب', 'كلية علوم الحاسوب', 'كلية العلوم', 'أخرى'], onChanged: (value) => setState(() => _department = value!)),
          const SizedBox(height: 12),
          _dropdown(label: 'نوع الإعلان', value: _category, options: const ['كتب', 'ملازم', 'أخرى'], onChanged: (value) => setState(() => _category = value!)),
          const SizedBox(height: 12),
          _dropdown(label: 'حالة الكتاب', value: _condition, options: const ['جديدة', 'شبه جديد', 'مستعمل — بحالة جيدة', 'مستعمل'], onChanged: (value) => setState(() => _condition = value!)),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            tileColor: Colors.white,
            title: const Text('أقبل التبادل', style: TextStyle(fontWeight: FontWeight.w600, color: navy)),
            value: _exchange,
          activeColor: green,
            onChanged: (value) => setState(() => _exchange = value),
          ),
          const SizedBox(height: 12),
          _field(label: 'السعر بالدينار العراقي', hint: 'مثال: 10000', controller: _priceController, keyboardType: TextInputType.number, requiredField: !_exchange, isPrice: true),
          const SizedBox(height: 12),
          _field(label: 'الوصف', hint: 'اكتب حالة الكتاب وأي ملاحظات...', controller: _descriptionController, maxLines: 3, requiredField: false),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: navy, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: _submit,
            child: const Text('نشر الإعلان', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ],
      ),
    );
  }

Widget _field({required String label, required String hint, required TextEditingController controller, TextInputType keyboardType = TextInputType.text, int maxLines = 1, bool requiredField = true, bool isPrice = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
      const SizedBox(height: 7),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(hintText: hint),
        validator: (value) {
          final text = (value ?? '').trim();
          if (text.isEmpty) return requiredField ? 'هذا الحقل مطلوب' : null;
          if (isPrice) {
            final price = _parsePrice(text);
            if (price == null || price <= 0) return 'اكتب السعر أرقام فقط، مثال: 10000';
          }
          return null;
        },
      ),
    ]);
  }

  Widget _dropdown({required String label, required String value, required List<String> options, required ValueChanged<String?> onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
      const SizedBox(height: 7),
      DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(),
        items: options.map((option) => DropdownMenuItem<String>(value: option, child: Text(option))).toList(),
        onChanged: onChanged,
      ),
    ]);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final parsedPrice = _parsePrice(_priceController.text) ?? 0;
    final listing = BookListing(
      id: 'new-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim().isEmpty ? 'عام' : _subjectController.text.trim(),
      department: _department,
      price: parsedPrice,
      condition: _condition,
      description: _descriptionController.text.trim().isEmpty ? 'لا يوجد وصف إضافي.' : _descriptionController.text.trim(),
      category: _category,
      exchange: _exchange,
    );
    widget.onSubmit(listing);
    _titleController.clear();
    _subjectController.clear();
    _priceController.clear();
    _descriptionController.clear();
    setState(() => _exchange = false);
  }
}

String _formatPrice(int price) {
  final digits = price.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    buffer.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) buffer.write(',');
  }
  return buffer.toString();
}

// يحوّل النص إلى رقم، ويقبل الأرقام العربية (١٠٠٠٠) والفواصل (10,000).
// يرجّع null إذا النص مو رقم.
int? _parsePrice(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var digits = text.trim().replaceAll(',', '').replaceAll('٬', '').replaceAll('،', '');
  for (var i = 0; i < arabicDigits.length; i++) {
    digits = digits.replaceAll(arabicDigits[i], '$i');
  }
  return int.tryParse(digits);
}
