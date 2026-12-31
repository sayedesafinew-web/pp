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

## د ویډیو URL بدلول

په `lib/main.dart` فایل کې د `videoUrl` متغیر بدل کړئ:

```dart
final String videoUrl = 'ستاسو د ویډیو لینک دلته';
```

## Dependencies

- `video_player: ^2.8.2`
