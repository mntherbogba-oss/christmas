import 'package:flutter/material.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import 'details_screen.dart';

// شاشة التصفّح: بحث + فلترة حسب القسم + قائمة الإعلانات.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  // يقرأ النص اللي يكتبه المستخدم بخانة البحث (المحاضرة 5)
  final TextEditingController searchController = TextEditingController();
  String selectedDepartment = 'الكل';

  // يرجّع الكتب اللي تطابق البحث والقسم المختار
  List<Book> getFilteredBooks() {
    String query = searchController.text.trim().toLowerCase();
    List<Book> result = [];

    for (Book book in books) {
      bool matchesDepartment =
          selectedDepartment == 'الكل' || book.department == selectedDepartment;

      bool matchesSearch = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.subject.toLowerCase().contains(query);

      if (matchesDepartment && matchesSearch) {
        result.add(book);
      }
    }
    return result;
  }

  // يفتح شاشة التفاصيل ويمرر لها الكتاب (Passing data - المحاضرة 5)
  Future<void> openDetails(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(book: book)),
    );
    // بعد الرجوع نعيد الرسم، لأن المستخدم ممكن غيّر المفضّلة
    setState(() {});
  }

  @override
  void dispose() {
    searchController.dispose(); // تنظيف (Lifecycle - المحاضرة 4)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<String> filters = ['الكل', ...departments];
    List<Book> results = getFilteredBooks();

    return Scaffold(
      appBar: AppBar(title: const Text('سوق الجامعة')),
      body: SafeArea(
        child: Column(
          children: [
            // خانة البحث
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {}); // كل حرف ينكتب نعيد الفلترة
                },
                decoration: const InputDecoration(
                  hintText: 'ابحث عن كتاب أو مادة...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // أزرار الأقسام (قائمة أفقية)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: filters.length,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(filters[i]),
                      selected: selectedDepartment == filters[i],
                      onSelected: (selected) {
                        setState(() {
                          selectedDepartment = filters[i];
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            // النتائج: إذا ماكو نتائج نعرض رسالة، وإلا نعرض القائمة
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('ما لقينا كتب تطابق بحثك'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        return BookCard(
                          book: results[i],
                          onTap: () => openDetails(results[i]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
