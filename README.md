# Flutter Video Player

یو ساده او ښکلی Flutter ویډیو پلیر اپلیکیشن.

## ځانګړتیاوې

- آنلاین ویډیو پلی کول
- Play / Pause کنټرول
- ۱۰ ثانیې مخکې او شاته تلل
- Progress bar
- د وخت ښودل

## څنګه چلول

1. پروژه ډاونلوډ کړئ:
```bash
git clone https://github.com/sayedesafinew-web/pp.git
cd pp
```

2. پیکیجونه نصب کړئ:
```bash
flutter pub get
```

3. اپلیکیشن چل کړئ:
```bash
flutter run
```

## APK جوړول (GitHub Actions)

دا پروژه د GitHub Actions ورک‌فلو لري چې په اتوماتیک ډول **Release APK** جوړوي.

### څنګه APK ترلاسه کړئ؟

1. [Actions](https://github.com/sayedesafinew-web/pp/actions) ټب ته لاړ شئ
2. **Build Flutter APK** ورک‌فلو وټاکئ
3. کله چې بشپړ شي، د **Artifacts** برخه کې `app-release-apk` ډاونلوډ کړئ

همدا راز تاسو کولی شئ لاسي یې چل کړئ:
- Actions → Build Flutter APK → **Run workflow**

## د ویډیو URL بدلول

په `lib/main.dart` فایل کې د `videoUrl` متغیر بدل کړئ:

```dart
final String videoUrl = 'ستاسو د ویډیو لینک دلته';
```

## Dependencies

- `video_player: ^2.8.2`
