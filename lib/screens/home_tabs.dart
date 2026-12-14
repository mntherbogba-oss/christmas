import 'package:flutter/material.dart';
import 'browse_screen.dart';
import 'add_book_screen.dart';
import 'favorites_screen.dart';

// الشاشة الأم: بيها شريط سفلي (BottomNavigationBar) بثلاث تبويبات.
// نفس فكرة HomeTabs بالمحاضرة 5.
class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int index = 0; // رقم التبويب المفتوح حالياً

  @override
  Widget build(BuildContext context) {
    final pages = [
      const BrowseScreen(),
      // بعد ما ينضاف الإعلان نرجع لتبويب الرئيسية حتى المستخدم يشوفه
      AddBookScreen(
        onBookAdded: () {
          setState(() {
            index = 0;
          });
        },
      ),
      const FavoritesScreen(),
    ];

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle), label: 'إضافة'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite), label: 'المفضّلة'),
        ],
      ),
    );
  }
}
