import 'package:flutter/material.dart';
import '../models/book.dart';

// كارت واحد يمثّل إعلان واحد بالقائمة.
// StatelessWidget لأن الكارت نفسه ما يتغيّر، فقط يعرض البيانات اللي توصله.
class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap; // شنو يصير لما ندوس على الكارت

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: const Icon(Icons.menu_book, color: Colors.teal),
        ),
        title: Text(
          book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis, // يمنع RenderFlex overflow (Lab 3)
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${book.subject} • ${book.condition}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              book.priceText,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: book.isExchange ? Colors.orange : Colors.teal,
              ),
            ),
            // إذا الإعلان مفضّل نعرض قلب صغير
            if (book.isFavorite)
              const Icon(Icons.favorite, color: Colors.red, size: 16),
          ],
        ),
      ),
    );
  }
}
