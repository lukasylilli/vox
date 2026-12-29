# SPRECHEN — بخش مکالمه (mündlich)

> **دستور Lukas (2026-12-29).** صفحه‌های دونفره (Partnerseite) هر دو کتاب برای تمرین حرف زدن عالی‌اند و در بخش **Sprechen / مکالمه** می‌آیند.

## ۱. خواسته‌ی Lukas

- از **کمیت، حجم و کیفیت** چیزی کم نشود؛ متن از نو نوشته شود (حق نشر، مثل درس‌های گرامر).
- فعلاً **بدون تمرین**: فقط متن و ترجمه.
- ظاهر و کد فعلاً شبیه بقیه‌ی اپ، مثل بخش گرامر. Claude اجازه دارد ایده‌ی ظاهری خودش را هم اعمال کند.
- **پوشه‌بندی موقت** مثل گرامر. هر درس با همه‌ی هشتگ‌های ممکن.
- وقتی به این بخش رسیدیم تغییر اساسی می‌کند ⇒ محتوا، ظاهر و پوشه‌بندی باید **راحت عوض شوند**.
- **🔔 همیشه:** هر صفحه‌ای از کتاب که با بقیه‌ی درس‌ها فرق دارد، یا Lukas برایش دستوری نداده، به او خبر داده شود.

## ۲. چطور عوضش کنیم (همه چیز از داده می‌آید)

| چه چیزی | کجا |
|---|---|
| **پوشه‌بندی** | یک خط: `"ordner"` در `assets/data/sprechen_katalog.json`. مقدارها: `niveau`، `teil`، `kapitel`، `situation`، `form`، با هر ترتیبی. الان `["niveau","teil"]` مثل گرامر. کد عوض نمی‌شود (تست هر ترتیبی را امتحان می‌کند). |
| **هشتگ‌ها** | از فیلدهای همان کاتالوگ ساخته می‌شوند: سطح، Teil، فصل‌ها، موضوع گرامر، موقعیت، شکل گفت‌وگو، `tags` آزاد. |
| **متن** | `assets/data/sprechen/<slug>.json`. ساختن یا عوض کردن از متن ساده: `python3 tool/sprechen_text.py datei.txt` (قالب بالای همان فایل). |
| **ظاهر** | صفحه‌ی متن: `sprech_text_screen.dart` · یک جمله: `widgets/sprech_blase.dart` · پوشه‌ها: `widgets/sprech_zeilen.dart` · صفحه‌ی اول: `sprechen_home_screen.dart`. در داده هیچ رنگ یا شکلی نیست. |
| **پنهان کردن بخش** | `feature.sprechen` در `feature_flags.dart` |

ایده‌هایی که Claude اعمال کرد: حباب گفت‌وگو (نفر A چپ، نفر B راست)، 🔊 برای هر جمله، دکمه‌ی پنهان کردن ترجمه، هر کلمه لمس‌شدنی مثل جاهای دیگر، لینک به پوشه‌ی گرامر همان موضوع، جست‌وجو با هشتگ.

## ۳. ۲۰ صفحه‌ی دونفره ⇒ ۲۰ گفت‌وگو (✅ 2026-12-29)

متن و ماجرای هر گفت‌وگو تازه است؛ گرامر، تعداد و سختی مثل کتاب. نگهبان: `test/sprechen_test.dart` (هیچ متنی کوتاه‌تر نمی‌شود).

| کتاب، صفحه | حجم کتاب | متن VOX | سطح | جمله‌گویی |
|---|---|---|---|---|
| A 24 · Konjugation | ۱۸ سؤال و جواب | `wir-lernen-uns-kennen` | A1 | 36 |
| A 34 · Fragen | ۲۰ سؤال و جواب | `fragen-im-zug` | A1 | 44 |
| A 56 · Akkusativ und Dativ | ۲۱ جمله | `das-paar-von-nebenan` | A2 | 24 |
| A 72 · Perfekt | ۶۲ فعل | `was-hast-du-gemacht` | A2 | 46 |
| A 86 · Wechselpräpositionen | ۱۰ دستور و جواب | `das-neue-buero` | A2 | 20 |
| A 96 · Adjektive | ۳۲ سؤال و جواب | `koffer-am-flughafen` | A2 | 32 |
| A 108 · Nebensätze | ۳۶ سؤال و جواب | `neugierig-auf-die-leute` | A2 | 36 |
| A 146 · Passiv-Bingo | ۱۸ جمله | `alles-wird-erledigt` | B1 | 36 |
| A 156 · Genitiv | ۳۸ اسم | `fundstuecke-im-verein` | B1 | 32 |
| A 178 · Relativsatz-Bingo | ۲۴ سؤال و جواب | `wer-gehoert-zu-wem` | B1 | 48 |
| A 188 · Partizip I | ۱۴ مورد | `im-stadtpark` | B1 | 28 |
| B 28 · Wortpositionen | سخنرانی ۱۷ جمله + ۲۴ جمله با nicht | `rede-zur-eroeffnung` | B2 | 65 |
| B 40 · Konjunktiv II | ۳ دور × ۲ × ۵ تا ۶ جمله + حدس | `was-waere-wenn` | B2/C1 | 42 |
| B 60 · Passiv | ۱۰ کار × ۳ + ۱۹ سؤال و جواب | `was-muss-gemacht-werden` | B2/C1 | 67 |
| B 84 · Präpositionen | ۶۰ خانه | `anruf-aus-dem-urlaub` | B2 | 38 |
| B 108 · Zeiten | داستان ۲۱ جمله | `nacht-in-der-berghuette` | B2 | 22 |
| B 144 · Deklinationen | ۶۰ خانه | `auf-dem-flohmarkt` | B2 | 38 |
| B 156 · Adjektivendungen | ۲۵ جمله + ۵ اشتباه | `das-merkwuerdige-bild` | B2 | 30 |
| B 186 · Relativsätze | ۱۰ سؤال و جواب + ۸ جمله | `die-verschwundene-geige` | B2/C1 | 32 |
| B 226 · Umformung | ۱۹ جفت جمله | `zwei-arten-es-zu-sagen` | C1 | 38 |

بازی‌های تاس، بینگو و خانه‌ها به گفت‌وگو تبدیل شدند، چون فعلاً «فقط متن و ترجمه» خواسته شده. خود بازی‌ها می‌توانند بعداً تمرین شوند.

## ۴. 🔔 صفحه‌های متفاوت دو کتاب که هنوز دستوری ندارند

| کتاب، صفحه | چیست | وضعیت |
|---|---|---|
| A ص ۴ | سؤال‌های پرتکرار («چرا er schläft ولی ich schlafe؟») با شماره‌ی فصل | Lukas: بخش تازه در Grammatik (PLAN) |
| A ص ۱۹۰ تا ۲۱۱ (۲۲ صفحه) | **Sprechtraining:** تمرین صوتی: یک جمله می‌شنوی، فوراً جواب می‌دهی | Lukas: در Sprechen (PLAN) |
| B ص ۲۳۲ تا ۲۴۴ (۱۳ صفحه) | همان Sprechtraining برای B2–C1 | Lukas: در Sprechen (PLAN) |
| A ص ۲۱۲ تا ۲۱۶ | جدول فعل با Dativ، با Akkusativ و Dativ، با حرف اضافه، فعل‌های بی‌قاعده | دک‌ها هستند؛ مقایسه نشده |
| A ص ۲۱۷ | عددهای ترتیبی | مقایسه نشده |
| B ص ۹ | جدول اسم‌های دیگر گرامر در کتاب‌های دیگر (مثلاً Imperfekt = Präteritum) | Lukas: فقط در جست‌وجو (PLAN) |
| B ص ۲۴۵ و ۲۴۶ | جدول جای کلمه در جمله؛ حرف اضافه‌ها با Akkusativ، Dativ، Genitiv | به `TABELLEN_MINDMAPS.md` می‌خورد |
| B ص ۲۴۷ تا ۲۶۴ | فهرست بلند فعل، صفت و اسم با حرف اضافه؛ فعل با Dativ، Genitiv، دو Akkusativ؛ فعل‌های بی‌قاعده بر اساس حرف صدادار | دک‌ها هستند؛ مقایسه نشده |

صفحه‌ی عنوان، پیش‌گفتار، جواب‌ها و نمایه لازم نیستند.
