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

## ۳ب. Sprechtraining

یک نفر جمله می‌گوید، تو فوراً جواب می‌دهی (نقش‌ها: Trainerin و Du). برای هر فصل کتاب یک متن، هر Übung یک بخش. متن‌ها تازه‌اند، گرامر و تعداد مثل کتاب. فعلاً بدون تمرین. در پوشه‌ها بعد از گفت‌وگوهای همان بخش می‌آیند؛ هشتگ مشترک: `#Sprechtraining`.

**کتاب A ✅ (2026-12-29): ص ۱۹۰ تا ۲۱۱، ۵۴ فصل، در کتاب ۷۱۷ جفت جمله، در اپ ۷۲۱ جفت.** از جمله ۶۸ فعل بی‌قاعده با ریتم (`training-praeteritum`).
**کتاب B ✅ (2026-12-29): ص ۲۳۲ تا ۲۴۴، ۳۷ تمرین، ۳۰ فصل، در کتاب 326 جفت جمله، در اپ 326 جفت** در ۲۹ متن.

| فصل | متن | سطح | جمله |
|---|---|---|---|
| A02 | `training-verben-im-praesens` | A1 | 32 |
| A03 | `training-sein-und-haben` | A1 | 16 |
| A04 | `training-verben-mit-neuem-vokal` | A1 | 18 |
| A05 | `training-modalverben` | A1 | 16 |
| A07 | `training-trennbare-verben` | A1 | 36 |
| A09 | `training-w-fragen` | A1 | 20 |
| A10 | `training-ja-nein-fragen` | A1 | 16 |
| A11 | `training-zeit-am-anfang` | A1 | 16 |
| A14 | `training-ein-und-der` | A1 | 18 |
| A15 | `training-nicht-oder-kein` | A1 | 18 |
| A16 | `training-akkusativ` | A1 | 62 |
| A17 | `training-mit-dativ` | A1 | 16 |
| A18 | `training-mein-dein-sein-ihr` | A1 | 36 |
| A19 | `training-welcher` | A1 | 18 |
| A20 | `training-ihn-sie-es-ihm-ihr` | A1 | 40 |
| A22 | `training-gefallen` | A2 | 16 |
| A23 | `training-frueher-war-ich` | A1 | 16 |
| A24 | `training-perfekt-mit-haben` | A1 | 54 |
| A25 | `training-perfekt-mit-sein` | A2 | 36 |
| A26 | `training-partizip-schnell` | A2 | 46 |
| A27 | `training-modalverben-gestern` | A2 | 18 |
| A29 | `training-reflexive-verben` | A2 | 20 |
| A31 | `training-bei-zu-von` | A1 | 36 |
| A34 | `training-ins-kino-im-kino` | A2 | 40 |
| A35 | `training-wo-wohin-woher` | A2 | 18 |
| A36 | `training-der-nette-ein-netter` | A2 | 36 |
| A37 | `training-mit-einem-netten` | A2 | 18 |
| A38 | `training-komparativ` | A2 | 20 |
| A39 | `training-superlativ` | B1 | 16 |
| A42 | `training-dass-weil-wenn` | A2 | 68 |
| A43 | `training-oben-nach-unten` | A2 | 20 |
| A47 | `training-an-aus-auf-zu` | A1 | 16 |
| A49 | `training-praeteritum` | B1 | 152 |
| A51 | `training-reflexiv-dativ` | B1 | 16 |
| A52 | `training-trennbar-oder-nicht` | B1 | 16 |
| A53 | `training-worauf-auf-wen` | B1 | 16 |
| A54 | `training-darauf-auf-ihn` | B1 | 16 |
| A55 | `training-ich-haette-gern` | B1 | 32 |
| A57 | `training-passiv-praesens` | B1 | 30 |
| A58 | `training-passiv-vergangenheit` | B1 | 18 |
| A59 | `training-futur-vermutung` | B1 | 16 |
| A61 | `training-lassen` | B1 | 30 |
| A62 | `training-gelegt-und-liegt` | B1 | 32 |
| A63 | `training-genitiv` | B1 | 16 |
| A66 | `training-etwas-schoenes` | B1 | 16 |
| A67 | `training-indirekte-fragen` | B1 | 32 |
| A68 | `training-infinitiv-mit-zu` | B1 | 16 |
| A69 | `training-mit-oder-ohne-zu` | B1 | 16 |
| A70 | `training-relativsatz-nominativ` | B1 | 16 |
| A71 | `training-relativsatz-praeposition` | B1 | 16 |
| A72 | `training-wenn-und-als` | B1 | 20 |
| A74 | `training-um-zu` | B1 | 16 |
| A79 | `training-adjektiv-ohne-artikel` | B1 | 16 |
| A80 | `training-partizip-eins` | B1 | 16 |
| B01 | `training-gern-am-sonntag` | B2 | 16 |
| B02 | `training-nebensatz-nach-vorn` | B2 | 16 |
| B03 | `training-ich-gebe-sie-ihm` | B2 | 16 |
| B04 | `training-erst-wann-dann-wo` | B2 | 16 |
| B06 | `training-wo-steht-nicht` | B2 | 16 |
| B07 | `training-ich-auch` | C1 | 16 |
| B11 | `training-das-haette-ich-sollen` | B2 | 16 |
| B12 | `training-wenn-ich-geld-haette` | B2 | 16 |
| B13 | `training-als-ob-und-fast` | B2/C1 | 32 |
| B14 | `training-schon-erledigt-worden` | B2 | 16 |
| B15 | `training-musste-gemacht-werden` | B2 | 16 |
| B16 | `training-das-laesst-sich-machen` | B2 | 16 |
| B18 | `training-hier-wird-gelacht` | C1 | 16 |
| B20 | `training-noch-nicht-da` | B2 | 16 |
| B33 | `training-darauf-dass` | B2 | 40 |
| B34، B35 | `training-welche-praeposition` | B2 | 84 |
| B39 | `training-er-wird-wohl` | B2/C1 | 16 |
| B52 | `training-ich-habe-einen` | B2 | 16 |
| B55 | `training-ein-ganz-anderer` | B2 | 66 |
| B57 | `training-einer-der-besten` | B2 | 18 |
| B61 | `training-er-soll-reich-sein` | C1 | 16 |
| B70 | `training-das-ist-der-mit-dem` | B2 | 34 |
| B72 | `training-etwas-worauf` | B2/C1 | 16 |
| B73 | `training-je-mehr-desto` | B2 | 12 |
| B74 | `training-noch-nie-nicht-mehr` | B2 | 16 |
| B76 | `training-raus-rein-rauf` | B2 | 32 |
| B77 | `training-ich-sage-es-ihr` | B2 | 16 |
| B78 | `training-keine-entscheidung` | B2 | 14 |
| B80 | `training-da-oder-dahin` | B2 | 16 |

## ۴. 🔔 صفحه‌های متفاوت دو کتاب که هنوز دستوری ندارند

| کتاب، صفحه | چیست | وضعیت |
|---|---|---|
| A ص ۴ | سؤال‌های پرتکرار («چرا er schläft ولی ich schlafe؟») با شماره‌ی فصل | ✅ `HAEUFIGE_FRAGEN.md` |
| A ص ۱۹۰ تا ۲۱۱ (۲۲ صفحه) | **Sprechtraining:** تمرین صوتی: یک جمله می‌شنوی، فوراً جواب می‌دهی | ✅ بند ۳ب |
| B ص ۲۳۲ تا ۲۴۴ (۱۳ صفحه) | همان Sprechtraining برای B2–C1 | ✅ بند ۳ب |
| A ص ۲۱۲ تا ۲۱۶ | جدول فعل با Dativ، با Akkusativ و Dativ، با حرف اضافه، فعل‌های بی‌قاعده | ✅ مقایسه شد: `BUCHLISTEN.md` |
| A ص ۲۱۷ | عددهای ترتیبی | ✅ همه در Wortschatz هستند |
| B ص ۹ | جدول اسم‌های دیگر گرامر در کتاب‌های دیگر (مثلاً Imperfekt = Präteritum) | ✅ فقط جست‌وجو: `HAEUFIGE_FRAGEN.md` بند ۲ |
| B ص ۲۴۵ و ۲۴۶ | جدول جای کلمه در جمله؛ حرف اضافه‌ها با Akkusativ، Dativ، Genitiv | به `TABELLEN_MINDMAPS.md` می‌خورد |
| B ص ۲۴۷ تا ۲۶۴ | فهرست بلند فعل، صفت و اسم با حرف اضافه؛ فعل با Dativ، Genitiv، دو Akkusativ؛ فعل‌های بی‌قاعده بر اساس حرف صدادار | ✅ مقایسه شد: `BUCHLISTEN.md` |

صفحه‌ی عنوان، پیش‌گفتار، جواب‌ها و نمایه لازم نیستند.
