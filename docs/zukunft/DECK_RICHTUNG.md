# DECK_RICHTUNG — دک تازه در Auswendiglernen: کلمه‌های جهت و مکان

> **⛔ فقط ثبت (Lukas، 2026-12-31): «بعدا در Auswendiglernen بسازیم».** قبل از ساخت، ساختار با Lukas چیده می‌شود (تصمیم 2026-12-29: هر دک ساختار خودش را دارد؛ طرح ⇒ تأیید ⇒ ساخت).

## ۱. خواسته‌ی Lukas (عیناً)

> «یک دک هم باید بعدا در Auswendiglernen بسازیم برای همین جهت ها: Nach zu in aus · Hin · Hinter · Hinten · Hinunter · Um · Herum · Hinüber · Dorthin · Herunter · Hinunter · Darauf · و غیره. جزییات ساخت این دک رو در پلن ثبت کن»

«و غیره» یعنی فهرست باز است. نام دک هنوز تعیین نشده.

## ۲. کلمه‌ها (گروه‌بندی و کلمه‌های اضافه: پیشنهاد Claude)

**پررنگ = در فهرست خود Lukas.** بقیه پیشنهاد است و قبل از ساخت تأیید می‌خواهد.

| گروه | کلمه‌ها |
|---|---|
| ۱. حرف اضافه‌ی جهت و مکان | **nach · zu · in · aus · hinter · um** · von · bei · durch · entlang · gegenüber |
| ۲. hin و her | **hin** · her · **dorthin** · dahin · hierhin · hierher · dorther · woher · wohin |
| ۳. hin… (دور از گوینده) | **hinunter · hinüber** · hinauf · hinein · hinaus · hinab |
| ۴. her… (به طرف گوینده) | **herunter** · herauf · herein · heraus · herüber · heran |
| ۵. شکل گفتاری | runter · rauf · rein · raus · rüber |
| ۶. دور چیزی | **herum** · umher · rundherum |
| ۷. جای ثابت | **hinten** · vorne · oben · unten · links · rechts · drinnen · draußen · hier · dort · da · überall · nirgends · irgendwo |
| ۸. همان با nach | nach hinten · nach vorne · nach oben · nach unten · nach links · nach rechts · nach draußen |
| ۹. da + حرف اضافه، برای مکان | **darauf** · darin · daran · darunter · darüber · davor · dahinter · daneben · dazwischen |
| ۱۰. مسیر | geradeaus · zurück · vorbei · weg · vorwärts · rückwärts · aufwärts · abwärts |

## ۳. وضع امروز (2026-12-31، از روی `assets/vocab/`)

- **کارت دارند:** nach، zu، in، aus، hinter، um، von، bei، durch، entlang · woher، wohin · hinten، vorne، oben، unten، links، rechts، hier، dort · darauf، darin، daran، darüber، davor.
- **کارت ندارند (با Duden ساخته شود):** hin، her، dorthin، dahin، hierhin، hierher، dorther · hinunter، hinüber، hinauf، hinein، hinaus، hinab · herunter، herauf، herein، heraus، herüber، heran · runter، rauf، rüber، raus · herum، umher · drinnen، draußen، überall، nirgends، irgendwo · darunter، dahinter، daneben، dazwischen · geradeaus، zurück، vorbei، vorwärts، rückwärts، aufwärts، abwärts · gegenüber · rundherum · da (قید؛ فقط حرف ربط هست) · weg (قید؛ فقط اسم der Weg هست) · rein (قید؛ فقط صفت هست).
- هر معنی Duden یک کارت (پرامپت Regel 19)؛ حرف اضافه‌ها چند کارت دارند، فقط معنی مکان و جهت به این دک می‌آید.
- **درس‌های آماده‌ی گرامر** (فقط با فیلد `decks` وصل می‌شوند، بدون کپی): `lokaladverbien` (A2، با شکل و تمرین تصویری)، `aus-von-nach-zu` (A2)، `lokale-praepositionen` (A2)، `wo-mit-dativ` (A1)، `wechselpraepositionen` (A2)، `hin-her-ueberall` (B2)، `verb-praep-darauf` (B1).
- **شکل‌های آماده** (`lage_bild.dart`): hin، her، rein، raus، vorne، hinten، links، rechts، oben، unten، همان‌ها با nach، um، durch، entlang، vorbei، gegenueber، aus، von، nach، zu، ueberall، irgendwo، nirgendwo، و ۱۸ شکل wo و wohin. **نیست:** hinauf، hinunter، herauf، herunter، hinüber، herüber، herum، zurück، geradeaus.

## ۴. قدم‌های ساخت

1. سؤال‌های بند ۵ از Lukas، بعد طرح نهایی و تأیید.
2. فهرست نهایی کلمه‌ها؛ کارت‌های نبوده با Duden و پرامپت، با کارت مادر برای چندمعنی‌ها.
3. سطح: گرامر فقط طبق دو کتاب (A33 تا A35، A43، B21، B22، B76)؛ کارت‌ها طبق سطح خود کلمه.
4. جمله‌ها: جفت‌های مقابل هم (Er ist oben / Er geht nach oben · Komm herunter! / Geh hinunter!).
5. تمرین‌ها طبق ساختاری که Lukas می‌فرستد. پیشنهاد: شکل ⇒ کلمه · wo یا wohin · hin یا her (گوینده کجاست؟) · شکل گفتاری ⇔ کامل (runter ⇔ herunter یا hinunter) · متضاد · جای خالی · چیدن جمله.
6. دک طبق «🧩 چک‌لیست دک Auswendiglernen» در PLAN، همه‌ی ۱۸ بند؛ فهرست = Wortschatz با فیلتر دک.

## ۵. قبل از ساخت از Lukas پرسیده شود

1. نام دک (پیشنهاد: «Ort und Richtung»).
2. کلمه‌های اضافه‌ی جدول بند ۲: کدام بماند؟
3. darauf، darin …: در این دک، در دک خالی «Da + Präpositionen»، یا در هر دو؟ (پیشنهاد: اینجا فقط معنی مکان.)
4. فعل‌هایی مثل hinuntergehen و herunterkommen هم اینجا بیایند یا فقط در دک Trennbare und untrennbare Verben؟
5. نوع تمرین‌ها، و شکل برای کلمه‌هایی که هنوز شکل ندارند؟
