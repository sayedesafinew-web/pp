# Flutter Video Player – محلي ویډیو پلیر

یو Flutter اپ چې د موبایل **داخلي حافظه** او **میموري کارډ (SD)** څخه ویډیو فایلونه لوستلی او پلی کوي.

## ځانګړتیاوې

- د حافظې او SD کارډ ټول فولډرونه ښکاره کوي
- یوازې ویډیو فایلونه ښيي (mp4, mkv, avi, mov, webm, …)
- فولډر ته ننوتل او بېرته تلل
- بشپړ ویډیو پلیر (Play/Pause، ۱۰ ثانیې مخکې/شاته، Progress bar)
- د فایل اندازه ښودل

## څنګه چلول

```bash
git clone https://github.com/sayedesafinew-web/pp.git
cd pp
flutter pub get
flutter run
```

## APK جوړول (GitHub Actions)

1. [Actions](https://github.com/sayedesafinew-web/pp/actions) ته لاړ شئ
2. **Build Flutter APK** ورک‌فلو وټاکئ
3. کله چې بشپړ شي، له **Artifacts** څخه `app-release-apk` ډاونلوډ کړئ

یا لاسي:
- Actions → Build Flutter APK → **Run workflow**

## اړین اجازتونه (Android)

- `READ_EXTERNAL_STORAGE`
- `WRITE_EXTERNAL_STORAGE`
- `READ_MEDIA_VIDEO` (Android 13+)
- `MANAGE_EXTERNAL_STORAGE` (د بشپړ لاسرسي لپاره)

## Dependencies

- `video_player`
- `permission_handler`
- `path_provider`
- `path`
