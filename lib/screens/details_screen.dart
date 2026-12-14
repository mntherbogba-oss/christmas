import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // للنسخ (Clipboard)
import '../models/book.dart';

// شاشة التفاصيل: تستلم الكتاب عن طريق الـ constructor.
// Stateful لأن زر المفضّلة يتغيّر (نفس فكرة النجمة بالمحاضرة 4).
class DetailsScreen extends StatefulWidget {
  final Book book;
  const DetailsScreen({super.key, required this.book});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  void toggleFavorite() {
    setState(() {
      widget.book.isFavorite = !widget.book.isFavorite;
    });
    showMessage(widget.book.isFavorite
        ? 'انضاف للمفضّلة'
        : 'انشال من المفضّلة');
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // نافذة منبثقة بيها اسم البائع ورقمه + زر نسخ الرقم
  void showContactDialog() {
    Book book = widget.book;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('التواصل مع صاحب الإعلان'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الاسم: ${book.sellerName}'),
            const SizedBox(height: 8),
            Text('رقم الهاتف: ${book.sellerPhone}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: book.sellerPhone));
              Navigator.pop(dialogContext);
              showMessage('تم نسخ الرقم');
            },
            child: const Text('نسخ الرقم'),
          ),
        ],
      ),
    );
  }

  // سطر معلومات واحد (أيقونة + عنوان + قيمة)
  Widget infoRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    Book book = widget.book;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الإعلان'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              book.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // صورة رمزية للكتاب
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.menu_book, size: 80, color: Colors.teal),
            ),
            const SizedBox(height: 16),
            Text(
              book.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(book.priceText)),
                Chip(label: Text(book.isExchange ? 'للتبادل' : 'للبيع')),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  infoRow(Icons.book, 'المادة', book.subject),
                  infoRow(Icons.school, 'القسم', book.department),
                  infoRow(Icons.star_half, 'الحالة', book.condition),
                  infoRow(Icons.person, 'صاحب الإعلان', book.sellerName),
                ],
              ),
            ),
            if (book.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('الوصف',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(book.description),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: showContactDialog,
              icon: const Icon(Icons.phone),
              label: const Text('تواصل مع صاحب الإعلان'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(14),
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
