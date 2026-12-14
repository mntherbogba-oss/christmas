import 'package:flutter/material.dart';
import '../models/book.dart';

// شاشة إضافة إعلان جديد (بيع أو تبادل).
class AddBookScreen extends StatefulWidget {
  final VoidCallback onBookAdded; // نخبر الشاشة الأم إن الإعلان انضاف
  const AddBookScreen({super.key, required this.onBookAdded});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  // controller لكل خانة (المحاضرة 5)
  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final priceController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedDepartment = departments[0];
  String selectedCondition = 'جيد';
  bool isExchange = false;

  void showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // يحوّل الأرقام العربية (٠٧٧) إلى إنكليزية (077) لأن أغلب الكيبوردات عربية
  String toEnglishDigits(String input) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    String output = '';
    for (String ch in input.split('')) {
      int i = arabicDigits.indexOf(ch);
      output += i == -1 ? ch : i.toString();
    }
    return output;
  }

  // التحقق من المدخلات ثم إضافة الإعلان
  void submitBook() {
    String title = titleController.text.trim();
    String subject = subjectController.text.trim();
    String name = nameController.text.trim();
    String phone = toEnglishDigits(phoneController.text.trim());

    // 1) الحقول المطلوبة
    if (title.isEmpty || subject.isEmpty || name.isEmpty || phone.isEmpty) {
      showMessage('رجاءً املأ كل الحقول المطلوبة (*)');
      return;
    }

    // 2) السعر (فقط إذا كان بيع)
    int price = 0;
    if (!isExchange) {
      int? parsed = int.tryParse(toEnglishDigits(priceController.text.trim()));
      if (parsed == null || parsed <= 0) {
        showMessage('اكتب سعر صحيح بالأرقام');
        return;
      }
      price = parsed;
    }

    // 3) رقم الهاتف: 11 رقم ويبدأ بـ 07
    if (phone.length != 11 ||
        !phone.startsWith('07') ||
        int.tryParse(phone) == null) {
      showMessage('رقم الهاتف لازم يكون 11 رقم ويبدأ بـ 07');
      return;
    }

    // 4) كل شي صحيح: نضيف الإعلان بأول القائمة
    books.insert(
      0,
      Book(
        title: title,
        subject: subject,
        department: selectedDepartment,
        price: price,
        condition: selectedCondition,
        isExchange: isExchange,
        sellerName: name,
        sellerPhone: phone,
        description: descriptionController.text.trim(),
      ),
    );

    showMessage('تم نشر الإعلان ✅');
    widget.onBookAdded();
  }

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    priceController.dispose();
    nameController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // خانة إدخال بنفس الشكل حتى ما نكرر الكود
  Widget inputField(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // عنوان صغير فوق كل مجموعة اختيارات
  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة إعلان')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            inputField(titleController, 'اسم الكتاب أو الملزمة *'),
            inputField(subjectController, 'المادة *'),

            sectionTitle('القسم'),
            Wrap(
              spacing: 8,
              children: [
                for (String dep in departments)
                  ChoiceChip(
                    label: Text(dep),
                    selected: selectedDepartment == dep,
                    onSelected: (_) {
                      setState(() {
                        selectedDepartment = dep;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),

            sectionTitle('نوع الإعلان'),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('بيع'),
                  selected: !isExchange,
                  onSelected: (_) => setState(() => isExchange = false),
                ),
                ChoiceChip(
                  label: const Text('تبادل'),
                  selected: isExchange,
                  onSelected: (_) => setState(() => isExchange = true),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // خانة السعر تظهر بس إذا كان بيع
            if (!isExchange)
              inputField(priceController, 'السعر بالدينار *',
                  keyboard: TextInputType.number),

            sectionTitle('حالة الكتاب'),
            Wrap(
              spacing: 8,
              children: [
                for (String c in conditions)
                  ChoiceChip(
                    label: Text(c),
                    selected: selectedCondition == c,
                    onSelected: (_) {
                      setState(() {
                        selectedCondition = c;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),

            inputField(nameController, 'اسمك *'),
            inputField(phoneController, 'رقم الهاتف * (مثال: 07701234567)',
                keyboard: TextInputType.phone),
            inputField(descriptionController, 'وصف (اختياري)', maxLines: 3),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: submitBook,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(14),
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('نشر الإعلان'),
            ),
          ],
        ),
      ),
    );
  }
}
