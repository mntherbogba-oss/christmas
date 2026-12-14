import 'package:flutter/material.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import 'details_screen.dart';

// شاشة المفضّلة: تعرض بس الإعلانات اللي isFavorite = true
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Book> getFavorites() {
    List<Book> result = [];
    for (Book book in books) {
      if (book.isFavorite) {
        result.add(book);
      }
    }
    return result;
  }

  Future<void> openDetails(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(book: book)),
    );
    setState(() {}); // ممكن المستخدم شال الكتاب من المفضّلة
  }

  @override
  Widget build(BuildContext context) {
    List<Book> favorites = getFavorites();

    return Scaffold(
      appBar: AppBar(title: const Text('المفضّلة')),
      body: favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('ما عندك إعلانات مفضّلة بعد'),
                  SizedBox(height: 4),
                  Text('افتح أي إعلان ودوس على القلب ❤',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, i) {
                return BookCard(
                  book: favorites[i],
                  onTap: () => openDetails(favorites[i]),
                );
              },
            ),
    );
  }
}
