# إنتاج ملفات التثبيت عبر GitHub (Release)

1. أنشئ مستودعاً جديداً على GitHub وارفع محتوى هذا المجلد كما هو (يجب أن يظهر `.github/workflows/release.yml` في الجذر).
2. **تشغيل تجريبي:** تبويب Actions ← "Build & Release" ← Run workflow. (اختر `run_tests` إن أردت تشغيل الاختبارات، وهي متخطّاة افتراضياً.)
   النتيجة تظهر في أسفل صفحة التشغيل ضمن Artifacts: `FEASIBILITY-PRO-Setup.exe` و`FEASIBILITY-PRO-Portable.exe` و`SHA256SUMS.txt`.
3. **إصدار رسمي (Release):**
   ```
   git tag v1.0.0
   git push origin v1.0.0
   ```
   يبني GitHub الملفات وينشئها تلقائياً في تبويب Releases.

## تنبيه مهم
واجهة WPF كُتبت دون إمكانية بنائها على جهاز Windows قبل الرفع، لذلك **قد يفشل أول تشغيل بأخطاء ترجمة**.
إن حدث ذلك: افتح التشغيل الفاشل ← خطوة "Build installer and portable exe" ← انسخ أسطر `error CS...` وأرسلها لإصلاحها.
المثبّت لم يُجرَّب على Windows بعد؛ جرّبه على جهاز نظيف قبل توزيعه (التثبيت، التشغيل، إنشاء دراسة، حفظ، تصدير، إلغاء التثبيت).
بيانات المستخدم تُحفظ في `%LOCALAPPDATA%\FeasibilityPro` ولا تُحذف عند التحديث أو إلغاء التثبيت.
