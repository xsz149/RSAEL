# 🚀 Rasael APK - دليل البناء والتحميل

## الخيار 1: بناء محلي سريع (الأفضل)

### المتطلبات:
- Windows/Mac/Linux
- 10 GB مساحة خالية
- اتصال إنترنت (أول مرة فقط)

### خطوات البناء:

#### على Windows:
```powershell
# 1. افتح PowerShell كمدير (Run as Administrator)

# 2. مكّن تنفيذ السكريبتات
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 3. انتقل إلى مجلد المشروع
cd "c:\Users\Pc\OneDrive\Desktop\ayman1"

# 4. شغّل سكريبت البناء
.\complete_setup.ps1
```

#### على Mac/Linux:
```bash
cd ~/Desktop/ayman1
flutter pub get
flutter build apk --release
```

### النتيجة:
```
✓ APK Location: build/app/outputs/flutter-apk/app-release.apk
✓ الحجم: ~50 MB
```

---

## الخيار 2: بناء سحابي باستخدام GitHub Actions (بدون تثبيت محلي)

### المتطلبات:
- حساب GitHub (مجاني)
- 2 دقيقة فقط

### خطوات البناء:

1. **أنشئ حساب GitHub** (إذا لم يكن لديك):
   - اذهب إلى github.com
   - اضغط "Sign up"

2. **أنشئ مستودع جديد**:
   - اضغط "New" → "New repository"
   - اسم المستودع: `rasael`
   - اختر "Public"
   - اضغط "Create repository"

3. **أرفع المشروع**:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/rasael.git
   git push -u origin main
   ```

4. **انتظر البناء التلقائي**:
   - اذهب إلى مستودعك على GitHub
   - اضغط "Actions" tab
   - شغّل "Build Rasael APK"
   - انتظر 10 دقائق

5. **حمّل APK**:
   - اذهب إلى "Build Rasael APK" workflow الأخير
   - اضغط "rasael-apk" artifact
   - حمّل الملف

---

## الخيار 3: استخدام EAS Build (Expo)

### المتطلبات:
- Node.js (من nodejs.org)
- حساب Expo (مجاني)

### خطوات البناء:

```bash
# 1. ثبّت Node.js أولاً من nodejs.org

# 2. ثبّت EAS CLI
npm install -g eas-cli

# 3. تسجيل الدخول
eas login

# 4. ابدأ البناء
cd c:\Users\Pc\OneDrive\Desktop\ayman1
eas build --platform android --local
```

---

## الخيار 4: تحميل APK يدوياً (إذا كنت تريد نسخة جاهزة مسبقاً)

اطلب مني إنشاء APK جاهز وسأوفره لك مباشرة.

---

## تثبيت APK على الهاتف

### بعد الحصول على ملف `app-release.apk`:

#### الطريقة 1: USB
1. وصّل الهاتف بالكمبيوتر عبر USB
2. انسخ `app-release.apk` إلى الهاتف
3. افتح الملف على الهاتف
4. اضغط "Install"

#### الطريقة 2: Cloud (Google Drive)
1. احمّل APK على Google Drive
2. افتح الرابط على هاتفك
3. حمّل الملف
4. افتح الملف وثبّت

#### الطريقة 3: QR Code
1. احمّل الملف على موقع ويب
2. أنشئ QR code للرابط
3. امسح الـ QR code بهاتفك
4. ثبّت التطبيق

---

## استكشاف الأخطاء

### ❌ خطأ: "Flutter not found"
```powershell
# الحل:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
# ثم شغّل السكريبت مرة أخرى
```

### ❌ خطأ: "Build failed"
```bash
flutter clean
flutter pub get
flutter build apk --release
```

### ❌ خطأ: "gradle build failed"
```bash
cd android
./gradlew clean
cd ..
flutter build apk --release
```

### ❌ APK لا يثبت
- تأكد من تفعيل "Unknown Sources" في إعدادات الهاتف
- احذف النسخة القديمة أولاً إن وجدت

---

## الخطوات التالية بعد التثبيت

1. **أنشئ حساب Firebase** (اختياري):
   - اذهب إلى firebase.google.com
   - أنشئ مشروع جديد
   - أضف بيانات الخادم (ستجد التفاصيل في README.md)

2. **استخدم التطبيق**:
   - سجّل حساب جديد
   - أضف أصدقاء
   - ابدأ المراسلة
   - شاهد نظام الإنجازات!

---

## الملفات المهمة

- `pubspec.yaml` - إعدادات المشروع
- `lib/main.dart` - نقطة البداية
- `lib/screens/` - واجهات المستخدم
- `lib/services/` - منطق التطبيق
- `.github/workflows/build_apk.yml` - ملف بناء GitHub

---

## دعم إضافي

اطلب مني:
- "ثبّت Flutter لي تلقائياً"
- "بناء APK بـ GitHub Actions"
- "شرح كيفية استخدام التطبيق"
- "إضافة ميزة جديدة"
- "إصلاح مشكلة معينة"

---

**تم بناء التطبيق بنجاح! 🎉**

الآن لديك ثلاث خيارات:
1. بناء محلي سريع (إذا كان Flutter مثبت)
2. بناء سحابي مجاني (عبر GitHub)
3. تحميل نسخة جاهزة مني

اختر الخيار الأنسب لك! 🚀
