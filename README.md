## Hi there 👋

أنا Atibroo، وهذا مشروعي **Atibroo**: تطبيق فيديوهات قصيرة بـ Flutter، بواجهة عربية/إنجليزية.

I'm Atibroo, and this is **Atibroo**: a short-video app built with Flutter, with an Arabic/English interface.

### ما يعمل الآن / What works now

- تمرير عمودي بين الفيديوهات، والفيديو الظاهر فقط هو الذي يعمل
  Vertical swipe feed; only the visible video plays.
- إيقاف وتشغيل بالضغط، شريط تقدّم قابل للسحب، وزر إعجاب
  Tap to pause/play, a scrubbable progress bar, and a like button.
- رسالة خطأ مع زر إعادة محاولة إذا فشل تحميل الفيديو
  An error message with a retry button if a video fails to load.
- تبديل اللغة بين العربية والإنجليزية
  Arabic/English language toggle.

### ما لم يُبنَ بعد / Not built yet

الفيديوهات الحالية تجريبية وثابتة في الكود. لا توجد حسابات أو رفع فيديو أو تعليقات حقيقية بعد؛ أزرار التعليق والمشاركة تعرض «قادمة قريبًا».

The current videos are hard-coded samples. There are no accounts, uploads, or real comments yet; the comment and share buttons show "coming soon".

### البناء / Building

من تبويب **Actions** في GitHub شغّل workflow باسم **Build Atibroo APK**، ثم نزّل ملف `Atibroo-APK` من الـ artifacts. هذه نسخة Debug للتجربة، ليست نسخة نشر موقّعة.

From the GitHub **Actions** tab, run the **Build Atibroo APK** workflow, then download `Atibroo-APK` from the artifacts. This is a debug build for testing, not a signed release.

محليًا / Locally:

```bash
flutter create --platforms=android --project-name=atibroo --org=com.atibroo .
flutter pub get
flutter analyze
flutter test
flutter run
```
