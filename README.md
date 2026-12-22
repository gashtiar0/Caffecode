# سیستەمی مینیوی کافێ

- `qr_menu_backend`: باک ئیند (Laravel) و مینیوی کڕیار
- `cafe_admin`: ئەپی بەڕێوەبەر (Flutter)

## ڕێگەی ئاسان (Windows)

دووکلیک لە `start.bat` بکە. جاری یەکەم ئیمەیڵ و پاسوۆردی بەڕێوەبەرت لێ دەپرسێت.
IP ـی کۆمپیوتەرەکە، داتابەیس و Firewall خۆی ڕێک دەخات و سێرڤەرەکە هەڵدەکات.
هەر جارێک IP گۆڕا، QR ـەکان دووبارە چاپ بکە.

## باک ئیند (بە دەستی)

ئەگەر پڕۆژەی کۆنت هەیە، **سەرەتا باکئەپی داتابەیسەکەت بگرە**، پاشان فایلی `.env` ـی کۆنەکەت بخەرە ناو `qr_menu_backend`.
ئەگەر نا: `cp .env.example .env` و داتابەیسێک بە ناوی `qr_menu_db` دروست بکە، پاشان `php artisan key:generate`.

لەناو `.env` دا `APP_URL` بگۆڕە بۆ IP ـی کۆمپیوتەرەکەت (وەک `http://192.168.1.10:8000`) یان دۆمەینەکەت.
ئەم ناونیشانە دەچێتە ناو QR ـەکانەوە؛ ئەگەر `localhost` بێت مۆبایلی کڕیار ناتوانێت بیکاتەوە.

```bash
cd qr_menu_backend
composer install
php artisan migrate
php artisan db:seed                      # تەنها بۆ داتابەیسی نوێ: مێزی 1 تا 5 دروست دەکات
php artisan admin:create you@example.com # هەژماری بەڕێوەبەر، یان گۆڕینی پاسوۆرد
php artisan serve --host=0.0.0.0 --port=8000
```

لەسەر سێرڤەری ڕاستەقینە: `APP_ENV=production` و `APP_DEBUG=false` و دۆمەینێکی `https`.

## ئەپی بەڕێوەبەر

```bash
cd cafe_admin
flutter pub get
flutter run
```

لە شاشەی چوونەژوورەوە ناونیشانی سێرڤەر (هەمان `APP_URL`) و ئیمەیڵ و پاسوۆرد بنووسە.
لە لیستی `⋮` ← «مێزەکان و QR»، QR ـی نوێ بۆ هەر مێزێک چاپ بکە.

بە GitHub: هەر push ـێک تاقیکردنەوەکان جێبەجێ دەکات و APK دروست دەکات (Actions ← دوایین run ← Artifacts).
