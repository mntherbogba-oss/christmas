# سوق الجامعة – University Market

تطبيق Flutter باللغة العربية لعرض وبيع وتبادل الكتب والملازم بين طلبة الجامعة.

## الوظائف الموجودة

- عرض إعلانات تجريبية للكتب والملازم.
- البحث باسم الكتاب أو المادة أو البائع.
- تصفية الإعلانات حسب التصنيف.
- فتح صفحة تفاصيل الإعلان.
- إضافة الإعلانات إلى المفضلة وإزالتها.
- إضافة إعلان جديد مع التحقق من الحقول.
- عرض رقم البائع ونسخه إلى الحافظة.
- واجهة عربية من اليمين إلى اليسار في كل الصفحات والقوائم.
- قبول الأرقام العربية (٠١٢٣) في السعر والهاتف وتحويلها تلقائياً.
- التحقق من رقم الهاتف العراقي (11 رقماً يبدأ بـ 07).
- عرض الأسعار بفواصل الآلاف (10,000 د.ع)، والسعر 0 يظهر "مجاناً".
- بحث يتجاهل الفرق بين أ/إ/آ/ا و ة/ه و ى/ي.

## التقنيات المستخدمة من المنهج

`MaterialApp`, `Scaffold`, `AppBar`, `Text`, `Card`, `Column`, `Row`, `ListView.builder`, `TextField`, `TextFormField`, `StatefulWidget`, `setState`, `Navigator.push`, `MaterialPageRoute` و`Navigator.pop`.

## ملاحظة مهمة عن البيانات

هذه نسخة تعليمية أولية. الإعلانات والمفضلة محفوظة في ذاكرة التطبيق أثناء تشغيله فقط، وتُعاد البيانات التجريبية عند إغلاق التطبيق. لا يوجد حالياً خادم أو تسجيل دخول أو قاعدة بيانات.

## أسهل طريقة: بناء APK عن طريق GitHub (بدون تثبيت أي شيء)

1. سوِّ حساب على github.com وأنشئ مستودعاً جديداً (New repository).
2. ارفع **محتويات** مجلد `university_market` (وليس المجلد نفسه) إلى المستودع، ومن ضمنها المجلد `.github`.
   - المجلدات التي تبدأ بنقطة تكون مخفية أحياناً؛ الأسهل رفعها من GitHub Desktop أو بالأوامر:
   ```bash
   git init
   git add .
   git commit -m "first commit"
   git branch -M main
   git remote add origin https://github.com/USERNAME/university_market.git
   git push -u origin main
   ```
3. افتح تبويب **Actions** في المستودع وانتظر انتهاء البناء (حوالي 5–8 دقائق).
4. افتح آخر تشغيل، وحمّل `university-market-apk` من قسم **Artifacts**، وفك ضغطه لتحصل على `app-release.apk`.

## إنشاء APK على Windows

1. ثبّت Flutter وAndroid Studio، ومن Android Studio افتح **SDK Manager** وثبّت Android SDK وAndroid SDK Platform-Tools.
2. فك ضغط المشروع.
3. افتح مجلد `university_market` في Android Studio أو افتح Terminal داخله.
4. شغّل الملف `BUILD_APK_WINDOWS.bat` بالنقر عليه مرتين، أو نفّذ الأوامر التالية بالترتيب:

```bash
flutter doctor
flutter create --platforms=android --org com.university .
flutter pub get
flutter build apk --release
```

   إذا نفّذت الأوامر يدوياً، غيّر اسم التطبيق في الملف `android/app/src/main/AndroidManifest.xml` من `android:label="university_market"` إلى `android:label="سوق الجامعة"` قبل البناء (ملف التشغيل يفعل هذا تلقائياً).

5. بعد نجاح البناء ستجد ملف التطبيق هنا:

```text
build/app/outputs/flutter-apk/app-release.apk
```

انقل ملف APK إلى هاتف Android وثبّته. قد يطلب الهاتف السماح بالتثبيت من هذا المصدر.

## تشغيل التطبيق للتجربة

```bash
flutter run
```

## اسم الحزمة المقترح

`com.university.university_market`
