# BILDER — شکل‌های ساده در درس‌های گرامر

> **دستور Lukas (2026-12-29):** برای درس‌های Wechselpräpositionen شکل‌های هندسی خیلی ساده مثل خود کتاب (مثلاً فقط یک مربع توخالی)، نه نقاشی. تمرکز روی مکان و جابه‌جایی.
> **🔔 قاعده‌ی ثابت:** هر درسی که با شکل بهتر آموزش داده می‌شود (قبلی یا بعدی) ⇒ به Lukas بگو و **بپرس**. بدون جواب او نساز.

## ۱. کد

- شکل در داده فقط یک کد است: فیلد `bild` در یک تکه‌ی `teile` (مثلاً `"bild": "wohin_auf"`). هیچ رنگ یا اندازه‌ای در داده نیست.
- رسم فقط در `lib/features/grammatik/widgets/lage_bild.dart` (۳۵ شکل). شکل تازه = یک خط در `_bilder`. عوض کردن ظاهر = همین یک فایل.
- نمایش کنار جمله: `SatzKarte` در `erklaerung_teile.dart`. پس همه‌ی جاهایی که درس دیده می‌شود همان شکل را دارند.
- رنگ خنثی و رنگ تم، هرگز رنگ آرتیکل. کد ناشناخته ⇒ شکلی نیست.
- نگهبان: `test/lage_bild_test.dart` (شکل با حرف اضافه و حالت جمله باید بخواند).

## ۲. مقایسه با کتاب ✅ (2026-12-29)

| کتاب | شکل در کتاب | درس اپ | حالا در اپ |
|---|---|---|---|
| A33 ص ۸۰ | مربع + جای کلمه، ۹ تا، Wo | `wo-mit-dativ` | ۹ شکل + ۱۰ شکل کنار مثال‌ها |
| A34 ص ۸۲ | مربع + پیکان، ۹ تا، Wohin؛ علامت Wo و Wohin | `wechselpraepositionen` | بخش تازه با ۹ شکل، دو علامت، ۱۵ شکل کنار مثال‌ها |
| A35 ص ۸۴ | am، im، auf dem Wasser | `lokale-praepositionen` | ۳ شکل آب + ۷ شکل |
| A62 ص ۱۴۴، B76 ص ۱۹۴ | stellen/stehen، legen/liegen، setzen/sitzen، hängen | `positionsverben`، `positionsverben-wohin`، `liegen-oder-legen`، `liegen-oder-stehen`، `haengen-gehangen-gehaengt` | شکل هر فعل + stecken |
| B20 ص ۶۲ | حرکت در پارک یا به پارک | `wechselpraepositionen-sonderfaelle` | حرکت داخل مربع / به داخل مربع |

جمله‌ها از کتاب نیست (گربه و جعبه). تمرین‌های تصویری ساخته نشد (دستور فقط برای داخل درس بود).

## ۳. ⏳ درس‌هایی که با شکل بهتر می‌شوند — Lukas (2026-12-29): همه، ۱ تا ۱۰، با همان روال بند ۲

| # | گروه | شکل پیشنهادی | درس‌ها | کتاب هم شکل دارد؟ |
|---|---|---|---|---|
| ۱ | زمان: bis، ab، seit، vor، nach، zwischen، von … bis | خط زمان | `lokale-temporale-praepositionen`، `aus-von-nach-zu`، `ort-zeit-genauer` | بله، A30، A78 |
| ۲ | aus، von، bei، zu، nach | مربع و پیکان | `praepositionen-dativ`، `aus-von-nach-zu` | بله، A31 |
| ۳ | durch، um، gegen | مربع و پیکان | `praepositionen-akkusativ`، `bis-gegen-um` | نقاشی، A32 |
| ۴ | innerhalb، außerhalb، gegenüber، entlang | دایره و نقطه | `ort-zeit-genauer`، `praepositionen-genitiv` | بله، A77، B22 |
| ۵ | hin، her، rein، raus، rauf، runter، oben، unten | پیکان | `hin-her-ueberall` و درس‌های A43 | بله، A43، B76 |
| ۶ | ترتیب زمان‌ها (Plusquamperfekt، nachdem، bevor، während) | خط زمان | درس‌های A50، A73، B36 تا B40، B62 | بله |
| ۷ | جای فعل در جمله، فعل دو بخشی، فعل جداشدنی | خانه‌های پشت سر هم | درس‌های A7، A11، A12، A40 تا A42، B1، B2 | بله، نقاشی و جدول |
| ۸ | مقایسه: so … wie، -er als، am -sten | میله‌های کوتاه و بلند | درس‌های A38، A39، B57 | ترازو |
| ۹ | sich: خودم یا دیگری | پیکان برگشتی | درس‌های A29 | بله |
| ۱۰ | Doppelkonnektoren: A + B، A یا B | دو دایره | درس‌های A75، B73 | بله |
