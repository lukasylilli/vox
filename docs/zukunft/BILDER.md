# BILDER — شکل‌های ساده در درس‌های گرامر

> **دستور Lukas (2026-12-29):** برای درس‌های Wechselpräpositionen شکل‌های هندسی خیلی ساده مثل خود کتاب (مثلاً فقط یک مربع توخالی)، نه نقاشی. تمرکز روی مکان و جابه‌جایی.
> **🔔 قاعده‌ی ثابت:** هر درسی که با شکل بهتر آموزش داده می‌شود (قبلی یا بعدی) ⇒ به Lukas بگو و **بپرس**. بدون جواب او نساز.

## ۱. کد

- شکل در داده فقط یک کد است: فیلد `bild` در یک تکه‌ی `teile` (مثلاً `"bild": "wohin_auf"`). هیچ رنگ یا اندازه‌ای در داده نیست.
- رسم فقط در `lib/features/grammatik/widgets/lage_bild.dart` (۱۱۲ شکل). شکل تازه = یک خط در `_bilder`. عوض کردن ظاهر = همین یک فایل.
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

## ۳. ده گروه دیگر ✅ (2026-12-29، Lukas: «یک تا ده»)

صفحه‌های کتاب دیده شد (A12، A29، A30، A31، A32، A38، A40 تا A43، A50، A73، A75، A77، A78). شکل‌ها از کتاب نیست: همان فکر، ولی فقط خط، نقطه، مربع و پیکان. شکل کنار جمله‌هایی نشست که از قبل در درس بودند؛ یک جمله‌ی تازه برای `sich`.

| # | گروه | شکل | درس‌ها |
|---|---|---|---|
| ۱ | زمان: bis، ab، seit، vor، nach، zwischen، von … bis، in | خط زمان (`zeit_…`) | `lokale-temporale-praepositionen`، `aus-von-nach-zu`، `ort-zeit-genauer`، `bis-gegen-um` |
| ۲ | aus، von، bei، mit، nach، zu | مربع و پیکان | `praepositionen-dativ`، `aus-von-nach-zu` |
| ۳ | durch، um، gegen، ohne، entlang | مربع و پیکان | `praepositionen-akkusativ`، `bis-gegen-um` |
| ۴ | innerhalb، außerhalb، gegenüber، vorbei | دایره و نقطه | `ort-zeit-genauer` |
| ۵ | hin، her، rein، raus، oben، unten، links، überall، irgendwo، nirgendwo | پیکان، نقطه | `hin-her-ueberall`، `lokaladverbien` |
| ۶ | ترتیب زمان‌ها: nachdem، bevor، während، sobald، Plusquamperfekt، Futur II | پله ۱ و ۲، دو خط موازی | `plusquamperfekt`، `bevor-nachdem`، `waehrend-temporal`، `seitdem-sobald`، `solange-bis`، `tempusformen-ueberblick`، `futur-2`، `praepositionen-genitiv` |
| ۷ | جای فعل | خانه‌ها، فعل پر، کانکتور دایره (`satz_…`) | `satzarten`، `satzklammer`، `trennbare-verben`، `und-oder-aber-denn`، `deshalb-trotzdem-dann`، `nebensaetze-einfuehrung`، `drei-positionen` |
| ۸ | مقایسه | میله‌ها | `komparativ-superlativ`، `superlativ` |
| ۹ | sich، دیگری، einander | پیکان برگشتی | `reflexive-verben`، `reziproke-verben` |
| ۱۰ | sowohl، weder، entweder، zwar، je … desto | دو دایره، دو پیکان | `zweiteilige-konnektoren`، `je-desto` |

نگهبان: `test/lage_bild_test.dart` (هر شکل با کلمه‌ی جمله می‌خواند).

## ۴. جهت‌ها و تمرین تصویری ✅ (2026-12-31، Lukas: «بله بساز»)

- کتاب A43 (ص ۱۰۴، ۱۰۵) جهت‌ها را با تصویر تمرین می‌دهد. هشت شکل تازه در `lokaladverbien`: `vorne`، `hinten`، `links`، `rechts`، `nach_vorne`، `nach_hinten`، `nach_rechts`، `nach_unten`. جلو و عقب: کف یک اتاق از روبه‌رو، پهن = نزدیک، باریک = دور.
- **تمرین هم می‌تواند شکل داشته باشد:** فیلد `bild` در خود تمرین (`GrammatikUebung.bild`)؛ `UebungKarte` آن را بالای سؤال نشان می‌دهد، پس در درس، Prüfungen، لایتنر و آزمون یکی است. در `tool/grammatik_kapitel.py`: خط `@bild code` قبل از تمرین.
- نگهبان: `test/lage_bild_test.dart` (جواب تمرین تصویری = کد شکل).

## ۵. an / aus، auf / zu، da / weg ✅ (2026-12-31، Lukas: «اره بساز»)

کتاب A47 (ص ۱۱۴) این‌ها را با تصویر نشان می‌دهد. شکل‌ها از کتاب نیست: `licht_an`، `licht_aus` (لامپ)، `tuer_auf`، `tuer_zu` (در)، `ist_da`، `ist_weg` (نقطه در مربع، یا بیرون رفته). شش کارت توضیح و شش تمرین تصویری در `an-aus-weg-dabei`. برای dafür / dagegen شکلی نیست.

## ۶. پیشنهاد برای A51 و A52 (2026-12-31) — ⛔ منتظر جواب Lukas، ساخته نشود

- A51 (ص ۱۲۲)، درس `reflexivpronomen-dativ`: یک شکل ساده که **کل** آن رنگی است (mich) و یکی که فقط **یک قسمتش** رنگی است (mir die Hände).
- A52 (ص ۱۲۴)، درس `trennbar-oder-untrennbar`: یک مستطیل **دوتکه** (فعل جداشدنی) و یک مستطیل **یک‌تکه** (فعل جدانشدنی).
