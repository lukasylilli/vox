# PROJECT MAP — VOX
# نقشه کامل پروژه برای ناوبری سریع در هر session
# 🚫 قاعده‌ی ثابت (Lukas، 2026-10-15): کار روی VOX (به‌ویژه وارد کردن کلمه‌ها) هیچ ربطی به Root-in ندارد — فایل‌ها و کد Root-in نه خوانده، نه بررسی، نه تغییر داده می‌شوند. تنها ارتباط: یک دکمه در VOX به اپ Root-in (`lib/core/constants/app_links.dart` → `rootInUrl`). جزئیات: PLAN.md بالا.

> 🗂️ **خلاصه‌سازی (2026-11-10، بسته‌ی ۳ ممیزی، تأیید Lukas):** MAP فقط «معماری، اصل‌ها و نقش پوشه‌ها» است. شرح فایل به فایل، داده‌ی کاربر و تاریخچه **عیناً و بدون حذف** به `docs/` رفت (جدول «📁 کجا چه چیزی هست»). نسخه‌ی کامل قبلی: `git show b1ee0346:PROJECT_MAP.md`.

## INHALTSVERZEICHNIS (فهرست مطالب)

1. 📁 کجا چه چیزی هست
2. TECH STACK · STATUS LEGEND
3. 🗂️ پوشه‌های lib/ (شمارش از خود ریپو)
4. 🎨 Wo Form und Farbe der Wörter festgelegt sind (Grammatikon)
5. ⚙️ Arbeiten über die GitHub-API
6. tool/ — Werkzeuge
7. BUGS FIXED · BACKLOG
8. ⭐ اصول معماری پایه
9. KEY CONVENTIONS
10. DATABASE TABLES

## 📁 کجا چه چیزی هست

| موضوع | فایل | کی خوانده شود |
|---|---|---|
| شرح فایل به فایل (ROOT FILES، درخت lib/، Design System، Architecture Hub) | `docs/DATEIEN.md` | قبل از تغییر در یک بخش کد، همان بخش |
| داده‌ی کاربر، پشتیبان، حساب (فاز S) | `docs/NUTZERDATEN.md` | قبل از هر تغییر در داده‌ی کاربر |
| روال دور کلمه — فایل‌ها و پیشرفت | `docs/WORTROUTINE.md` (بخش دوم) | فقط در کار کلمه |
| تاریخچه‌ی تغییرهای MAP | `docs/MAP_VERLAUF.md` | هنگام نیاز |
| وضعیت و قدم‌های باز | `PLAN.md` | اول هر چت |
| ساختار Grammatik و Prüfungen › Übungen (طرح) | `docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md` | قبل از کار روی Grammatik، Prüfungen یا پوشه‌ی تمرین‌ها |
| 📚 چارچوب گرامر طبق دو کتاب مرجع: مرحله‌ها، قاعده‌ها، جدول ۱۶۸ فصل با سطح (2026-12-28) | `docs/zukunft/GRAMMATIK_GERUEST.md` | قبل از هر کار روی پوشه، سطح یا محتوای Grammatik |
| لایتنر: تمرین آزاد، تعیین محدودیت، مرور همه (ثبت 2026-12-27) | `docs/zukunft/LEITNER_EINSTELLUNGEN.md` | قبل از کار روی منو، سقف‌ها یا شروع مرور لایتنر |
| 👁️ قسمت‌های خوانده‌شده و خوانده‌نشده (ثبت 2026-12-31) | `docs/zukunft/GELESEN_ANZEIGE.md` | قبل از بازبینی نهایی |
| 🎮 بازی‌ها، نمونه‌ی Artikel Rush (ثبت 2027-01-02) | `docs/zukunft/SPIELE.md` | فقط برای نسخه‌ی دوم اپ، بعد از بازبینی نهایی |
| دک جهت و مکان: hin، her، hinunter … (ثبت 2026-12-31) | `docs/zukunft/DECK_RICHTUNG.md` | قبل از ساخت این دک |

ارجاع‌های قدیمی مثل «PROJECT_MAP.md → wortschatz_grammatikon.dart» حالا در `docs/DATEIEN.md` هستند.

---

## TECH STACK
- Flutter Web — reine Web-App, gehostet auf GitHub Pages (seit 2026-09-13)
- State: flutter_riverpod (manual providers — بدون @Riverpod codegen)
- DB: drift (type-safe SQLite; im Browser via WASM: web/sqlite3.wasm + web/drift_worker.js) + drift_dev + build_runner
- Router: go_router
- Audio: just_audio (playback) + flutter_tts (TTS German)
- L10n: flutter_localizations (FA/EN) — strings در app_l10n.dart، بدون .arb
- Charts: — (`fl_chart` am 2026-11-11 entfernt: nirgends benutzt)
- HTTP/RSS: http + xml
- Fonts: Vazirmatn als mitgelieferte Schrift (`assets/fonts/`, FA+DE+EN); `google_fonts` am 2026-11-11 entfernt: nirgends benutzt

---

## STATUS LEGEND
[x] = done  [ ] = planned  [~] = in progress  [!] = blocked

---

## 🗂️ پوشه‌های lib/ (شمارش از خود ریپو، 2026-11-10)

| پوشه | تعداد فایل |
|---|---|
| `lib/core/backup/` | 8 |
| `lib/core/constants/` | 10 |
| `lib/core/content/` | 1 |
| `lib/core/database/` | 13 |
| `lib/core/grammatikon/` | 7 |
| `lib/core/l10n/` | 2 |
| `lib/core/models/` | 2 |
| `lib/core/network/` | 1 |
| `lib/core/parsers/` | 2 |
| `lib/core/router/` | 1 |
| `lib/core/services/` | 12 |
| `lib/core/theme/` | 3 |
| `lib/core/utils/` | 20 |
| `lib/core/widgets/` | 30 |
| `lib/core/wort/` | 4 |
| `lib/features/auswendiglernen/` | 9 |
| `lib/features/categories/` | 4 |
| `lib/features/dativ_verben/` | 6 |
| `lib/features/fragen/` | 1 |
| `lib/features/grammatik/` | 39 |
| `lib/features/hoeren/` | 8 |
| `lib/features/home/` | 4 |
| `lib/features/konnektoren/` | 5 |
| `lib/features/leitner/` | 15 |
| `lib/features/lesen/` | 6 |
| `lib/features/modalverben/` | 2 |
| `lib/features/more/` | 13 |
| `lib/features/nvv/` | 2 |
| `lib/features/praepositionen/` | 2 |
| `lib/features/pruefungen/` | 7 |
| `lib/features/redemittel/` | 7 |
| `lib/features/reflexiv_verben/` | 3 |
| `lib/features/schreiben/` | 1 |
| `lib/features/selbstlernen/` | 11 |
| `lib/features/sozialmedien/` | 1 |
| `lib/features/sprechen/` | 7 |
| `lib/features/trennbar_verben/` | 3 |
| `lib/features/unregelm_verben/` | 2 |
| `lib/features/verb_praep/` | 2 |
| `lib/features/vokabular/` | 14 |
| `lib/features/wortschatz/` | 21 |

شرح هر فایل: `docs/DATEIEN.md`.

---

## 📦 Wo die Wortkarten liegen (V.5, 2026-11-15)

- **Mehrere Bedeutungen (Prompt-Regel 19, Lukas 2026-12-03):** jede Duden-Hauptnummer = eigene Karte; `homograph` "2" … "19" (vorher bis "9") — `vokabHomographMuster` in `vokab_schema.dart`; `vokabHomographFamilien` (`vokab_index.dart`) sortiert Ziffern nach Zahl (_2 … _9, _10 …); `homographHoch` (`wort_card.dart`) schreibt auch ¹⁰–¹⁹; Tests in `homograph_familie_test.dart`. **Mehr als 4 Bedeutungen:** völlig gleiche oder sehr ähnliche (im Persischen dasselbe Wort) zu einer Karte zusammenlegen — Beispiel abgehen 1 + 3 ⇒ 13 Karten statt 14.

- **Quelle im Repository:** `assets/vocab/<wortart>/<id>.json` — Werkzeuge, Tests und Wortrunden arbeiten nur hier.
- **In der Web-App:** KEIN Flutter-Asset mehr (nicht in `pubspec.yaml`). Der Bau kopiert die Dateien nach `build/web/karten/` (Schritt «Wortkarten neben die App legen» in `deploy-web.yml`/`pruefen.yml`).
- **Übungstabelle (2026-12-22):** `assets/vocab_uebungen/arten.json` (Karte ⇒ Übungsarten) baut `tool/vokab_index.dart` aus derselben Regel `uebungPasst`; die App liest sie nur (`uebungTabelleProvider`). Nie zur Laufzeit alle Karten × alle Übungsarten prüfen — das machte den Leitner ~25 s langsam.
- **Laden:** nur die geöffnete Karte — `vokabKarteProvider` ⇒ `vokab_karten_lader.dart` (Weiche: `_web.dart` holt `<base>/karten/…` per HTTP, `_io.dart` liest in Tests `assets/vocab/`).
- **Offline:** Service Worker `tool/pwa/workbox_config.cjs` — `karten/**` nie vorab, bei Gebrauch (StaleWhileRevalidate, Cache `vox-woerter`).
- **Warum:** vorher stand jede Karte im Asset-Verzeichnis, das jeder Nutzer beim Start (und nach jeder Wortrunde neu) lädt — 300 kB komprimiert, 99,6 % nur Kartennamen.
- **Wortindex (Liste, Suche, Zähler, Symbol) — in Stücken seit 2026-11-16:** `assets/vocab_index/<a…z|0>.json` + `stuecke.json` (Flutter-Asset, vom Service Worker vorab geladen). Stück = erster Buchstabe der id nach der Wortart (`vokabIndexStueck` in `vokab_index.dart`); eine Familie und ihre Übersichtskarte «الف» liegen immer im selben Stück. **Warum:** die frühere EINE Datei war 5,1 MB (0,96 MB komprimiert) und wurde nach JEDER Wortrunde von jedem Nutzer ganz neu geladen; jetzt nur die Stücke der betroffenen Buchstaben (größtes 0,13 MB komprimiert). Wächter: `test/vokab_index_test.dart` (Gruppe «In Stücken»), `tool/pwa/sw_bauen.cjs` (jedes Stück im Offline-Paket).

---

## 🎨 Wo Form und Farbe der Wörter festgelegt sind (Grammatikon)

**Nirgends in den Daten.** Symbol, Füllung und Farbe werden zur Laufzeit aus `wortart` +
`details` berechnet und nie in den Wort-JSONs gespeichert. Design ändern = diese zwei Dateien
anfassen, nie die Karten.

| Datei | Rolle |
|---|---|
| `core/grammatikon/grammatikon_resolver.dart` | **das Gehirn** — Karte (+ Kasus/Genus/Numerus/Form) → `GrammatikonDescriptor{shape, fuellung, color, marker, innen}` |
| `core/grammatikon/grammatikon_spec.dart` | **das Aussehen** — Farbwerte, Maße jeder Grundform, Rahmenbreiten, Streifen, Marker |
| `core/grammatikon/grammatikon_painter.dart` | zeichnet den Descriptor auf einer weißen Kachel, hell und dunkel gleich (+ `GrammatikonFormSymbol` für Katalog und Lektionen) |
| `core/grammatikon/grammatikon_katalog.dart` | **Liste aller 68 Symbole** mit Logik, Erklärung und Beispiel (2026-12-28); gezeigt in Fragen › راهنمای اپ › راهنمای اشکال; Wächter `test/grammatikon_katalog_test.dart` |
| `features/grammatik/widgets/satz_symbole.dart` | **Symbole unter deutschen Sätzen** in Erklärung, Beispiel und (nach der Antwort) Übung; liest `symbole` aus `assets/data/grammatik/*.json` (nur Grammatik-Code, keine Farbe); Wächter `test/grammatik_symbole_test.dart` |
| `assets/data/grammatik_katalog.json` → `teile`, `kapitel` | **Lehrgang**: 28 Teile, 176 Kapitel mit Niveau (168 aus den Büchern, 8 Zusatzthemen) (docs/zukunft/GRAMMATIK_GERUEST.md); Ansicht `GrammatikAnsicht.geruest`; Hashtags `grammatik_hashtags.dart`; Wächter `test/grammatik_geruest_test.dart` |
| `core/grammatikon/wortgruppen.dart` | geschlossene Listen für das Symbol: Konjunktionaladverbien (je Karte), Genus der Pronomen (2026-12-28). Verb/Partizip/Adjektiv als Nomen: Feld `wortbildung`, berechnet beim Indexbau (`vokabWortbildungSetzen`) |
| `core/grammatikon/wort_card.dart` | Listeneintrag; **Endungsfarbe kommt aus demselben Resolver** — keine zweite Genus→Farbe-Tabelle |
| `core/grammatikon/wort_text.dart` + `endung_resolver.dart` | farbige Endungen im Wort |

**Grundregeln:** FORM = Kasus (Nominativ `quadrat` · Akkusativ `raute` · Dativ `dreieck_links` ·
Genitiv `ellipse`), FARBE = Genus. Verben (Lukas 2026-12-28): glatt `kreis` = regelmäßig ·
wellig `blob_wellig` = unregelmäßig · `blob_halb` = gemischt · Füllung `loch` = Modalverb,
`leer` = sein/haben/werden · `innen` `praefix_aussen` = trennbar, `praefix_innen` = untrennbar.
Ganzer Entwurf, Logik und Stufen: `docs/zukunft/SYMBOLE.md`.

✅ **B-9 gelöst (2026-09-15): es gibt nur noch EIN Artikel-Farbsystem.** Vorher galt:

| Artikel | `core/constants/article_colors.dart` (alte Wortschatz-Liste) | `grammatikon_spec.dart` (Vokabular-Archiv) |
|---|---|---|
| der | blau `#1E6FDB` | grün `#5DA283` |
| die | rot `#DB1E1E` | orange `#E39F4E` |
| das | grün `#1EDB6F` | lila `#7A4B96` |
| Plural | — | rot `#D85E5C` |

Das Grammatikon-System hat gewonnen. `core/constants/article_colors.dart` hält **keine eigenen
Farbwerte mehr**, sondern reicht `GrammatikonSpec.maskulin/feminin/neutral/plural` durch; alle
acht nutzenden Dateien (Liste, Badge, Leitner-Karte, Lese-Popup, Detail- und Hinzufügen-Seite,
`vox_colors.dart`) bekamen die neuen Farben ohne eigene Änderung.
**Farbe ändern = ausschließlich `grammatikon_spec.dart`.** `test/artikelfarben_test.dart` hält
das fest.

**Symbol in der Wortschatz-Liste** — `features/wortschatz/widgets/wortschatz_grammatikon.dart`
bildet `WordModel` auf eine Resolver-Karte ab. ✅ **B-10 (2026-09-16):** `Words` hat jetzt
`regelmaessig`/`trennbar`/`grammatikDetail` (alle nullable). Verb und Präposition bekommen
weiterhin nur MIT diesen Feldern ein Symbol (fehlt es — z. B. bei älteren Zeilen oder manchen
Eingabeformaten — bleibt es bei „lieber kein Symbol als ein falsches"). Konnektor bekommt
IMMER eins, weil der Resolver dafür einen echten Standardfall hat. Nomen brauchen weiterhin
einen Artikel.

ℹ️ Kleinere Doku-Drift: der Kopf von `grammatikon_resolver.dart` nennt noch „Schema 2.0",
die Karten sind 3.0.

---

## ⚙️ Arbeiten über die GitHub-API (Lehren 2026-09-15)

- **Ein Arbeitsschritt = EIN Commit.** Über die Git-Data-API (blobs → tree → commit → ref),
  nicht über mehrere `PUT /contents`. Einzel-Pushes erzeugen Zwischenstände, die nicht
  übersetzen (Datei exportiert auf eine noch fehlende Datei) und lösen je einen Deploy aus,
  der den vorigen abbricht.
- **Die CI-Logs sind von Claude aus nicht lesbar** — GitHub liefert sie von
  `*.blob.core.windows.net`, das nicht in der Netz-Freigabe steht.
  ✅ **Gelöst seit L.1b (2026-09-16):** `tool/ci_fehler_melden.sh` schreibt den Fehlertext roter Schritte
  (build_runner, Schema-Abzug, Analyze, Test) als Annotation. Lesen:
  `GET api.github.com/repos/lukasylilli/vox/actions/runs/<run>/jobs` → Job-id →
  `GET …/check-runs/<job-id>/annotations`. Vorhanden in `build-runner.yml` und `pruefen.yml`
  (nicht in `deploy-web.yml`). Ohne Annotation gilt weiter: Ursache aus dem Diff erschließen. **Darum in Dart nur Konstrukte verwenden, die im Repo schon
  vorkommen**, und übernommenen Code zeichengleich kopieren.
- Jeder Commit auf `main` ist eine Veröffentlichung (deploy-web.yml). **Deshalb seit S.3:
  riskante Änderungen zuerst auf einen Zweig.** `.github/workflows/pruefen.yml` läuft auf jedem
  Zweig außer `main` (pub get → analyze → test → `flutter build web`, ohne zu veröffentlichen).
  Vor allem eine Änderung an `pubspec.yaml` ließ sich vorher nirgends prüfen, weil Claude kein
  `pub get` ausführen kann — der erste ehrliche Test war bisher immer schon der Ernstfall.
- **Workflow-Dateien brauchen ein eigenes PAT-Recht.** Ein Tree über die Git-Data-API, der einen
  Pfad unter `.github/workflows/` enthält, wird ohne „Workflows: Read and write" mit
  `403 Resource not accessible by personal access token` abgelehnt — die Blobs entstehen
  vorher trotzdem, der Fehler kommt erst beim Tree. Nicht alle vorliegenden Token haben das
  Recht; beim 403 schlicht das andere probieren.
- **Artefakte aus Actions sind von Claude aus nicht herunterladbar** (`*.blob.core.windows.net`,
  nicht in der Netz-Freigabe) — dieselbe Grenze wie bei den Logs. Was zurück ins Repository
  soll, muss der Workflow selbst committen, nicht als Artefakt ablegen.
- **Workflows von Hand anstoßen (`workflow_dispatch`) geht nur mit einem der beiden Token** — das
  andere bekommt `403`. Beim 403 das andere probieren (2026-09-16, S.6).
- **Ein Commit, den ein Workflow selbst schreibt (z. B. `build-runner.yml`), startet keine weiteren
  Workflows** — auf dem Zweig läuft danach also kein `pruefen.yml` von allein. Für den Web-Bau vor
  dem Zusammenführen `pruefen.yml` per Dispatch auf den Zweig anstoßen (2026-09-16, S.6).
- **`| tee` in einem `run:` verschluckt Fehler.** Die Standard-Shell von GitHub ist `bash -e` **ohne**
  `pipefail` — der Schritt ist grün, auch wenn der Befehl vor `tee` scheitert. Jeder Schritt mit `| tee`
  beginnt deshalb mit `set -o pipefail` (L.1a, 2026-09-16; offen in `vokabular-autofill.yml`, siehe A.6).
- **Wächter immer mit einer Gegenprobe prüfen:** auf einem Wegwerf-Zweig den verbotenen Fall herstellen und
  sehen, dass genau der Wächter-Schritt rot wird — erst dann gilt er als wirksam (L.1a).
- **Textersetzung per Skript: Teilzeichenketten beachten.** S.5 (2026-09-15): ein Ersatz für
  `      final companion` (6 Leerzeichen) traf auch die Zeile mit 8 Leerzeichen — doppelter
  Parameter, `analyze` rot im build-runner-Lauf. Vor jedem `replace` die Treffer **zeilengenau**
  zählen (`^` verankern), nicht nur die Anzahl.
- **Nichts neu erfinden, was im Repo schon funktioniert.** Zwei rote Läufe am 2026-09-15 kamen
  genau daher: in `main.dart` `unawaited`/`catchError` statt des bewährten try/catch, und im
  neuen Test `Default*Localizations` statt der in `test/vokabular_test.dart` erprobten
  `Global*Localizations` (die kennen kein Farsi). Vor jeder neuen Datei: nachsehen, wie das
  Repo dasselbe bereits löst, und diese Form übernehmen.

---

## tool/ — Werkzeuge (فاز A, 2026-09-15)

- `tool/vokab_qualitaet.dart` — **فاز Q.2 (2026-10-11):** بازبینی **محتوای** کارت‌ها (ترجمه fa/en، IPA، سطح مثال‌ها، Steigerung، مترادف/متضاد، wortnetz). فقط گزارش؛ ساختار/id همچنان فقط در `vokab_schema.dart`. فهرست کارت‌های بازه‌ی Sonnet: `tool/qualitaet/q_liste.txt`. وضعیت و نتیجه: PLAN → «🔍 فاز Q».

| فایل | زبان | کار |
|------|------|-----|
| `tool/vokab_ids_pruefen.dart` | Dart | **L.1a** — Wächter: lädt den Index der **Live-Seite** selbst (Aufruf mit der Adresse der Seite; liest Stücke oder die ältere eine Datei) und vergleicht ihn mit dem frisch gebauten; fehlt eine veröffentlichte id ⇒ exit 1. Läuft in `deploy-web.yml` und `pruefen.yml` nach „Wortindex bauen". Handauslassung nur über `workflow_dispatch`-Eingabe `ohne_id_waechter` |
| `tool/vokab_index.dart` | Dart | **V.2** — baut den Wortindex `assets/vocab_index/` (Stücke je Anfangsbuchstabe + `stuecke.json`, seit 2026-11-16) und `assets/vocab_formen/` aus `assets/vocab/` (Formen aus `vokab_formen.dart`: Verb, Nomen, Adjektiv und seit 2026-12-17 auch Pronomen/Artikel über `details.deklination`). Läuft in **jedem** Workflow direkt vor `flutter analyze`; Ergebnis nie committet (`.gitignore`). exit 1 bei unlesbarer/falsch abgelegter Karte oder doppelter id |
| `tool/naechste_woerter.dart` | Dart | **L.4 (2026-09-23)** — nennt die nächsten N Wörter der aktuellen Wortliste ohne Karte (Reihenfolge der Datei, `zurueckgestellt` = unsichere Wörter für Lukas). `--abhaken` (2026-09-24): ✓ in allen Listen für jedes Wort mit Karte (gleiche vokabId + wortartKorrektur). Routine: «📚 کلمه‌ها» oben / PLAN.md **2026-10-31:** Standard 20 statt 10 (Lukas: Runde = 20 Wörter) |
| `docs/WORTRUNDEN.md` | md | **2026-10-31 (Archiv)** — die ausführlichen Berichte aller Wortrunden (früher PLAN-Kopf + MAP «📚 کلمه‌ها»), wörtlich verschoben, nichts gelöscht. Neue Sitzungsberichte nur hier (neueste oben). Nicht am Chat-Anfang lesen; Regeln/Lehren stehen in PLAN «📚 روال» |
| `docs/ZWEIGE_LOESCHEN.md` | md | **2026-12-09** — فهرست شاخه‌های ادغام‌شده که Lukas دستی پاک می‌کند (Claude اجازه‌ی پاک کردن ندارد)؛ شاخه‌های موقت از این تاریخ با پیشوند `temp/` |
| `tool/wort_reihenfolge.dart` | Dart | **X.4b (2026-11-22)** — hängt neue Karten-ids an `assets/leitner/reihenfolge.json` an (nur anhängen, nie umstellen) ⇒ feste Lektionen der Standard-Decks, für alle gleich. Läuft in `wort_runde.sh` nach `vokab_index.dart`; die Datei wird committet; Wächter in `test/standard_decks_test.dart` |
| `tool/grammatik_kapitel.py` | Python | **Stufe 4 (2026-12-29)** — trägt die Übungen eines Buchkapitels aus einer kurzen Textdatei in `assets/data/grammatik/*.json` ein und prüft sie; `--zahl a01` zählt die Fragen je Kapitel. Kommen Beispiele zu einer Lektion dazu, gehört die alte Anzahl in `beispielStaende`, sonst verlieren alte Beispiel-Übungen ihren Leitner-Stand |
| `tool/pruefung_woerter.dart` + `tool/daten/pruefung_woerter.json` | Dart + JSON | **2026-12-03 (Lukas: «همه به ترتیب الفبا»)** — Endprüfung ALLER Wörter (seit 2026-12-30 auch Nomen und alle übrigen Wortarten) gegen Duden auf mehrere Bedeutungen; dazu `tool/offene_teilung.dart` (ungeteilte Karten). Ohne Argument / `N`: die nächsten N (Standard 20) ungeprüften Karten alphabetisch (ä=a …; Karten mit `homograph` zählen nicht). `--erledigt <ok|geteilt|kein_duden> id …` schreibt den Stand ins JSON. Geteilte Karten: alte id = 1. Duden-Bedeutung, `wort_runde.sh --teil daten <batch> --update`. |
| `tool/wort_runde.sh` | sh | **L.4 (2026-09-24 دور ۶۳)** — *2026-12-03:* zweites Argument `--update` ⇒ Dry-Run und Import überschreiben vorhandene Karten (für die Adjektiv-/Verb-Prüfung). Routine-Schritte 5–7 in EINEM Aufruf, gleiche Befehle/Reihenfolge: Dry-Run (muss «Fehler: 0 · Warnungen: 0») ⇒ Import ⇒ vokab_index ⇒ `--abhaken` ⇒ analyze ⇒ test ⇒ nächste Wörter. Erstes Problem ⇒ Abbruch. **2026-10-26:** `--teil 1|2|3` = dieselben Schritte in drei Aufrufen (1: bis analyze · 2: Tests ohne `grammatik_uebungen_test.dart` · 3: diese Datei + nächste Wörter) für Zeitlimits pro Befehl. **2026-10-31:** `--teil daten` = Dry-Run ⇒ Import ⇒ Index ⇒ ✓ ⇒ nächste Wörter, nur Dart-SDK, ohne analyze/test (laufen in deploy-web.yml vor dem Deploy); Abbruch, wenn lib/, test/, pubspec.* oder analysis_options.yaml geändert sind. Alle `dart run tool/…` ⇒ `dart tool/…` (kein automatischer pub-Lauf) |
| `tool/dart_umgebung.sh` | sh | **L.4 (2026-10-31)** — `source tool/dart_umgebung.sh`: lädt nur das Dart-SDK in der Version, die zur Flutter-Version in `deploy-web.yml` gehört (aus der Flutter-Release-Liste, nie von Hand), setzt PATH und schreibt eine minimale `.dart_tool/package_config.json` (`package:vox` ⇒ `lib/`, languageVersion aus pubspec). Eine von pub erzeugte Datei bleibt unangetastet. Für Wortrunden ohne Flutter |
| `tool/vokabular_import.dart` | Dart | **verbindliche Prüfung** — Konverter-Output → `assets/vocab/<wortart>/<id>.json`. Nutzt `vokabPruefeKarte()` aus `lib/features/vokabular/data/vokab_schema.dart`. Duplikat-Schutz, idempotent, exit 1 bei Fehlern |
| `tool/zurueckgestellt.dart` + `tool/daten/zurueckgestellt.json` | Dart + JSON | **Einzige Quelle der zurückgestellten Wörter** (2026-11-11). JSON: je Wort Tabelle/Nr/Liste/Datum/Grund. Werkzeug schreibt `docs/ZURUECKGESTELLT.md` (`--pruefen` = nur prüfen); `naechste_woerter.dart` liest dieselbe Datei. Wächter: `test/zurueckgestellt_test.dart` |
| `tool/redemittel_deck.py` + `tool/daten/redemittel_goethe_b2/` | Python + Daten | **Deck Goethe B2 Redemittel (2026-12-24)** — Einstellungen je Deck für die drei Werkzeuge `redemittel_1010_{bauen,saetze,uebungen}.py`; Aufruf mit `--fuer goethe_b2` (ohne = 1010). Wächter: `test/redemittel_goethe_b2_karten_test.dart`, Stand: `docs/zukunft/UEBUNGEN.md` «۴خ» |
| `tool/redemittel_1010_uebungen.py` | Python | **Deck 1010 Redemittel (2026-12-23)** — baut `assets/data/redemittel_1010_uebungen.json` (19 Übungsarten) aus Runden-Dateien, Satzkarten, `uebungen_abschnitte.txt` und `uebungen_hand.json`. Wächter: `test/redemittel_fragen_test.dart` |
| `tool/redemittel_1010_grammatik.py` | Python | **Deck 1010 Redemittel (2026-12-24)** — baut `assets/data/redemittel_1010_grammar.json` aus `grammatik_1.txt`/`grammatik_2.txt` und dem Deck (`--pruefen` = nur vergleichen). Wächter: `test/redemittel_1010_grammatik_test.dart` |
| `tool/redemittel_1010_saetze.py` | Python | **Deck 1010 Redemittel (2026-12-23)** — Satzkarten `zusammenfassung_*_1010_1` aus den Beispielsätzen des Decks; `--buch` schreibt das Buch `redemittel_1010` in `buecher.json`. Wächter: `test/redemittel_1010_karten_test.dart` |
| `tool/redemittel_1010_bauen.py` + `tool/daten/redemittel_1010/` | Python + Daten | **Deck 1010 Redemittel (2026-12-23)** — baut die Karten einer Runde aus `runde_<n>.txt` (`--deck` setzt das Feld `karte`); Anleitung oben in der Datei, Stand: `docs/zukunft/UEBUNGEN.md` «۴ث» |
| `tool/backlog.py` | Python | **A.1** — welches Wort ist als Nächstes dran? Leitet den Stand aus `assets/vocab/` ab (nicht aus den ✓-Marken). `--stand` / `--naechste N` / `--gruppe` / `--json`. Spiegelt `vokabId()` zeichengenau · 📦 **2026-11-11 archiviert:** `docs/archiv/wortautomatik/` (läuft nicht mehr) |
| `tool/sync_backlog.py` | Python | **A.2** — schreibt die ✓-Marken in `Wörter/*.txt` aus `assets/vocab/` neu. idempotent, `--dry-run` · ⚠️ kennt `wortartKorrektur` nicht (entfernt ✓ der numerale-Wörter) ⇒ für die Routine NICHT benutzen, stattdessen `naechste_woerter.dart --abhaken` · 📦 **2026-11-11 archiviert:** `docs/archiv/wortautomatik/` (läuft nicht mehr) |
| `tool/generate_words.py` | Python | **A.3** — nächste N Wörter → SUPER-PROMPT v3.0 → Anthropic API → `import_inbox/`. Pre-Flight nur grob; **validiert NICHT** (das macht Dart). Sicherheitsgrenze 500 Karten · 📦 **2026-11-11 archiviert:** `docs/archiv/wortautomatik/` (läuft nicht mehr) |
| `tool/check_vendored.py` | Python | **فاز S** — meldet, wenn eine aus Root-in kopierte Datei dort inzwischen geändert wurde (Vergleich über den `commit`-Vermerk im Dateikopf). Meldet nur, entscheidet nie |
| `tool/webtest_ci.py`, `tool/webtest_serve.sh` | Python/sh | Web-Testlauf |

⚠️ **Eine Validierungsquelle:** `vokab_schema.dart`. Die Python-Werkzeuge dürfen nie eine zweite
Prüflogik bekommen — sie bereiten nur vor und räumen nach.
⚠️ `tool/backlog.py` enthält eine Kopie der ID-Regel 5 (`vokab_id()`). Ändert sich `vokabId()` in
Dart, **muss** sie hier mitgezogen werden, sonst greift der Duplikat-Schutz nicht.
✅ **`.github/workflows/vokabular-autofill.yml` liegt seit 2026-09-16 im Repo** (فاز A / A.4) — 📦 **2026-11-11:** nach `docs/archiv/wortautomatik/` verschoben (Entscheidung Lukas) — der Workflow läuft nicht mehr.
möglich wurde das durch das PAT mit „Workflows: Read and write". Bevor ein echter Lauf Kosten
verursacht, fehlt noch das Secret `ANTHROPIC_API_KEY`.
✅ **V.2 erledigt (2026-09-16)** — die technische Grenze ist weg; `--grenze 500` in `generate_words.py` bleibt als Kostenschutz bis A.6.
⚠️ **A.4-Befund:** Push aus `vokabular-autofill.yml` (GITHUB_TOKEN) startet `deploy-web.yml` NICHT — vor dem ersten echten Lauf lösen (PLAN.md → فاز A).
~~⚠️ **A.3/A.4 erst nach V.2 scharfschalten**~~ — `vokabular_controller` liest beim Start jede Karte;
ein erfolgreicher Lauf mit mehreren tausend Wörtern bricht die laufende App. Grenze: ~500 Karten.
✅ **A.6 entschieden (Lukas 2026-09-23):** Claude baut die Karten im Chat nach dem Wort-Prompt, je «ده کلمه جدید»
(PLAN.md → «📚 روال», Werkzeug `tool/wort_runde.sh`). API-Weg (`vokabular-autofill.yml`, `generate_words.py`) bleibt ungenutzt.

---

## BUGS FIXED

> هر مورد یک خط؛ شرح کامل: `git show afad3ab:PROJECT_MAP.md`.

- ✅ [2026-09-16] L.2c: Tabellen von „verb-sein"/„verb-haben" nicht darstellbar
- ✅ [2026-09-16] L.1b: Index `user_categories_uid` war für drift unsichtbar
- ✅ [2026-09-16] V.2: App-Start las jede Wortkarte einzeln
- ✅ [2026-09-16] S.6: Umbenennen einer Liste kostete beim Abgleich Wörter
- ✅ [2026-09-15] S.5: Sicherung trug ~830 App-Wörter; Entfernungen kamen beim Zusammenführen zurück
- ✅ [2026-09-15] B-12: Sicherung verlor die B-10-Grammatikfelder eigener Wörter
- ✅ [2026-09-15] B-11: App und Sicherung lasen verschiedene Ablagen
- ✅ [2026-09-15] Puzzling-Bruch in den Einstellungen (فاز S)
- ✅ [2026-06-30] Phase 8 (جزئی): RevenueCat SDK کامل + Native Splash — ⛔ RevenueCat später entfernt (2026-09-13)
- ✅ [2026-06-30] Phase 7: Bilingual Audit — 100+ localization keys اضافه شدند
- ✅ [2026-06-29] B-4: Grammatik home لینک اشتباه + Prüfungen topic quiz
- ✅ [2026-06-29] B-1: Container color + decoration conflict
- ✅ [2026-06-29] B-2: SQLite UNIQUE constraint 2067

## BACKLOG / UPCOMING CHANGES

> مرجع کامل و به‌روز: PLAN.md. اینجا فقط وضعیت (2026-09-23):

- ✅ **انجام شد:** B-3 · R-1 (full form = R-2.1، 2026-09-22) · R-3 · R-4 · R-5 · R-6 · R-7 · L.5f (2026-09-20) · L.5d (عملاً با فاز P؛ فقط «سطح کاربر» نیامده)
- ⏳ **بعد از انتشار:** R-2.2 (detail view کامل Präpositionen) · L.5b ترجمه‌ی زیر متن · L.5c تمرین از همه‌ی محتوا · L.5e آزمون بعد از هر بخش
- ⏸️ **بعد از همه‌ی مراحل کلمه:** مرحله‌ی آخر (۴) شبکه‌ی کلمات ⇒ (۵) کنترل نهایی کلمات (PLAN «🕸️» و «✅»)
- 🔔 **یادآوری برای Claude (Lukas، 2026-11-23) — بعد از تمام شدن همه‌ی کلمه‌ها:** از Lukas بخواه (۱) کتاب‌هایی را که در iCloud خودش دارد (۲) همه‌ی جزوه‌ها و کتاب‌های تلگرام «VIP lukasalmani files» و (۳) فایل‌های پوشه‌ی «für VOX» در iCloud را بفرستد (منبع بخش‌های باقی‌مانده‌ی Grammatik و Auswendiglernen، Lukas 2026-12-28). (PLAN «⏭️ بعد از انتشار»)
- ⏸️ **بعد از تمام شدن همه‌ی بخش‌ها، قبل از بازبینی نهایی:** فاز M محتوای فروشی (بسته‌ها + کد دسترسی، PLAN «💎 فاز M»)
- ⏸️ **بعد از تمام شدن کل اپ:** فاز K درس‌بندی + تمرین/آزمون + مدال Lernpfad (PLAN «🎓 فاز K»)
- ⛔ **تصمیم Lukas لازم:** L.5a صفحه‌ی پیشرفت · L.5g ⛔⛔ ساختار دو لایه‌ی Lesen/اخبار (قبل از شروع بپرس، حدس نزن)
- ⚠️ `core/content/content_registry.dart` فعلاً فقط فهرست است؛ هیچ فایلی import‌اش نمی‌کند (2026-09-22). ✅ **2026-11-11 gelöscht** (Audit Paket 5) — Deck-Listen stehen in den jeweiligen Screens.

---

## ⭐ اصول معماری پایه (هر Session باید رعایت شود)

### اصل ۱: Component Isolation (ارجاع‌دهی) — مهم‌ترین قانون
**قانون:** هیچ Screen‌ای اجازه ندارد کد ظاهر (رنگ، شکل، سایز، padding) یک کامپوننت قابل ارجاع را درون خودش تعریف کند.

- کد ظاهر دکمه‌ها → فقط در `core/widgets/vox_button.dart`
- کد ظاهر badge‌ها → فقط در `core/widgets/vox_badge.dart`
- کد ظاهر فیلترها → فقط در `core/widgets/filter_accordion.dart`
- کد ظاهر صفحه‌ی ورودی بخش‌ها و دک‌ها (کارت بالا + ردیف‌های منو) → فقط در `core/widgets/bereich_menue.dart`
- نام حالت‌ها (Akkusativ، Doppelakkusativ …) → فقط در `core/constants/kasus_namen.dart`
- رنگ‌ها → فقط در `core/constants/app_colors.dart`
- BoxDecoration‌های مشترک → فقط در `core/theme/app_decorations.dart`

Screen‌ها فقط این کامپوننت‌ها را **صدا می‌زنند** — کد ظاهر نمی‌نویسند.

### اصل ۲: One Screen — Two Locations (یک صفحه، دو مکان نمایش)
هیچ صفحه‌ای دوبار ساخته نمی‌شود — فقط ارجاع داده می‌شود:

| صفحه | مکان اول | مکان دوم |
|------|-----------|-----------|
| `deck_grammatik_screen.dart` (Konnektoren، NVV) | Deck → Grammatik | Grammatik → Ordner → Lektion |
| `deck_grammatik_screen.dart` (`dativ_verben`، `reflexiv_verben`، `trennbar_verben`، `unregelm_verben`، `modalverben`، `positionsverben`، `verb_praep`، `praepositionen`؛ از 2026-12-25، دک‌های بعدی هم) | دک → Grammatik: فهرست درس‌های همان دک از کاتالوگ | درس‌ها در Grammatik، هر کدام در سطح خودش |
| `nvv_grammar_screen.dart` | NVV home → grammar | Grammatik home → NVV |
| آزمون درس‌ها `buch:konnektoren` (به‌جای `konnektoren_quiz_screen.dart`، حذف 2026-12-17) | Konnektoren home → Prüfung | Prüfungen → Konnektoren |
| `dativ_verben_quiz_screen.dart` | Dativ home → quiz | Prüfungen → Dativ quiz |
| تمرین‌های NVV و Redemittel (به‌جای `nvv_quiz_screen.dart` و `redemittel_1010_quiz_screen.dart`، حذف 2026-12-17) | دکمه‌ی 🏋 دک | Prüfungen::Übungen (موضوع = دک) · لایتنر «Übungen › دک › سطح › درس» |
| ~~`praepositionen_quiz_screen.dart`~~ (حذف 2026-12-17، کد مرده) | — | — |
| تمرین‌های درس‌های گرامر (به‌جای `grammatik_uebung_screen.dart`، حذف 2026-12-17) | درس گرامر → «تمرین این درس» | Prüfungen::Übungen، فیلتر «گرامر» |
| `grammatik_pruefung_screen.dart` (آزمون گرامری، 2026-12-25) | Prüfungen › Prüfung › Grammatikprüfung | درس گرامر → دکمه‌ی «آزمون» (فقط همان درس) |

**📋 فهرست دک‌ها:** **فهرست هر دک Auswendiglernen = خود صفحه‌ی Wortschatz با فیلتر همان دک، و هرگز چیز بیشتری نشان نمی‌دهد** (Lukas، 2026-12-06 و 2026-12-22: «همیشه این صفحه، همان Wortschatz ولی با فیلتر مربوطه هست، هیچ وقت چیز بیشتری نشان نمیدهد») ⇒ `wortschatz_list_screen.dart` با `buch` (فیلتر دک: `deckFilterProvider`، جدا از فیلتر «همه‌ی کلمه‌ها»).

**🗂️ تمرین‌ها — یک مجموعه، چهار جا (Lukas، 2026-12-17؛ ساختار ✅ 2026-12-17: `pruefungen/data/uebungen_katalog.dart` منبع واحد، `uebungen_screen.dart`، لینک `uebungen_link.dart`، دک‌های `std:uebungen:*`):** همه‌ی تمرین‌ها یک جای اصلی دارند: صفحه‌ی **`Prüfungen::Übungen`** (ظاهر مثل Wortschatz: فهرست + فیلتر/مرتب‌سازی بر اساس سطح، درس، موضوع، نوع تمرین). سه جای دیگر صفحه‌ی تازه نمی‌سازند و فقط لینک می‌دهند: Grammatik (دکمه‌ی «تمرین» هر موضوع ⇒ `Prüfungen::Übungen::<موضوع>`، مثلاً Nebensatz) · Auswendiglernen (دکمه‌ی تمرین هر دک ⇒ `Prüfungen::Übungen::<دک>`، مثلاً Konnektoren) · Wortschatz::Leitner (همان تمرین‌ها با سطح/درس Prüfungen؛ قوانین مرور: تصمیم ۸ در `docs/zukunft/UEBUNGEN.md`). **در هیچ جای دیگر تمرین جداگانه ساخته یا نمایش داده نمی‌شود**؛ لایتنر فقط ترتیب را عوض می‌کند (سطح A1–C2، بعد درس): Deckهای آماده «Übungen › سطح › درس» (درس ۲۰ کلمه، دفترچه/مرور)، و **همین تقسیم در Prüfungen::Übungen فیلتر است**. شکل هر تمرین ثابت؛ جعبه فقط در لایتنر. تمرین‌های قدیمی که جداگانه یا جای اشتباه‌اند به همین ساختار منتقل می‌شوند. جزئیات: `docs/zukunft/UEBUNGEN.md` بخش «🗂️ قوانین Lukas (2026-12-17)».

**🔒 یک منبع، یک کد (Lukas، 2026-12-25، REGELN ۳.۱۱):** هر گرامر، تمرین و آزمون یک بار وجود دارد و همه‌ی جاها همان را نشان می‌دهند؛ تغییر در منبع، خودکار همه‌جا دیده می‌شود. **گرامر:** `assets/data/grammatik/*.json` + `grammatik_katalog.json` ⇒ `GrammatikLektionScreen` ⇒ بخش Grammatik و دکمه‌ی Grammatik دک. **تمرین:** `festeUebungenProvider` (گرامر، Quizها) و کارت‌های کلمه ⇒ `uebungenKatalogProvider` ⇒ `UebungFrageAnsicht` ⇒ Prüfungen › Übungen، دکمه‌ی Übung دک، آخر درس، لایتنر. **آزمون:** `LektionenScreen` / `LektionsPruefungScreen` ⇒ Prüfungen › Prüfung و دکمه‌ی Prüfung دک. **آزمون گرامری (2026-12-25):** `grammatikPruefungenProvider` (= تمرین‌های همان درس) ⇒ `GrammatikPruefungScreen` ⇒ Prüfungen › Prüfung › Grammatikprüfung و دکمه‌ی «آزمون» کنار «تمرین» آخر هر درس Grammatik (از داخل دک نه). ساعت، خروج و نتیجه‌ی همه‌ی آزمون‌ها: `pruefungen/widgets/pruefungs_ablauf.dart`؛ ظاهر پوشه‌ها: `pruefungs_ordner.dart`. نگهبان: `test/eine_quelle_test.dart`.

**🧭 ساختار Grammatik و Prüfungen › Übungen (Lukas، 2026-12-25 — ✅ ساختار ساخته شد؛ `docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md`):** دو جای اصلی: هر گرامر در Grammatik، هر تمرین در Prüfungen › Übungen؛ دک‌های Auswendiglernen، لایتنر و آخر هر درس گرامر فقط همان را نشان می‌دهند. ترتیب همه‌جا: سطح A1–C2 ⇐ دسته (Grammatik · Auswendiglernen · آزمون‌ها · Wörter) ⇐ Lektion. هر درس گرامر فقط یک سطح دارد؛ گرامر چندسطحی = چند درس به هم وصل. یک فهرست موضوع مشترک برای گرامر و تمرین. Prüfungen = آموزش · تمرین · آزمون. **گرامر از داخل دک هیچ تمرینی نشان نمی‌دهد؛ در بخش اصلی Grammatik آخر هر درس نشان می‌دهد.** دکمه‌ی Übung هر دک تمرین‌های گرامر همان دک را هم دارد. دک‌های آزمونی: `B2 › Auswendiglernen › ÖSD Redemittel`؛ `B2 › ÖSD` فقط تمرین‌های شبیه آزمون. فیلترها: تمرین ۸، گرامر ۵ (فهرست در همان فایل).

**🎚️ سطح تمرین (Lukas، 2026-12-21، deck ⑥ «۴ف»):** سطح هر تمرین = سطح کلمه، **مگر** نوع تمرین حداقل سطح داشته باشد (`uebungMindestNiveau` در `leitner/data/uebung_fragen.dart`: Konjunktiv II ⇒ B2، Konjunktiv I ⇒ C1) ⇐ سطح = بالاتریِ این دو (`uebungNiveau`). همین قاعده در هر سه جا: `uebungen_katalog.dart` (فیلتر سطح/درس)، `standard_decks.dart` (کلمه در «Übungen › B2» هم می‌آید — `uebungZusatzNiveaus`)، `leitner_controller.dart` (در دک «Übungen › سطح» فقط تمرین‌های همان سطح).

**نکته فنی**: quiz routes اکنون اگر `extra` null باشد، داده را خودشان از provider بارگذاری می‌کنند (Consumer loader در `app_router.dart`)

### اصل ۳: Content-Aware Filters (فیلتر متناسب با محتوا)
فیلترهای هر صفحه باید با محتوای همان صفحه تطابق داشته باشند.
**تعداد کشوها نامحدود** — هر صفحه `List<FilterOption>` خودش را تعریف می‌کند.

| صفحه | کشو ۱ (Niveau) | کشو ۲ (Art/Kasus) | کشو ۳ |
|------|----------------|-------------------|--------|
| Konnektoren | A1–C1 | Nullposition، Nebensatz، Hauptsatz | Semantik (kausal، konzessiv...) |
| Dativ Verben | A1–B2 | Dativ، Akkusativ | — |
| NVV | A1–C1 | — | Thema |
| Präpositionen | A1–C1 | an، auf، für، mit، über، von، zu... | Verb/Nomen/Adjektiv |
| Wortschatz | A1–C1 | Verb، Nomen، Adjektiv، Konnektor... | — |

`FilterAccordion` ظاهر ثابت دارد — محتوای گزینه‌ها از هر Screen به آن داده می‌شود (`List<FilterOption>`).

### اصل ۴: آپدیت فوری نقشه و پلن
بعد از **هر تغییر** (فایل جدید، حذف، تغییر ساختار):
1. `PROJECT_MAP.md` → ورودی فایل مربوطه آپدیت شود
2. `PLAN.md` → تیک بزن یا task جدید اضافه کن
این دو فایل مثل منو/فهرست راهنما هستند — باید همیشه به‌روز باشند.

### ⭐ اصل ۵: هر محتوای جدید از اول دوزبانه (فارسی + انگلیسی) — فاز L3
> قانون کاربر (2026-07-07): همه محتواها و تغییرات آینده باید **از ابتدا و بدون خطا**
> دوزبانه اضافه شوند. آلمانی همیشه دست‌نخورده.

**Definition of Done برای هر محتوای جدید:**
1. **JSON-Asset**: هر فیلد متنیِ زبان دوم همیشه **جفت** است: `*_fa` **و** `*_en`
   (هرگز فقط fa؛ en خالی هم ممنوع). آلمانی: `*_de` جدا و تغییرناپذیر.
2. **Screen**: هیچ‌وقت `xxxFa` مستقیم render نشود — فقط از این سه راه:
   `AppL10n.meaning(context, fa:, en:)` · `AppL10n.isFa(context)` ·
   الگوی `_loc(context, map, 'base')` (نمونه: trennbar_grammar_screen)
   ⚠️ در `initState` از `AppL10n.activeLang` استفاده کن، نه context (نمونه: nvv_quiz)
3. **برچسب UI جدید**: فقط کلید کاتالوگ — و کلید هم‌زمان در هر دو map (fa و en) در
   `app_l10n.dart` اضافه شود (گیت پاریتی).
4. **گیت‌ها قبل از اتمام کار** (باید صفر/سبز باشند):
   · `flutter analyze`
   · پاریتی کاتالوگ: تعداد کلیدهای fa == en
   · اسکریپت asset-audit: هیچ `*_fa` بدون `*_en` در JSON جدید
   · `grep -rnE "\\.(example|meaning|title|explanation)Fa" lib/features --include='*.dart' | grep Text` → هر hit باید داخل AppL10n.meaning باشد

### ⭐ اصل ۶: پیشرفت لایتنر همیشه «کلمه × تمرین» — هر تمرین وضعیت جدا (Lukas، 2026-11-25)
- **الان** لایتنر فقط تمرین **معنی** دارد. **بعداً** (فاز X.5): آرتیکل · معنی برعکس · جای خالی · جمله‌سازی · املا · حرف اضافه · انواع کلمه (اسم/فعل/صفت هم‌خانواده با حرف اضافه‌ی خودشان؛ مثال: `sich interessieren für` ⇒ `das Interesse an` ⇒ `interessiert an` = سه سؤال جدا). فهرست نهایی را Claude به‌موقع از Lukas می‌پرسد.
- جعبه، موعد و حالت «یاد گرفته‌شده» **برای هر تمرین جدا** ذخیره و نمایش داده می‌شوند: یک کلمه می‌تواند در معنی جعبه‌ی ۱ و در آرتیکل جعبه‌ی آخر باشد. جواب یک تمرین فقط ردیف همان تمرین را عوض می‌کند؛ هرگز کپی/میانگین بین تمرین‌ها.
- پیاده‌سازی موجود: جدول `leitner_fortschritt` (کلید: id کلمه + id تمرین)، id تمرین‌ها در `lib/core/leitner/leitner_regeln.dart` (متن ⇒ تمرین تازه بدون مهاجرت). ادغام پشتیبان هم برای هر «کلمه × تمرین». شرح کامل: `docs/zukunft/PHASE_X.md` بخش «🎯».

- **ادامه (Lukas، 2026-12-01):** فهرست کامل تمرین‌ها و ترتیب ساخت ⇒ `docs/zukunft/UEBUNGEN.md`. سختی شکل سؤال با جعبه: جعبه‌ی ۱–۲ گزینه‌ای، از ۳ به بعد نوشتنی.
- **سه حالت (Lukas، 2026-12-07، UEBUNGEN.md تصمیم ۸):** (الف) تمرین آزاد در Auswendiglernen — `UebungSitzungScreen(frei: true)`، بی‌سقف، بدون ثبت · (ب) لایتنر — `leitner_start_auswahl.dart` (۴ گزینه) + `LeitnerReviewScreen(art:)`، سؤال‌های تمرین (`UebungFrageAnsicht`) تصادفی بین کارت‌ها، همان قاعده‌ی جعبه (غلط ⇒ ۱)، سقف هر تمرین در `Decks.uebungLimits` · (ج) آزمون درس‌ها — `leitner/data/lektion_pruefung.dart` + `screens/lektion_pruefung_screen.dart` (۲۰ کلمه، ۳۰ ثانیه، فقط نمره ⇒ `PruefungsErgebnis` art `lektion`، Selbstlernen ← `pruefungs_ergebnisse_screen.dart`).
- **تمرین‌های deck ③ (Lukas، 2026-12-07، ۴د):** `leitner/data/kasus_fragen.dart` — `kasus_typ` · `kasus_artikel` · `kasus_pronomen` · `kasus_stellung` (چیدن تکه‌ها: `UebungFrage.bausteine`، نمایش در `UebungFrageAnsicht`) · `stammformen`؛ داده‌ی فهرست: `kasus_karte` (پرامپت Regel 30)، `kasus_saetze`، `formen3` (`vokab_index.dart`) + کارت‌های جمله (`zusammenfassung` با `details.satz`، نمایش در `zusammenfassung_karte.dart`). ردیف deck ⇒ کارت: فیلد `karte` در `dativ_akkusativ_data.json` (`DativVerb.karte`).
- **تمرین‌های deck ④ (Lukas، 2026-12-07/08، ۴ه):** `leitner/data/reflexiv_fragen.dart` — `refl_pronomen` (ضمیر در جمله، همیشه تایپی، بدون راهنمای نوع کلمه) · `refl_kasus` (فقط mich/mir/dich/dir) · `refl_mit_ohne` (با sich یا بی sich؛ جمله‌های بدون sich، جای خالی قبل از اولین مفعول، جواب «—») · `refl_stammformen` (wäscht sich · wusch sich · hat sich gewaschen — `formen3` در فهرست برای فعل‌های reflexiv؛ اگر فعل جمله با فعل کارت فرق دارد، مثل «sich scheiden lassen»، سؤالی نیست). حرف اضافه = `praep_praeposition` روی کارت‌های حرف اضافه. ردیف deck ⇒ کارت‌ها: `karte` و `karten` در `reflexiv_data.json` (`ReflexivVerb.karte/karten`)؛ کتاب `reflexivverben` = همان ترتیب. آموزش ویژه (2026-12-08): بخش‌های `spezial_mich_mir`/`spezial_fest_weg` در `reflexiv_grammar.json`، برچسب از `sich_fest` (`ReflexivVerb.sichFest` ⇒ `DeckKartenListe.etiketten`)، کارت بالای فهرست (`DeckKartenListe.kopf`).
- **تمرین‌های deck ⑤ (Lukas، 2026-12-08/09، ۴و):** `leitner/data/trennbar_fragen.dart` — `trenn_art` (جدا می‌شود یا نه؛ معنی کارت راهنماست، برای فعل‌های دوگانه) · `trenn_satz` (پیشوند جدا در جمله‌ی deck، همیشه تایپی، فقط اگر یک بار در جمله است) · `trenn_partizip` (جای ge-؛ بدون ge در Partizip ⇒ بدون سؤال) · `trenn_zu` (abzuholen / zu verstehen) · `trenn_grundverb` (holen ⇒ ___holen) · `trenn_stammformen` (holt ab / abholt؛ versteht / steht ver). داده: `praefix` در فهرست (`vokabPraefixEintrag`: فقط با `details.praefix`، نه برای کارت حرف اضافه، `sich` اگر reflexiv obligatorisch) + `formen3` برای همه‌ی فعل‌های پیشونددار ⇒ تمرین‌ها برای هر فعل پیشونددار کار می‌کنند (deck «Verben mit Präfix» هم). ردیف deck ⇒ `karte`/`karten` در `trennbar_data.json`؛ کتاب `trennbare_untrennbare_verben` = همان ترتیب. آموزش ویژه (2026-12-09): `spezial_lektionen` در `trennbar_grammar.json` (بالای `TrennbarGrammarScreen`، آزمون کوچک `_MiniQuiz` از `quiz`)، برچسب از `trennbar` هر ردیف (`TrennbarVerb.trennbar` ⇒ `DeckKartenListe.etiketten`)، کارت بالای فهرست (`kopf`).
- **تمرین‌های deck ⑥ (Lukas، 2026-12-09، ساخت 2026-12-14، ۴ط):** `leitner/data/unregelm_fragen.dart` — `unregelm_formen` (یک شکل از سه شکل اصلی ⇒ شکل دیگر، تایپی) · `unregelm_infinitiv` (ist gegangen ⇒ gehen، تایپی؛ اگر Partizip = مصدر، سؤالی نیست) · `unregelm_hilfsverb` (hat / ist، همیشه دو گزینه) · `unregelm_praesens` (du / er زمان حال، تایپی؛ reflexiv obligatorisch نه) · `unregelm_ablaut` (گروه صدا، ۴ گزینه از `unregelmAblautGruppen`؛ فقط `verbklasse: stark` با `ablaut` روی کارت — gemischt/unregelmaessig/مدال سؤالی ندارند) · `unregelm_satz` (کارت جمله‌ی deck، Partizip II یا اولین کلمه‌ی شکل Präteritum جای خالی، تایپی، فقط ترجمه راهنما). داده: `unregelm` در فهرست (`vokabUnregelmEintrag`: فقط کارتی که جمله‌ی deck با `quelle: unregelm_verben` دارد) + `formen3`. `verbklasse`/`ablaut` روی ۷۳ کارت deck از شکل‌های خود کارت پر شد (2026-12-14؛ خانواده‌ی gehen ⇐ stark e-i-a طبق Regel 22). کتاب `unregelmaessige_verben` = ۱۷۰ کارت + ۳۴۰ کارت جمله؛ در Prüfungen هم هست. صفحه‌های قدیمی جزئیات/Quiz و `VerbClassBadge` حذف.
- **تمرین‌های deck ⑦ Modalverben (Lukas، 2026-12-14، ۴ی):** `leitner/data/modal_fragen.dart` — `modal_wahl` (فعل مدال در جای خالی جمله، ۴ گزینه از همان شخص و زمان؛ جفت‌هایی که فارسی‌شان یکی است — müssen/sollen «باید»، wollen/möchten «می‌خواهم» — هرگز گزینه‌ی هم نیستند) · `modal_konjugation` (تایپی؛ wir/sie = مصدر ⇒ سؤال نمی‌شود؛ möchten = Konjunktiv II از mögen، بدون Präteritum) · `modal_bedeutung` (فقط جمله‌ی منفی: nicht müssen ↔ nicht dürfen، دو گزینه) · `modal_stellung` (تکه‌ها: فعل مدال/haben + مصدر(ها)؛ اگر فعل مدال اول جمله باشد سؤال نمی‌شود) · `modal_perfekt` (مصدر آخر تایپی: können نه gekonnt) · `modal_hoeflich` (Konjunktiv II تایپی؛ اگر با Präteritum یکی است ⇒ سؤال نمی‌شود). داده: فیلد `modal` در Index (`vokabModalEintrag`، فقط کارت ردیف‌های deck = کارتی با `deck_hinweise` quelle modalverben) + کارت‌های جمله‌ی deck. تست: `test/modal_fragen_test.dart`.
- **تمرین‌های deck ⑧ Konnektoren (Lukas، 2026-12-16/17، ۴ک (د)):** `leitner/data/konnektor_fragen.dart` — `konn_stellung` (جای فعل بعد از کانکتور: آخر · بلافاصله بعد · بدون تغییر؛ بدون حرف اضافه و دوبخشی) · `konn_bausteine` (دو تکه: فعل صرف‌شده + بقیه‌ی بخش جمله، فقط Verb am Ende و Inversion؛ چون جای کلمه‌های وسط آزاد است، ترتیب طولانی‌تر چند جواب درست داشت؛ zu-Infinitiv، کاما بلافاصله بعد از کانکتور و ضمیر/حرف تعریف در جای فعل ⇒ سؤال نمی‌شود) · `konn_umformung` (سه‌تایی‌های ثابت `konnUmformungen`: weil/deshalb/wegen، da/daher/aufgrund، obwohl/trotzdem/trotz، statt dass/stattdessen/statt، indem/dadurch/mittels، so dass/folglich/infolge) · `konn_zweiteilig` (بخش دوم تایپی؛ teils … teils و je … desto/umso ⇒ سؤال نمی‌شود) · `konn_kasus` (فقط اگر کارت و deck یکی‌اند؛ binnen و entlang بیرون) · `konn_verwechsel` (گزینه‌ها از `confusable_with`، فقط نوع دیگر — جز aber/sondern — هرگز هم‌ترجمه، هرگز دوبخشی) · `konn_gruppe` (Fachwort kausal/konzessiv …، بدون ترجمه چون جواب را لو می‌داد). داده: فیلد `konnektor` در Index (`vokabKonnektorZeilen` در `vokab_index.dart`؛ `tool/vokab_index.dart` و تست «Index frisch» فایل `assets/data/konnektoren_data.json` را می‌دهند) + کارت‌های جمله. تست: `test/konnektor_fragen_test.dart`.
- **تمرین‌های deck ① (Lukas، 2026-12-19، ۴ل):** `leitner/data/nva_fragen.dart` — شش نوع کنار پنج نوع قبلی `uebung_fragen.dart`: `nva_schreiben` (املا، تایپی) · `nva_bedeutung` (معنی در جمله، ۴ گزینه به زبان کاربر: `UebungFrage.optionenText`) · `nva_umgekehrt` (کارت برعکس) · `nva_wahl_wort` (اسم/فعل/صفت در جای خالی از شکل‌های خانواده) · `nva_wahl_praep` (حرف اضافه در جای خالی) · `nva_formen` (یکی داده شده، بقیه در چند خانه: `UebungFrage.felder`/`teilAntworten`، `UebungTippFeld(felder:)`). داده: فیلد `nva` در Index = کارت‌های کتاب `nomen_verb_adjektiv_praeposition` (`vokabNvaKarten`؛ `tool/vokab_index.dart` و تست «Index frisch» `assets/buecher/buecher.json` را می‌دهند) + `luecke` + خانواده‌ی مادر. تست: `test/nva_fragen_test.dart`.

### ⭐ اصل ۷: تمرین از داده‌ی کارت ساخته می‌شود، نه از Deck (Lukas، 2026-12-01)
- هر تمرین از فیلدهای خود کارت ساخته می‌شود (مثلاً `rektion` ⇒ تمرین حالت و حرف اضافه). کارتی که فیلد را ندارد، آن تمرین را ندارد (قاعده‌ی ۳). هیچ تمرینی برای یک کلمه جدا ذخیره نمی‌شود ⇒ کارت‌های فعلی و آینده خودکار تمرین می‌گیرند.
- هر کلمه یک کارت و برای هر تمرین یک پیشرفت؛ همان تمرین در هر Deck و هر دسته‌ی Auswendiglernen همان جعبه را نشان می‌دهد.
- شکل‌های سؤال (گزینه‌ای، نوشتنی، چیدنی، جور کردن، شنیداری، جدول) یک بار ساخته می‌شوند و همه‌ی تمرین‌ها از آن‌ها استفاده می‌کنند.
- دسته‌های گرامری Auswendiglernen (Adjektivdeklination، Tempusformen، Relativsatz، A2 Zusammenfassung) کارت کلمه نمی‌شوند؛ تمرینشان در بخش گرامر است.
- بازنویسی کارت‌های Auswendiglernen: هیچ چیز حذف نمی‌شود (قانون R-2.2)؛ داده‌ای که در پرامپت جا ندارد، اول به پرامپت و `vokab_schema.dart` اضافه می‌شود (جدول بخش ۳ در `UEBUNGEN.md`).

- **نوع کارت تازه‌ی `ausdruck` (Lukas، 2026-12-06):** عبارت‌ها (NVV، Redewendung، Redemittel) کارت خودشان را دارند (`assets/vocab/ausdruck/`، پرامپت Regel 23)؛ `details.bestandteile` آن‌ها را به کارت کلمه‌هایشان وصل می‌کند؛ نماد ندارند (`GrammatikonDescriptor.keinSymbol` — painter چیزی نمی‌کشد). فیلدهای تازه‌ی فعل/کانکتور/مثال: پرامپت Regel 22، بررسی در `_pruefeRegel22` (`vokab_schema.dart`).
- **`weitere_beispiele` (Lukas، 2026-12-06، پرامپت Regel 24):** جمله‌های deckهای Auswendiglernen عیناً در کارت کلمه (با `quelle` = کلید deck)، بخش «مثال‌های بیشتر» زیر Beispiele. قاعده‌ی «genau 2» فقط برای `beispiele`. نگهبان: `test/deck_uebernahme_test.dart` + `test/auswendig_wache_test.dart` (متن deck هرگز کم نمی‌شود).

### ⭐ اصل ۸: Auswendiglernen = Wortschatz (Lukas، 2026-12-06)
- **هر دسته‌ی Auswendiglernen** در «همه‌ی کلمه‌ها» یک فیلتر (کتاب‌ها) و در لایتنر یک Deck پیش‌فرض (VOX-Bücher) دارد؛ منبع واحد: `assets/buecher/buecher.json` ⇒ `karten` = id کارت‌های پرامپت (نه جدول قدیمی `Words`). استثنا (تأیید Lukas 2026-12-06): Relativsatz، Adjektivdeklination، Tempusformen، A2 Zusammenfassung و Redewendungen — گرامری‌ها تمرین و آزمونشان را در بخش گرامر می‌گیرند و به همان‌جا وصل‌اند (اصل ۲).
- کارت‌های دسته‌ها **همان ظاهر و محتوای کارت Wortschatz** را دارند، در Wortschatz هم دیده می‌شوند و دکمه‌ی لایتنر دارند؛ تمرین و آزمون از همه‌شان.
- **هر دسته بدون استثنا** همه‌ی نوع تمرین و آزمون را دارد (شکل‌های سؤال اصل ۷ + تمرین مخصوص دسته + آزمون).
- **هر دسته** طبق پرامپت کلمه بازنویسی می‌شود؛ هر کلمه‌ی دسته قابل لمس ⇒ صفحه‌ی کامل کلمه (لایتنر، تمرین، همه‌ی فیلدها).
- جزئیات و جدول وضع فعلی: `docs/zukunft/UEBUNGEN.md` بخش «📌».
- **پرامپت Regel 25/26 (Lukas 2026-12-06):** `frage_sache`/`frage_person`/`register` در هر الگوی حرف اضافه (نمایش: `DetailsRenderer.musterZusatz`) · `deck_hinweise` = نکته‌های deck عیناً (بخش «نکته‌های دسته» در `wort_karte_inhalt.dart`). بررسی: `vokab_schema.dart`.

### ⭐ اصل ۹: کارت مادر — هر کلمه یک خانواده (Lukas، 2026-12-06)
- **هر ردیف Auswendiglernen خودش یک کارت کامل Wortschatz است** (نه صفحه‌ی جدای deck): همان یک کارت در deckها و در Wortschatz، با دکمه‌ی لایتنر و همه‌ی فیلدها. هر حالت یک کارت (sich freuen auf ≠ sich freuen über؛ das Interesse an ≠ interessiert an). محتوا = کپی کامل کارت پایه (فعل چندمعنی: کارت همان معنی + کارت اصلی) + محتوای deck؛ چیزی کم نمی‌شود.
- **کارت مادر** = همه‌ی معنی‌های یک کلمه + همه‌ی حالت‌های فعل/اسم/صفتِ همان کلمه + همه‌ی کارت‌های حرف اضافه (مثلاً مادر unterhalten = ۶ معنی + die Unterhaltung + sich unterhalten über + die Unterhaltung über). بر اساس **کلمه**، نه گروه‌بندی معنایی deck. همه‌جا یکسان و ثابت.
- **پیاده‌سازی:** فیلد `mutter` روی کارت (id پایه‌ی کلمه‌ی مادر)؛ `vokab_index.dart` بر اساس `mutter ?? id پایه` گروه می‌کند و مادر «الف» (`<id پایه>__alle`) را می‌سازد — فایل جدا ندارد. معنی‌های واقعی (homograph) جدا از «اعضای خانواده» علامت می‌خورند.
- **نمایش در deck:** فقط مادر + کارت‌های مربوط به همان deck (deck ② بدون اسم/صفت). فهرست deck = همان ردیف Wortschatz.
- **لایتنر:** هر deck از اول یک Deck آماده با پیش‌فرض «دفترچه». **تمرین هر deck** روی موضوع خودش.
- طرح کامل و پنج مرحله: `docs/zukunft/UEBUNGEN.md` بخش «🧩» و مرحله‌ی ۴ح.
- **کارت حرف اضافه (Regel 28):** id = wort + حرف اضافه (`verb_sich_freuen_auf`)، `praep_karte` {praeposition، kasus، ohne_praeposition}، `hinweis_vorne` فقط وقتی جلوی کارت‌ها یکسان است. کارت لایتنر: `lib/features/vokabular/data/wort_familie.dart` + `archiv_flash_card.dart`.
- **فعل دوگانه / Wechselpräfix (Regel 31، Lukas 2026-12-07):** هر معنی یک کارت با `trennbar` خودش؛ کارت مادر دو بخش «جداشدنی / جدانشدنی» + راهنمای تأکید (ÜBER·legen / über·LEGEN)، فقط در کد: `lib/features/vokabular/data/betonung.dart`، `widgets/betonungs_zeile.dart`، `BedeutungsRaster` در `uebersicht_karte.dart`، خط تأکید در `WortKarteKopf`. تست: `test/betonung_test.dart`.
- **«Verben mit Präfix» (Lukas 2026-12-07):** فیلتر Wortschatz (بخش `FilterBereich.praefix`: جداشدنی · جدانشدنی · Doppelformen) و گروه deck پیش‌فرض لایتنر `std:praefix` (Trennbar · Untrennbar · Doppelformen؛ مثل بقیه دفترچه، قابل تبدیل به مرور). یک منبع: `wortschatzPraefixGruppen` در `wortschatz_filter.dart` روی فیلدهای index (`praefix_art`، `praefix_arten`، `doppelform` در `vokab_index.dart`). جدانشدنی فقط با `details.praefix`. کلمه‌ی تازه خودکار وارد می‌شود.
- **کارت خلاصه (Lukas 2026-12-06، Regel 29):** wortart `zusammenfassung` — یکی برای هر کلمه در هر deck؛ جلو عبارت fa/en، پشت شکل‌های همان کلمه + حرف اضافه‌ها؛ جزو هیچ مادری نیست؛ `lib/features/vokabular/widgets/zusammenfassung_karte.dart`، `deckZeilen(deck:)`.
- **حذف رسمی شناسه (L.1a، تصمیم Lukas 2026-12-06):** تنها راه حذف یک id منتشرشده = افزودن به `assets/leitner/entfernte_ids.json` (تاریخ، دلیل، جایگزین). `tool/vokab_ids_pruefen.dart` فقط همین‌ها را می‌پذیرد؛ `lib/core/database/entfernte_karten.dart` هنگام شروع اپ و در `UserStateRepository.anwenden` آن‌ها را از لایتنر، Deck، عضویت‌ها و یادداشت‌ها پاک می‌کند.

---

## KEY CONVENTIONS

### سر هر فایل dart:
```dart
// FILE: lib/features/wortschatz/screens/word_detail_screen.dart
// DEPS: word_controller.dart, word_model.dart, article_badge.dart
// EXPORTS: WordDetailScreen
// PURPOSE: جزئیات کامل کلمه + دکمه‌های action (audio، leitner، category، quiz)
```

### آرتیکل رنگ‌ها (ArticleColors):
- der → 0xFF1E6FDB (blue)
- die → 0xFFDB1E1E (red)
- das → 0xFF1EDB6F (green)
- null → Colors.grey

### withValues vs withOpacity:
- همیشه `color.withValues(alpha: x)` — نه `withOpacity(x)` (deprecated)

### Provider pattern:
- دیتابیس: `databaseProvider` در word_controller.dart (singleton با onDispose)
- DAO providers: `wordDaoProvider`، `leitnerDaoProvider`، `categoryDaoProvider`
- هر فاز controller خودش را دارد، از databaseProvider می‌خواند

### Drift imports:
- در DAO ها: `import 'package:drift/drift.dart';` (کامل)
- در controller ها که فقط Value لازم دارند: `import 'package:drift/drift.dart' show Value;`

### دسته‌های کاربر:
- ارجاعی (wordIds only) — نه کپی کلمه
- CategoryWords(categoryId, wordId) با composite PK

### Navigation:
- push برای صفحه‌های داخل یک بخش: `context.push('/wortschatz/word/$id')`
- go برای تغییر بخش اصلی: `context.go(AppRoutes.wortschatz)`
- extra برای data: `context.push('/path', extra: data)` → `state.extra as Type?`

---

## DATABASE TABLES (drift — schema v12)
> ⚠️ تغییر فقط با: `schemaVersion` بالا + migration + اجرای `build-runner.yml` روی شاخه (L.1b). جدول‌ها از `@DriftDatabase` در `core/database/app_database.dart` (بررسی 2026-09-23).
```
words                    — جدول اصلی (unique: {german, wordType}) + regelmaessig/trennbar/grammatikDetail (B-10)
books · word_books       — کتاب‌ها + many-to-many
leitner_fortschritt      — X.2 (2026-11-17): پیشرفت «کلمه × تمرین» (جعبه ۱–۷، ۸ = یاد گرفته‌شده) — کلید متنی؛ X.4 (v9): + erste_wiederholung (سقف روزانه)
decks · deck_woerter     — X.2: Deckها (درختی، حالت مرور/دفترچه، سقف روزانه) + کلمه ↔ Deck (چند به چند)
                           v10 (2026-11-22): modus = wiederholen | notiz | erben (مثل Deck بالایی؛ effektiveDeckModi)
                           v11 (2026-11-30): wiederholungProTag (سقف روزانه‌ی مرور؛ null = بدون سقف)
                           v12 (2026-12-07): uebungLimits (متن JSON، سقف تازه/مرور برای هر تمرین؛ null = سقف Deck —
                           core/leitner/uebung_limits.dart؛ صفحه‌ی leitner/screens/deck_uebung_limits_screen.dart؛ در پشتیبان KategorieStand.uebungLimits)
                           2026-12-13: + کلید `_alle` = سقف کلی همه‌ی تمرین‌های دک مادر (پیش‌فرض ۵ تازه / ۲۵ مرور؛ core/leitner/uebungen_gesamt.dart، uebungenGesamtSitzungProvider)
                           X.4b: Deckهای پیش‌فرض `std:…` (گروه‌ها ردیف دارند؛ درس‌ها/بخش‌ها `std:…:l<n>`/`:t<n>` بی‌ردیف،
                           از داده + assets/leitner/reihenfolge.json؛ ادغام در leitner_controller.dart ⇒ deckListeProvider)
                           (جایگزین user_categories، category_words، leitner_cards، archiv_leitner،
                            archiv_kategorien، archiv_kategorie_woerter — شرح: docs/zukunft/PHASE_X.md ⇒ «🧱 مدل داده»)
mitgliedschaften         — عضویت‌ها و حذف‌ها با زمان (S.5)
grammar_lessons · memorize_items (meaningEn، L3-E) · reading_texts · audio_items
habits · habit_sessions  — فقط برای سازگاری DB؛ Habit از 2026-09-13 در UI نیست (Root-in)
```
