# نسختا التطبيق: `prod` و `dev` — طريقة الاستخدام والبناء

| | **prod** (المتجر) | **dev** (التجريبي) |
|---|---|---|
| معرّف الحزمة | `com.zaid.thekr_app` | `com.zaid.thekr_app.dev` |
| الاسم تحت الأيقونة | ذكر | ذكر (تجريبي) |
| مشروع Firebase | `fir-8995d` | `thekr-dev-app` |
| ملف Google Services | `android/app/google-services.json` | `android/app/src/dev/google-services.json` |
| تطبيق Google Play | الحالي | تطبيق جديد (تنشئه من Play Console) |

- بدون `--flavor` يُبنى **prod** (ضُبط `default-flavor: prod` في `pubspec.yaml`)، فأوامر Codemagic وGitHub Action الحالية تعمل كما هي دون تعديل.
- نسخة `prod` من نوع **debug** تُثبَّت باسم `com.zaid.thekr_app.debug` وتحمل اسم «ذكر (محلي)»، فلا تستبدل تطبيق المتجر ولا تحذف بياناته.
- التطبيقان يُثبَّتان على الجهاز نفسه معاً بلا تعارض.

## 1) التشغيل أثناء التطوير

```bash
# التطبيق التجريبي (الموصى به أثناء التطوير)
flutter run --flavor dev

# نسخة المتجر محلياً (تُثبَّت بجانب تطبيق المتجر باسم «ذكر (محلي)»)
flutter run
```

في Android Studio: Run → Edit Configurations → خانة **Build flavor** اكتب `dev`.

## 2) بناء ملف APK (للتجربة والمشاركة المباشرة)

```bash
# التجريبي
flutter build apk --release --flavor dev
# الناتج: build/app/outputs/flutter-apk/app-dev-release.apk

# المتجر
flutter build apk --release --flavor prod
# الناتج: build/app/outputs/flutter-apk/app-prod-release.apk
```

نسخة debug: استبدل `--release` بـ `--debug` (الناتج `app-dev-debug.apk`).

## 3) بناء AAB (للرفع إلى Google Play)

```bash
# التجريبي  → يُرفع إلى تطبيق Play التجريبي
flutter build appbundle --release --flavor dev
# الناتج: build/app/outputs/bundle/devRelease/app-dev-release.aab

# المتجر    → يُرفع إلى التطبيق الحقيقي
flutter build appbundle --release --flavor prod
# الناتج: build/app/outputs/bundle/prodRelease/app-prod-release.aab
```

الأمر القديم `flutter build appbundle --release` (بلا flavor) ما زال يعمل ويبني prod، لكن مكان الملف الناتج صار `build/app/outputs/bundle/prodRelease/app-prod-release.aab`. لذا عُدّل `flutter.yml` و`android/fastlane/Fastfile` ليبحثا عن `app-prod-release.aab` (انظر قسم CI).

رفع الأرقام: ارفع `version: x.y.z+N` في `pubspec.yaml`. لكل تطبيق في Play تسلسل `versionCode` مستقل، فلا مشكلة إن اختلف رقم التجريبي عن رقم المتجر.

## 4) التوقيع

يستخدم التطبيقان مفتاح الرفع نفسه (`android/key.properties`). Play تُنشئ لكل تطبيق مفتاح توقيع خاصاً به عند أول رفع.

## 5) Firebase

- `lib/core/config/app_firebase_options.dart` يختار الإعدادات: dev على أندرويد → `lib/firebase_options_dev.dart`، وغير ذلك → `firebase_options.dart` (المشروع الحقيقي).
- عند إضافة بصمة جديدة للتطبيق التجريبي:
  ```bash
  firebase apps:android:sha:create 1:1069984036001:android:837c9b040d79963dd36ce0 <SHA-1> --project thekr-dev-app
  firebase apps:sdkconfig ANDROID 1:1069984036001:android:837c9b040d79963dd36ce0 --project thekr-dev-app > android/app/src/dev/google-services.json
  ```
- نشر قواعد Firestore على المشروع التجريبي:
  ```bash
  firebase deploy --only firestore:rules --project thekr-dev-app
  ```
  (بعد إنشاء القاعدة من الموقع، ويلزم ملف `firebase.json` فيه قسم `firestore`.)

## 6) CI

- **GitHub Action** (`flutter.yml`) يعمل عند الدفع إلى `main`، ويبني `--flavor prod` ويرفع **prod** فقط إلى Play (المسار في `Fastfile` تغيّر إلى `app-prod-release.aab`).
- **Codemagic:** لا حاجة لتغيير أمر بناء المتجر. للتطبيق التجريبي أنشئ workflow ثانياً بأمر `flutter build appbundle --release --flavor dev` وحزمة `com.zaid.thekr_app.dev`. وثبّت إصدار Flutter على `3.47.7` بدل `stable`.

## 7) iPhone

الـflavors في iOS تحتاج إعداد schemes في Xcode على Mac، ولم تُضبط بعد. التطبيق على iOS يستخدم دائماً إعدادات المشروع الحقيقي.
