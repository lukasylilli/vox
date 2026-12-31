# GRAMMATIK_MAP — VOX
# Vollständige Seiten-Map des Grammatik-Bereichs
# Stand: 2026-09-18 · Stufen G1–G6 umgesetzt (alle 84 Kern-Lektionen live) · G7a: 336 Übungen live · G7b: Niveau-Test A1–C2 live · G7c: Übungen aus Beispielsätzen live

> **Pflegeregeln (bei jeder Stufe aktualisieren!):**
> 1. Neue Inhalte ⇒ Eintrag im Master-Katalog unten **und** in `assets/data/grammatik_katalog.json` ergänzen/Status ändern.
> 2. Stufen-Fortschritt ⇒ Abschnitt „Stufenplan" hier + فاز G in `PLAN.md` abhaken.
> 3. Jede Änderung ⇒ Zeile im Änderungsprotokoll (unten).
> 4. Quelle der 84 Kern-Lektionen: `old files Lukasalmani/1/Grammatik` (vollständige JSON-Inhalte, dreisprachig DE/FA/EN, mit Tabellen + Beispielen + Übungen). Weitere Quellen folgen vom Nutzer.
> 5. **⭐ Zweisprachigkeits-Pflicht (فاز L3, PROJECT_MAP اصل ۵):** Jeder neue Inhalt wird von
>    Anfang an FA **und** EN angelegt — beim G3–G6-Import MÜSSEN die `*En`-Felder der Quelle
>    (titleEN, bodyEN, meaningEN, headingEN, …) mit importiert werden; Screens rendern nie
>    `*Fa` direkt (nur `AppL10n.meaning`/`isFa`/`_loc`-Muster). Deutsch bleibt unantastbar.

---

## 1. Prinzip

Der Grammatik-Bereich soll **die gesamte deutsche Grammatik** abdecken und wächst stufenweise.
Ein einziger **Katalog** (`assets/data/grammatik_katalog.json`) ist die Quelle der Wahrheit:
jeder Grammatik-Inhalt der App ist genau **ein Eintrag** darin — egal ob der Inhalt als
eigenes Feature (Konnektoren, NVV, …), als generisches Thema (`/grammatik/thema/:id`) oder
später als Katalog-Lektion gerendert wird. Die Ansichten sind nur **verschiedene Sortierungen
desselben Katalogs** (Referenz, keine Kopie — wie bei `words`).

**Neuer Inhalt = 1 Katalog-Eintrag (+ ggf. 1 Content-JSON). Keine neuen Screens nötig.**

## 2. Seiten-Map (Routen)

```
/grammatik                        GrammatikHomeScreen
│                                 └─ Ansicht-Umschalter (persistiert):
│                                    Niveau · Thema · Lektionen · Satzglieder
│
├─ /grammatik/katalog/:view/:key  GrammatikKatalogScreen (parametrisch, EIN Screen)
│      view = niveau    key = a1|a2|b1|b2|c1|c2     (gruppiert nach Thema)
│      view = thema     key = verben|tempus|…        (15 Themen)
│      view = satzglied key = praedikat|…            (7 Gruppen)
│      Eintrag-Tap:  route gesetzt → push(route) · sonst → „به‌زودی"-Snackbar
│
├─ /grammatik/thema/:topicId      GrammarTopicScreen (generisch, Phase 15)
│      live: kasus (passiv, zu-dass, tempusformen ⇒ Umleitung zur Lektion)
│
├─ /grammatik/lektion/:slug       [Stufe G2] GrammatikLektionScreen (parametrisch)
│      rendert Content-JSON: explanationBlocks + examples + tables + related
│      └─ /uebung                 [G7a/G7c ✅] GrammatikUebungScreen — Quell-Übungen + je Beispielsatz eine erzeugte, gemischt
│
├─ /grammatik/lesson/:lessonId    LessonDetailScreen (DB-Lektionen, Alt-System)
│      └─ /exercise · /quiz
├─ /grammatik/quiz-niveau/:level  nur Weiterleitung → /pruefungen/pruefung/grammatik/niveau/:level (Niveau-Test, seit
│      2026-12-27 nur in Prüfungen › Prüfung › Grammatikprüfung)
└─ /grammatik/:level              LevelLessonsScreen (DB-Lektionen pro Niveau)
       erreichbar als „Lektionen & Übungen"-Kachel in der Niveau-Ansicht

Externe Grammatik-Screens (eigene Features, im Katalog referenziert):
/konnektoren/grammar · /dativ-verben/grammar · /nvv/grammar
/praepositionen/grammar · /reflexiv/grammar · /trennbar/grammar
/verb-praep/grammar · /unregelm-verben/grammar · /modalverben/grammar
/redemittel-1010/grammar · /redemittel-oesd-b2/grammar
/redemittel-oesd-c1/grammar · /redemittel-goethe-b2/grammar
```

**GoRouter-Reihenfolge:** `katalog/:view/:key`, `thema/:topicId`, `lektion/:slug`,
`lesson/:lessonId`, `quiz-niveau/:level` **vor** `:level` registrieren.

## 3. Sortier-Ansichten (vom Nutzer umschaltbar)

| Ansicht | Gruppierung | Inhalt |
|---|---|---|
| **Niveau** | A1–C2 (6 Karten) | Einträge, deren `niveaus` das Level enthalten; in der Liste nach Thema gruppiert. Zusatz-Kachel → DB-Lektionen (`/grammatik/:level`) |
| **Thema** | 15 Themen | verben · tempus · passiv · konjunktiv · verbergaenzungen · ergaenzungssaetze · nomen · artikel · adjektive · adverbien · pronomen · praepositionen · satzlehre · nebensaetze · wendungen |
| **Lektionen** | linearer Lernpfad | Lektion 1–84 (sortiert: Mindest-Niveau → didaktische Blockfolge der Quelle) + Abschnitt „Vertiefung & Überblick" (Einträge ohne Nummer) |
| **Satzglieder** | 7 Gruppen | praedikat · ergaenzungen · nominalgruppe · attribute · angaben · satzverbindung · sonstiges |
| Alphabetisch (**A–Z**) | Glossar: alle Einträge nach deutschem Titel, je Buchstabe eine Überschrift; führender Artikel zählt nicht, Umlaut = Grundbuchstabe | ✅ G8 2026-11-16 — `GrammatikKatalog.alphabetisch` |

Der gewählte Modus wird in `shared_preferences` gespeichert (`grammatik_sort_mode`).

## 4. Datenarchitektur

| Datei | Rolle |
|---|---|
| `assets/data/grammatik_katalog.json` | **Master-Katalog**: `themen[]`, `satzglieder[]`, `eintraege[]` (slug, de, fa, en, niveaus, thema, satzglied, lektion, route) |
| `assets/data/grammatik/<thema>.json` | Content-JSONs der Kern-Lektionen (dreisprachig; Schema: explanationBlocks/examples/tables/relatedSlugs). seit G3–G6 (2026-09-16): **17 Dateien, 84 Lektionen** (verben-grundlagen, verben-erweitert, tempus, passiv, konjunktiv, verbergaenzungen, ergaenzungssaetze, nomen, artikel, adjektive, adverbien, pronomen, praepositionen, satzlehre-misc, satzlehre-grundlagen, nebensaetze-semantisch, temporalsaetze — Namen wie in der Quelle); Liste `grammatikContentFiles` im Controller. **pubspec: `assets/data/grammatik/` deklariert (nicht rekursiv!)** |
| `lib/features/grammatik/models/grammatik_lektion.dart` | G2: Lektion-Content-Model (Block/Example/Table) |
| `lib/features/grammatik/controllers/grammatik_lektion_controller.dart` | G2: lädt `_contentFiles`, indexiert nach slug |
| `lib/features/grammatik/screens/grammatik_lektion_screen.dart` | G2: Renderer (route `/grammatik/lektion/:slug`) |
| `lib/features/grammatik/models/grammar_catalog.dart` | Models: `GrammatikKatalog`, `KatalogEintrag`, `KatalogThema`, `KatalogSatzglied` |
| `lib/features/grammatik/controllers/grammar_catalog_controller.dart` | `katalogProvider` (Asset laden) + `grammatikSortModeProvider` (persistiert) |
| `lib/features/grammatik/screens/grammatik_home_screen.dart` | Home mit 4 Ansichten |
| `lib/features/grammatik/screens/grammatik_katalog_screen.dart` | parametrische Liste |

**Status-Logik im Katalog:** `route != null` ⇒ live (Navigation) · `route == null` ⇒ geplant
(Snackbar). Ab G2/G3 bekommen importierte Lektionen `route: /grammatik/lektion/<slug>`.

## 5. Stufenplan (Details: PLAN.md → فاز G)

| Stufe | Inhalt | Status |
|---|---|---|
| **G1** | Katalog-JSON (93 Einträge) + Models + Controller + Home mit 4 Ansichten + Katalog-Screen + Router | ✅ 2026-07-06 |
| **G2** | `GrammatikLektionScreen` — Renderer für Content-JSON (Blocks, Beispiele, Tabellen, related) | ✅ 2026-07-07 |
| **G3** | Content-Import I: verben-grundlagen (9) + tempus (5) + passiv (4) + konjunktiv (7) | ✅ 2026-09-16 |
| **G4** | Content-Import II: verbergaenzungen (5) + ergaenzungssaetze (3) + nomen (6) + artikel (6) | ✅ 2026-09-16 |
| **G5** | Content-Import III: adjektive (4) + adverbien (4) + pronomen (5) + praepositionen (5) | ✅ 2026-09-16 |
| **G6** | Content-Import IV: satzlehre (9) + nebensaetze (7) + temporalsaetze (5) → **alle 84 live** | ✅ 2026-09-16 |
| **G7a** | 336 Übungen der Quelle (5 Arten) in jeder Lektion, Route `/grammatik/lektion/:slug/uebung` | ✅ 2026-09-16 |
| **G7b** | Kombiniertes Niveau-Quiz A1–C2 (Quelle: 10 Fragen, Bestehen ab 70 %) | ✅ 2026-09-16 |
| **G7c** | Übungen aus den Beispielsätzen der Lektionen (nur Formen, die ohne Raten richtig sind) | ✅ 2026-09-16 |
| **G7d** | Übungen für Redemittel und weitere Decks | [ ] |
| **G7e** | Ergebnis des Niveau-Tests im Lernstand speichern (Lukas: ja — später Bereich „Erfolge") | [ ] |
| **G8** | Integration: Global Search, Leitner-Verknüpfung, Glossar A–Z, neue Nutzer-Quellen einpflegen | ✅ 2026-11-16 (offen: neue Nutzer-Quellen — wartet auf Lukas; Phrasen der Decks in den Leitner ⇒ Phase X) |

Bei jeder Stufe: Status-Spalten hier + Katalog-JSON + PLAN.md aktualisieren.

## 6. Master-Katalog (93 Einträge)

Lekt. = Position im linearen Lernpfad („Lektionen"-Ansicht) · — = Vertiefung/Überblick (unnummeriert)

| Lekt. | Slug | Titel (DE) | عنوان (FA) | Niveau | Thema | Satzglied | Status |
|---|---|---|---|---|---|---|---|
| 1 | `konjugation-praesens` | Konjugation im Präsens | صرف فعل در زمان حال | A1 | verben | praedikat | LIVE → `/grammatik/lektion/konjugation-praesens` |
| 2 | `verb-sein` | Das Verb 'sein' | فعل «sein» (بودن) | A1 | verben | praedikat | LIVE → `/grammatik/lektion/verb-sein` |
| 3 | `verb-haben` | Das Verb 'haben' | فعل «haben» (داشتن) | A1 | verben | praedikat | LIVE → `/grammatik/lektion/verb-haben` |
| 4 | `regelmaessige-verben` | Regelmäßige Verben | افعال باقاعده | A1 | verben | praedikat | LIVE → `/grammatik/lektion/regelmaessige-verben` |
| 5 | `trennbare-verben` | Trennbare Verben | افعال جداشدنی | A1 | verben | praedikat | LIVE → `/grammatik/lektion/trennbare-verben` |
| 6 | `modalverben` | Modalverben: Ich kann gut schwimmen | افعال وجهی | A1 | verben | praedikat | LIVE → `/grammatik/lektion/modalverben` |
| 7 | `imperativ` | Der Imperativ | حالت امری | A1 | verben | praedikat | LIVE → `/grammatik/lektion/imperativ` |
| 8 | `perfekt` | Das Perfekt | زمان Perfekt (گذشتهٔ نقلی) | A1 | tempus | praedikat | LIVE → `/grammatik/lektion/perfekt` |
| 9 | `nominativergaenzung` | Die Nominativergänzung | متمم Nominativ | A1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/nominativergaenzung` |
| 10 | `akkusativergaenzung` | Die Akkusativergänzung | متمم Akkusativ | A1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/akkusativergaenzung` |
| 11 | `genusbestimmung` | Genusbestimmung | تشخیص جنسیت دستوری اسم | A1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/genusbestimmung` |
| 12 | `pluralbildung` | Die Pluralbildung | ساخت شکل جمع اسم | A1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/pluralbildung` |
| 13 | `bestimmter-unbestimmter-artikel` | Bestimmter und unbestimmter Artikel | آرتیکل معین و نامعین | A1 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/bestimmter-unbestimmter-artikel` |
| 14 | `possessivartikel` | Der Possessivartikel | آرتیکل ملکی | A1 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/possessivartikel` |
| 15 | `zahlwoerter` | Zahlwörter | اعداد | A1 | adjektive | attribute | LIVE → `/grammatik/lektion/zahlwoerter` |
| 16 | `lokaladverbien` | Lokaladverbien | قید مکان | A1 | adverbien | angaben | LIVE → `/grammatik/lektion/lokaladverbien` |
| 17 | `temporaladverbien` | Temporaladverbien | قید زمان | A1 | adverbien | angaben | LIVE → `/grammatik/lektion/temporaladverbien` |
| 18 | `personalpronomen` | Personalpronomen | ضمیر شخصی | A1 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/personalpronomen` |
| 19 | `praepositionen-akkusativ` | Präpositionen mit Akkusativ | حرف‌اضافه با Akkusativ | A1 | praepositionen | angaben | LIVE → `/grammatik/lektion/praepositionen-akkusativ` |
| 20 | `praepositionen-dativ` | Präpositionen mit Dativ | حرف‌اضافه با Dativ | A1 | praepositionen | angaben | LIVE → `/grammatik/lektion/praepositionen-dativ` |
| 21 | `fragewoerter` | Fragewörter | کلمات پرسشی | A1 | satzlehre | satzverbindung | LIVE → `/grammatik/lektion/fragewoerter` |
| 22 | `die-vier-faelle` | Die vier Fälle (Kasus) | چهار حالت دستوری (Kasus) | A2 | satzlehre | ergaenzungen | LIVE → `/grammatik/thema/kasus` |
| 23 | `negation-verneinung` | Negation (Verneinung) | نفی (Verneinung) | A1 | satzlehre | angaben | LIVE → `/grammatik/lektion/negation-verneinung` |
| 24 | `satzarten` | Satzarten | انواع جمله | A1 | satzlehre | satzverbindung | LIVE → `/grammatik/lektion/satzarten` |
| 25 | `unregelmaessige-verben` | Unregelmäßige Verben: die drei Stammformen | افعال بی‌قاعده: سه شکل اصلی | A2 | verben | praedikat | LIVE → `/grammatik/lektion/unregelmaessige-verben` |
| 26 | `reflexive-verben` | Reflexive Verben | افعال انعکاسی | A2 | verben | praedikat | LIVE → `/grammatik/lektion/reflexive-verben` |
| 27 | `praeteritum` | Das Präteritum | زمان Präteritum (گذشتهٔ ساده) | A2 | tempus | praedikat | LIVE → `/grammatik/lektion/praeteritum` |
| 28 | `hoeflichkeit-konjunktiv` | Höflichkeit mit Konjunktiv II | مؤدبانه‌گویی با کونیونکتیو II | A2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/hoeflichkeit-konjunktiv` |
| 29 | `dativergaenzung` | Die Dativergänzung | متمم Dativ | A2 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/dativergaenzung` |
| 30 | `dativ-akkusativ-ergaenzung` | Dativ- und Akkusativergänzung | متمم دوگانهٔ Dativ و Akkusativ | A2 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/dativ-akkusativ-ergaenzung` |
| 31 | `dass-saetze` | Dass-Sätze | جملات متممی با «dass» | A2 | ergaenzungssaetze | ergaenzungen | LIVE → `/grammatik/lektion/dass-saetze` |
| 32 | `indirekte-fragesaetze` | Indirekte Fragesätze | سؤالات غیرمستقیم | A2 | ergaenzungssaetze | ergaenzungen | LIVE → `/grammatik/lektion/indirekte-fragesaetze` |
| 33 | `komposita` | Komposita | اسم‌های مرکب | A2 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/komposita` |
| 34 | `nullartikel` | Der Nullartikel | بدون آرتیکل (Nullartikel) | A2 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/nullartikel` |
| 35 | `demonstrativartikel` | Der Demonstrativartikel | آرتیکل اشاره | A2 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/demonstrativartikel` |
| 36 | `indefinitartikel` | Der Indefinitartikel | آرتیکل نامعین کمّی | A2 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/indefinitartikel` |
| 37 | `interrogativartikel` | Der Interrogativartikel | آرتیکل پرسشی | A2 | artikel | nominalgruppe | LIVE → `/grammatik/lektion/interrogativartikel` |
| 38 | `adjektivdeklination` | Die Adjektivdeklination | صرف صفت (Adjektivdeklination) | B1 | adjektive | attribute | LIVE → `/grammatik/lektion/adjektivdeklination` |
| 39 | `komparativ-superlativ` | Komparativ und Superlativ | صفت تفضیلی و عالی | A2 | adjektive | attribute | LIVE → `/grammatik/lektion/komparativ-superlativ` |
| 40 | `modaladverbien` | Modaladverbien | قید حالت/کیفیت | A2 | adverbien | angaben | LIVE → `/grammatik/lektion/modaladverbien` |
| 41 | `indefinitpronomen` | Indefinitpronomen | ضمیر نامعین | A2 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/indefinitpronomen` |
| 42 | `wechselpraepositionen` | Wechselpräpositionen: in die Küche – in der Küche | حرف‌های اضافه‌ی دوحالته | A2 | praepositionen | angaben | LIVE → `/grammatik/lektion/wechselpraepositionen` |
| 43 | `lokale-temporale-praepositionen` | Lokale und temporale Präpositionen | حرف‌اضافهٔ مکانی و زمانی | A2 | praepositionen | angaben | LIVE → `/grammatik/lektion/lokale-temporale-praepositionen` |
| 44 | `konjunktionen` | Konjunktionen (koordinierend) | حروف ربط هم‌پایه‌ساز | A2 | satzlehre | satzverbindung | LIVE → `/grammatik/lektion/konjunktionen` |
| 45 | `nebensaetze-einfuehrung` | Einführung in Nebensätze | مقدمهٔ جملات وابسته (Nebensätze) | A2 | satzlehre | satzverbindung | LIVE → `/grammatik/lektion/nebensaetze-einfuehrung` |
| 46 | `kausalsaetze` | Kausalsätze | جملات علّی (بیان دلیل) | A2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/kausalsaetze` |
| 47 | `konditionalsaetze` | Konditionalsätze (real) | جملات شرطی (واقعی) | A2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/konditionalsaetze` |
| 48 | `wenn-als` | Wenn oder als? | تفاوت «wenn» و «als» | A2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/wenn-als` |
| 49 | `waehrend-temporal` | Während (temporal) | «während» (به‌معنای زمانی) | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/waehrend-temporal` |
| 50 | `bevor-nachdem` | Bevor und nachdem | «bevor» و «nachdem» | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/bevor-nachdem` |
| 51 | `plusquamperfekt` | Das Plusquamperfekt | زمان ماقبل ماضی (Plusquamperfekt) | B1 | tempus | praedikat | LIVE → `/grammatik/lektion/plusquamperfekt` |
| 52 | `futur-1` | Das Futur I | زمان آیندهٔ ساده (Futur I) | B1 | tempus | praedikat | LIVE → `/grammatik/lektion/futur-1` |
| 53 | `vorgangspassiv` | Das Vorgangspassiv | مجهول جریانی (Vorgangspassiv) | B1 | passiv | praedikat | LIVE → `/grammatik/lektion/vorgangspassiv` |
| 54 | `zustandspassiv` | Das Zustandspassiv | مجهول حالتی (Zustandspassiv) | B1 | passiv | praedikat | LIVE → `/grammatik/lektion/zustandspassiv` |
| 55 | `konjunktiv-2-gegenwart` | Konjunktiv II – Gegenwart | کونیونکتیو II — زمان حال | B1 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-2-gegenwart` |
| 56 | `wunschsaetze` | Wunschsätze | جملات آرزویی | B1 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/wunschsaetze` |
| 57 | `irreale-bedingungssaetze` | Irreale Bedingungssätze | جملات شرطی غیرواقعی | B1 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/irreale-bedingungssaetze` |
| 58 | `praepositionalergaenzung` | Die Präpositionalergänzung: denken an – teilnehmen an | متمم حرف‌اضافه‌ای | B1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/praepositionalergaenzung` |
| 59 | `infinitivsaetze` | Infinitivsätze mit 'zu' | جملات مصدری با «zu» | B1 | ergaenzungssaetze | ergaenzungen | LIVE → `/grammatik/lektion/infinitivsaetze` |
| 60 | `n-deklination` | Die n-Deklination | صرف اسم با -n (n-Deklination) | B1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/n-deklination` |
| 61 | `genitiv` | Der Genitiv | حالت Genitiv (مالکیت) | B1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/genitiv` |
| 62 | `partizipien-als-adjektive` | Partizipien als Adjektive | Partizip به‌عنوان صفت | B1 | adjektive | attribute | LIVE → `/grammatik/lektion/partizipien-als-adjektive` |
| 63 | `partikeln` | Partikeln (Modalpartikeln) | واژه‌های تأکیدی (Partikeln) | B1 | adverbien | angaben | LIVE → `/grammatik/lektion/partikeln` |
| 64 | `demonstrativpronomen` | Demonstrativpronomen | ضمیر اشاره | B1 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/demonstrativpronomen` |
| 65 | `relativpronomen-relativsaetze` | Relativpronomen in allen Fällen: den, dem, mit denen | جمله‌ی موصولی ۲: همه‌ی حالت‌ها و حرف اضافه | B1 | pronomen | attribute | LIVE → `/grammatik/lektion/relativpronomen-relativsaetze` |
| 66 | `pronomen-es` | Das Pronomen 'es' | ضمیر «es» | B1 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/pronomen-es` |
| 67 | `praepositionen-genitiv` | Präpositionen mit Genitiv | حرف‌اضافه با Genitiv | B1 | praepositionen | angaben | LIVE → `/grammatik/lektion/praepositionen-genitiv` |
| 68 | `attribute` | Attribute | صفات و وابسته‌های توصیفی (Attribute) | B1 | satzlehre | attribute | LIVE → `/grammatik/lektion/attribute` |
| 69 | `satzverbindende-adverbien` | Satzverbindende Adverbien | قیدهای ربطی | B1 | satzlehre | satzverbindung | LIVE → `/grammatik/lektion/satzverbindende-adverbien` |
| 70 | `angaben` | Angaben | قیدهای اضافی (Angaben) | B1 | satzlehre | angaben | LIVE → `/grammatik/lektion/angaben` |
| 71 | `konzessivsaetze` | Konzessivsätze | جملات امتیازی/تقابلی (وجود مانع) | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/konzessivsaetze` |
| 72 | `finalsaetze` | Finalsätze | جملات هدف (غایی) | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/finalsaetze` |
| 73 | `adversativsaetze` | Adversativsätze | جملات تقابلی | B2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/adversativsaetze` |
| 74 | `seitdem-sobald` | Seitdem und sobald | «seitdem» و «sobald» | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/seitdem-sobald` |
| 75 | `solange-bis` | Solange und bis | «solange» و «bis» | B1 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/solange-bis` |
| 76 | `futur-2` | Das Futur II | زمان آیندهٔ کامل (Futur II) | B2 | tempus | praedikat | LIVE → `/grammatik/lektion/futur-2` |
| 77 | `passiversatz` | Passiversatzformen | جایگزین‌های مجهول | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/passiversatz` |
| 78 | `nicht-passivfaehige-verben` | Nicht passivfähige Verben | افعال غیرقابل‌مجهول‌شدن | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/nicht-passivfaehige-verben` |
| 79 | `konjunktiv-2-vergangenheit` | Konjunktiv II – Vergangenheit | کونیونکتیو II — زمان گذشته | B2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-2-vergangenheit` |
| 80 | `irreale-vergleichssaetze` | Irreale Vergleichssätze | جملات مقایسه‌ای غیرواقعی | B2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/irreale-vergleichssaetze` |
| 81 | `nominalisierung` | Nominalisierung | اسم‌سازی از فعل و صفت | B2 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/nominalisierung` |
| 82 | `modalsaetze` | Modalsätze | جملات حالت/شیوه | B2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/modalsaetze` |
| 83 | `konsekutivsaetze` | Konsekutivsätze | جملات نتیجه‌ای | B2 | nebensaetze | satzverbindung | LIVE → `/grammatik/lektion/konsekutivsaetze` |
| 84 | `konjunktiv-1` | Konjunktiv I – Indirekte Rede | کونیونکتیو I — نقل قول غیرمستقیم | C1 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-1` |
| 85 | `adjektive-als-nomen` | Adjektive als Nomen | صفت به‌جای اسم | B1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/adjektive-als-nomen` — **neu 2026-11-15** (Vier Fälle, Fall 4; Text von Claude neu geschrieben; Wort-Seiten der/die-Nomen verlinken hierher) |
| — | `tempusformen-ueberblick` | Tempusformen im Überblick | کدام زمان برای کدام کار؟ | B1 | tempus | praedikat | LIVE → `/grammatik/lektion/tempusformen-ueberblick` |
| — | `passiv-ueberblick` | Passiv im Überblick | مجهول در یک نگاه: ساخت، es و شکل‌ها | B1 | passiv | praedikat | LIVE → `/grammatik/lektion/passiv-ueberblick` |
| — | `zu-dass` | zu oder dass? | zu یا dass؟ | B1 | ergaenzungssaetze | ergaenzungen | LIVE → `/grammatik/lektion/zu-dass` |
| — | (از 2026-12-26 به ۲۸ درس تقسیم شد؛ NVV به ۱۱ درس) | Konnektoren, NVV | کانکتورها و NVV | A1–C1 | satzlehre · nebensaetze · wendungen | satzverbindung | LIVE → درس‌های `decks: konnektoren / nomen_verb_verbindungen` در کاتالوگ |
| — | `reflexiv-mit-ohne-sich` | Mit oder ohne 'sich'? sich waschen – das Auto waschen | با sich یا بدون sich؟ | A2 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-mit-ohne-sich` |
| — | `reflexivpronomen-dativ` | mich oder mir? Ich wasche mir die Hände | کدام ضمیر: mich یا mir؟ | A2 | verben | praedikat | LIVE → `/grammatik/lektion/reflexivpronomen-dativ` |
| — | `reflexiv-perfekt-modalverb` | Reflexive Verben im Satz: Perfekt, Modalverb, Imperativ | فعل انعکاسی در جمله: Perfekt، فعل وجهی، امر | A2 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-perfekt-modalverb` |
| — | `reflexiv-praepositionen` | Reflexive Verben mit Präposition: sich freuen auf / über | فعل انعکاسی با حرف اضافه | B1 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-praepositionen` |
| — | `reflexiv-stellung` | Stellung von 'sich' im Nebensatz und mit 'zu' | جای sich در جمله‌ی وابسته و با zu | B1 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-stellung` |
| — | `reziproke-verben` | sich = einander: Wir treffen uns | sich به معنی یکدیگر | B1 | verben | praedikat | LIVE → `/grammatik/lektion/reziproke-verben` |
| — | `reflexiv-bedeutungswechsel` | Mit 'sich' eine andere Bedeutung: verlassen – sich verlassen auf | با sich معنی دیگر | B2 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-bedeutungswechsel` |
| — | `reflexiv-statt-passiv` | 'sich' statt Passiv: Die Tür öffnet sich | sich به‌جای مجهول | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/reflexiv-statt-passiv` |
| — | `reflexiv-gehoben` | Reflexive Verben in gehobener Sprache: sich einer Sache bedienen | فعل انعکاسی در زبان رسمی | C1 | verben | praedikat | LIVE → `/grammatik/lektion/reflexiv-gehoben` |
| — | `trennbar-oder-untrennbar` | Trennbar oder untrennbar? Die Vorsilben | جداشدنی یا جدانشدنی؟ پیشوندها | A2 | verben | praedikat | LIVE → `/grammatik/lektion/trennbar-oder-untrennbar` |
| — | `trennbar-perfekt` | Perfekt: angerufen, aber verstanden | angerufen ولی verstanden | A2 | verben | praedikat | LIVE → `/grammatik/lektion/trennbar-perfekt` |
| — | `trennbar-nebensatz-zu` | Nebensatz und 'zu': …, dass ich mitkomme – mitzukommen | جمله‌ی وابسته و zu | B1 | verben | praedikat | LIVE → `/grammatik/lektion/trennbar-nebensatz-zu` |
| — | `vorsilben-bedeutung-trennbar` | Was bedeuten ab-, an-, auf-, aus-, ein-, zu-? | ab-، an-، auf-، aus-، ein-، zu- یعنی چه؟ | B1 | verben | praedikat | LIVE → `/grammatik/lektion/vorsilben-bedeutung-trennbar` |
| — | `vorsilben-bedeutung-untrennbar` | Was bedeuten be-, ent-, er-, ver-, zer-, miss-? | be-، ent-، er-، ver-، zer-، miss- یعنی چه؟ | B2 | verben | praedikat | LIVE → `/grammatik/lektion/vorsilben-bedeutung-untrennbar` |
| — | `wechselpraefixe` | Mal trennbar, mal nicht: übersetzen, umfahren, wiederholen | گاهی جدا، گاهی نه: übersetzen، umfahren، wiederholen | B2 | verben | praedikat | LIVE → `/grammatik/lektion/wechselpraefixe` |
| — | `doppelte-vorsilben` | Zwei Vorsilben und Sonderfälle: anerkennen, beauftragen, missverstehen | دو پیشوند و حالت‌های ویژه: anerkennen، beauftragen، missverstehen | C1 | verben | praedikat | LIVE → `/grammatik/lektion/doppelte-vorsilben` |
| — | `dativ-erste-verben` | Dativ im Alltag: mir, dir, Ihnen | Dativ در زندگی روزمره: mir، dir، Ihnen | A1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/dativ-erste-verben` |
| — | `dativ-oder-akkusativ` | Dativ oder Akkusativ? Häufige Fehler | Dativ یا Akkusativ؟ اشتباه‌های رایج | A2 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/dativ-oder-akkusativ` |
| — | `stellung-dativ-akkusativ` | Dativ und Akkusativ: Stellung im ganzen Satz | جای Dativ و Akkusativ در کل جمله | B1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/stellung-dativ-akkusativ` |
| — | `verbpaare-dativ-akkusativ` | Verbpaare: antworten – beantworten, helfen – unterstützen | جفت‌فعل‌ها: antworten – beantworten، helfen – unterstützen | B1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/verbpaare-dativ-akkusativ` |
| — | `dativverben-mit-praefix` | Dativverben mit Vorsilbe: zustimmen, widersprechen, entgehen | فعل‌های Dativ با پیشوند: zustimmen، widersprechen، entgehen | B2 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/dativverben-mit-praefix` |
| — | `freier-dativ` | Der freie Dativ: Er öffnet ihr die Tür | حالت Dativ آزاد | B2 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/freier-dativ` |
| — | `akkusativ-dativ-im-passiv` | Akkusativ und Dativ im Passiv: Mir wird geholfen | Akkusativ و Dativ در مجهول | B2 | passiv | ergaenzungen | LIVE → `/grammatik/lektion/akkusativ-dativ-im-passiv` |
| — | `zwei-akkusative` | Zwei Akkusative und Kasus mit Bedeutungswechsel | دو Akkusativ و تغییر معنی با حالت | C1 | verbergaenzungen | ergaenzungen | LIVE → `/grammatik/lektion/zwei-akkusative` |
| — | `nvv` | Nomen-Verb-Verbindungen | ترکیب‌های اسم-فعل (NVV) | A2·B1·B2·C1 | wendungen | praedikat | LIVE → `/nvv/grammar` |
| — | `plusquamperfekt-genauer` | Das Haus war verkauft worden, ich hatte warten müssen: Plusquamperfekt genauer | Plusquamperfekt دقیق‌تر: مجهول، فعل وجهی و kaum | B2 | tempus | praedikat | LIVE → `/grammatik/lektion/plusquamperfekt-genauer` |
| — | `passiv-von-durch` | von, durch oder mit? Wer oder was steckt hinter dem Passiv? | von، durch یا mit؟ چه کسی یا چه چیزی در جمله‌ی مجهول | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/passiv-von-durch` |
| — | `zustandspassiv-genauer` | ist angekommen, ist bezahlt, ist umgeben: Zustandspassiv genauer | Zustandspassiv دقیق‌تر: مجهول است یا Perfekt؟ | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/zustandspassiv-genauer` |
| — | `passiv-ohne-subjekt` | Hier wird nicht geraucht: Passiv ohne Subjekt | مجهول بدون فاعل: کاری که «مردم» می‌کنند | B2 | passiv | praedikat | LIVE → `/grammatik/lektion/passiv-ohne-subjekt` |
| — | `konjunktiv-2-formen` | käme, ginge, wüsste, bräuchte: Konjunktiv II ohne würde | Konjunktiv II بدون würde: käme، ginge، wüsste | B2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-2-formen` |
| — | `wunschsaetze-genauer` | Hätte ich nur gefragt!: Wünsche über die Vergangenheit | آرزو درباره‌ی گذشته: hätte و wäre + Partizip II | B2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/wunschsaetze-genauer` |
| — | `irreale-bedingung-genauer` | Hätte ich Zeit, käme ich mit: Bedingung ohne wenn | شرط بدون wenn، دو زمان در یک جمله، sonst و fast | B2 | konjunktiv | satzverbindung | LIVE → `/grammatik/lektion/irreale-bedingung-genauer` |
| — | `infinitivsaetze-genauer` | gefragt zu haben, gefragt zu werden: Infinitiv genauer | مصدر با zu دقیق‌تر: گذشته، مجهول و scheinen | B2 | ergaenzungssaetze | ergaenzungen | LIVE → `/grammatik/lektion/infinitivsaetze-genauer` |
| — | `n-deklination-genauer` | des Namens, dem Herzen, die Herren: n-Deklination genauer | n-Deklination دقیق‌تر: Name، Herz و Herr | B2 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/n-deklination-genauer` |
| — | `genitiv-genauer` | Hans' Rad, die Meinung vieler Leute, Ende des Monats: Genitiv genauer | Genitiv دقیق‌تر: نام‌ها، بدون آرتیکل و ترکیب‌های ثابت | B2 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/genitiv-genauer` |
| — | `partizipialattribute` | das gestern gekaufte Auto: lange Ausdrücke vor dem Nomen | عبارت‌های بلند قبل از اسم: das gestern gekaufte Auto | B2 | adjektive | attribute | LIVE → `/grammatik/lektion/partizipialattribute` |
| — | `partikeln-genauer` | ruhig, bloß, etwa, schon: Modalpartikeln genauer | واژه‌های تأکیدی دقیق‌تر: ruhig، bloß، etwa، schon | B2 | adverbien | angaben | LIVE → `/grammatik/lektion/partikeln-genauer` |
| — | `demonstrativpronomen-genauer` | dessen, deren, das von gestern, selbst: Demonstrativpronomen genauer | ضمیر اشاره دقیق‌تر: dessen، deren و selbst | B2 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/demonstrativpronomen-genauer` |
| — | `pronomen-es-genauer` | Mich freut, dass du da bist: Wann fällt es weg? | کجا es می‌ماند و کجا حذف می‌شود؟ | B2 | pronomen | nominalgruppe | LIVE → `/grammatik/lektion/pronomen-es-genauer` |
| — | `praepositionen-genitiv-genauer` | aufgrund, mithilfe, anhand, oberhalb: Genitiv in der Schriftsprache | حرف‌های اضافه‌ی نوشتاری با Genitiv: aufgrund، mithilfe، anhand | B2 | praepositionen | angaben | LIVE → `/grammatik/lektion/praepositionen-genitiv-genauer` |
| — | `apposition` | Herr Berger, unser neuer Lehrer: die Apposition | اسم دوم که اسم اول را توضیح می‌دهد (Apposition) | B2 | satzlehre | attribute | LIVE → `/grammatik/lektion/apposition` |
| — | `angaben-genauer` | Ich habe ihn gestern leider nicht gesehen: das Mittelfeld genauer | ترتیب کلمه‌ها در وسط جمله، دقیق‌تر | B2 | satzlehre | angaben | LIVE → `/grammatik/lektion/angaben-genauer` |
| — | `adjektive-als-nomen-genauer` | alles Gute, etwas Neues, im Allgemeinen: Adjektive als Nomen für Dinge | صفت به‌جای اسم برای چیزها: alles Gute، etwas Neues | B2 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/adjektive-als-nomen-genauer` |
| — | `futur-2-genauer` | Er wird seine Gründe gehabt haben: Futur II genauer | زمان Futur II دقیق‌تر: مجهول، فعل وجهی و میزان اطمینان | C1 | tempus | praedikat | LIVE → `/grammatik/lektion/futur-2-genauer` |
| — | `passiversatz-genauer` | die zu lösende Aufgabe, das gehört verboten: Passiversatz genauer | جایگزین‌های مجهول دقیق‌تر: zu + Partizip I، gehören، es gilt | C1 | passiv | praedikat | LIVE → `/grammatik/lektion/passiversatz-genauer` |
| — | `konjunktiv-2-passiv` | Das wäre gemacht worden: Konjunktiv II im Passiv | شکل مجهول Konjunktiv II: würde gemacht، wäre gemacht worden | C1 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-2-passiv` |
| — | `irreale-saetze-genauer` | als sei nichts passiert, zu kalt, als dass …: irreale Sätze genauer | جمله‌های غیرواقعی دقیق‌تر: als sei، zu و als dass، ohne dass | C1 | konjunktiv | satzverbindung | LIVE → `/grammatik/lektion/irreale-saetze-genauer` |
| — | `nominalstil-umformen` | Vom Satz zum Nomen und zurück: der Nominalstil | تبدیل جمله به عبارت اسمی و برعکس (Nominalstil) | C1 | nomen | nominalgruppe | LIVE → `/grammatik/lektion/nominalstil-umformen` |
| — | `konjunktiv-1-genauer` | Es lebe das Brautpaar, man nehme, es sei denn: Konjunktiv I außerhalb der Rede | کاربرد Konjunktiv I بیرون از نقل قول: آرزو، دستور، ترکیب ثابت | C2 | konjunktiv | praedikat | LIVE → `/grammatik/lektion/konjunktiv-1-genauer` |
| — | `redemittel-*` (62) | 1010 Redemittel | هر فصل یک درس (`assets/data/grammatik/redemittel-1010.json`, 2026-12-26) | A2·B1·B2·C1 | wendungen | — | LIVE ✅ |
| — | `goethe-b2-*` (40) | Goethe B2: Redemittel | هر فصل جزوه یک درس (`assets/data/grammatik/redemittel-goethe-b2.json`, 2026-12-26) | B2 | wendungen | — | LIVE ✅ |
| — | `oesd-b2-*` (38) | ÖSD B2: Redemittel | هر فصل جزوه یک درس (`assets/data/grammatik/redemittel-oesd-b2.json`, 2026-12-26) | B2 | wendungen | — | LIVE ✅ |
| — | `oesd-c1-*` (47) | ÖSD C1: Redemittel | هر فصل جزوه یک درس (`assets/data/grammatik/redemittel-oesd-c1.json`, 2026-12-26) | C1 | wendungen | — | LIVE ✅ |

## 7. Änderungsprotokoll

| Datum | Stufe | Änderung |
|---|---|---|
| 2026-12-28 | Stufe 5, Runde 4 | 6 Lektionen B2/C1 einstufig und ergänzt, 5 neue C1-Lektionen und 1 neue C2-Lektion; Stufe 5 abgeschlossen (442 Lektionen, je ein Niveau). |
| 2026-12-28 | Stufe 5, Runde 3 | 20 Lektionen B1/B2 einstufig und ergänzt, 18 neue B2-Lektionen (Tabelle oben, Liste: STRUKTUR 7ح); `passiv-ueberblick` ist jetzt eine normale Lektion, `passiv_grammar.json` entfällt; Niveaus in der Tabelle an den Katalog angeglichen. |
| 2026-12-27 | Stufe 5, Runde 1 | 14 Lektionen A1/A2 einstufig und ergänzt, 10 neue A2-Lektionen (Liste: STRUKTUR 7ح); `die-vier-faelle` jetzt A2. |
| 2026-12-27 | Artikel | Ordner «Genus und Plural»: `genusbestimmung` (A1) erweitert, neu `genus-endungen`, `genus-gruppen` (A2), `genus-ge-komposita` (B1), `genus-zwei-artikel` (B2), alle in `nomen.json`; Wächter `test/genus_lektionen_test.dart`. |
| 2026-12-25 | Ordner | Jede Lektion liegt in genau einem Ordner (`ordner` im Katalog, 54 Ordner); `thema` kommt vom Ordner, `reihe` entfällt; Nummer je Ordner und Niveau ab 1; Startseite je Lektion (`/grammatik/start/:slug`). |
| 2026-12-26 | Struktur 2 | Deck «Nomen · Verb · Adjektiv + Präposition»: 19 Lektionen A1–C1 mit je einem Niveau (12 neu in `praepositionen.json`, 7 gemeinsam mit «Verben mit Präpositionen»); Eintrag `praepositionen-cluster` aufgelöst; Ordner `feste_praepositionen` heißt «Nomen und Adjektive mit Präposition»; `/praepositionen/grammar` = `DeckGrammatikScreen`. |
| 2026-12-26 | Struktur 2 | Deck «Verben mit Präpositionen»: 17 Lektionen A1–C1 mit je einem Niveau (15 neu, `praepositionalergaenzung` erweitert, alle in `verbergaenzungen.json`; `reflexiv-praepositionen` gemeinsam mit Reflexivverben); Eintrag `verb-praep` aufgelöst; Ordner `praepositionalergaenzung` heißt «Verben mit Präposition»; `/verb-praep/grammar` = `DeckGrammatikScreen`. |
| 2026-12-26 | Struktur 2 | Deck «Positionsverben»: 12 Lektionen A1–B2 mit je einem Niveau (11 neu, `wechselpraepositionen` erweitert; `praepositionen.json`, `verben-erweitert.json`); `/positionsverben/grammar` = `DeckGrammatikScreen`; beide früheren Mini-Quiz = Übungen. |
| 2026-12-26 | Struktur 2 | Deck «Modalverben»: 19 Lektionen A1–C2 mit je einem Niveau (17 neu, `modalverben` und `modalverben-vertiefung` erweitert, alle in `verben-erweitert.json`); `/modalverben/grammar` = `DeckGrammatikScreen`; beide früheren Mini-Quiz = Übungen. |
| 2026-12-25 | Struktur 2 | Deck «Unregelmäßige Verben»: 13 Lektionen mit je einem Niveau (12 neu, `unregelmaessige-verben` erweitert, alle in `verben-erweitert.json`); `/unregelm-verben/grammar` = `DeckGrammatikScreen`; früheres Mini-Quiz = Übung in `ablaut-gruppen`. |
| 2026-12-25 | Struktur 2 | Deck «Trennbare und untrennbare Verben»: 8 Lektionen mit je einem Niveau (7 neu, `trennbare-verben` erweitert, alle in `verben-erweitert.json`); `/trennbar/grammar` = `DeckGrammatikScreen`. Titel im Katalog = Titel der Lektion (Wächter `test/eine_quelle_test.dart`). |
| 2026-12-25 | Struktur 2 | Deck «Reflexivverben»: 10 Lektionen mit je einem Niveau (9 neu, `reflexive-verben` erweitert, alle in `verben-erweitert.json`); `/reflexiv/grammar` = `DeckGrammatikScreen`. |
| 2026-12-25 | Struktur 2 | Deck «Dativ und Akkusativ Verben»: Grammatik in 11 Lektionen mit je einem Niveau geteilt (8 neu, 3 erweitert, alle in `verbergaenzungen.json`); Eintrag `dativ-verben` aufgelöst; `/dativ-verben/grammar` = `DeckGrammatikScreen` (Lektionen aus dem Katalog). Neues Feld `reihe` (Teil 1, 2, 3 einer Grammatik). |
| 2026-07-06 | G0/G1 | Map erstellt aus `old files Lukasalmani/1/Grammatik` (84 Kern-Lektionen extrahiert) + 9 Bestands-Einträge verknüpft. Katalog-Infrastruktur mit 4 Sortier-Ansichten implementiert. |
| 2026-07-07 | G2 | `GrammatikLektionScreen` + Model + Controller + Route `/grammatik/lektion/:slug` gebaut. 4 echte Lektionen aus verben-grundlagen importiert (assets/data/grammatik/verben-grundlagen.json) → live geschaltet. Quelle ist teils unvollständig; G3–G6 extrahieren die restlichen 80 Lektionen. |
| 2026-07-07 | — | Querschnitt (فاز B/L/L2): Grammatik-Screens auf VoxButton/VoxOptionButton umgestellt; alle UI-Labels der Grammatik-Screens laufen über AppL10n (FA/EN aus Settings); `grammatik_katalog.json`-Einträge haben `en`-Titel (Modell liest sie noch nicht — bei G2 mit einbauen: Eintrag-Untertitel locale-aware statt fix `fa`). |
| 2026-09-16 | G3–G6 | **Alle 84 Kern-Lektionen live.** Die Quelle war NICHT unvollständig (Notiz vom 2026-07-07 korrigiert): sie enthält 17 vollständige JSON-Dokumente, die sich einzeln herauslösen lassen (je ab dem `{` vor `"_index"`); das schon vorhandene `verben-grundlagen.json` ist mit dem Quell-Dokument byte-gleich. Übernommen **unverändert**, Dateinamen aus den Quell-Hinweisen `Resources/JSON/Grammar/<name>.json`. 75 Katalog-Einträge bekamen `route: /grammatik/lektion/<slug>`. **Bewusst unverändert:** 5 Einträge mit eigenem Feature-Screen (trennbare-verben, modalverben, unregelmaessige-verben, reflexive-verben, die-vier-faelle) — ihre Lektion ist über `/grammatik/lektion/<slug>` und die Querverweise erreichbar. **Gefunden und behoben:** die Quelle schreibt `columns` auf zwei Arten (mit/ohne Überschrift der Beschriftungsspalte) — `GrammatikTable.fromJson` vereinheitlicht das; vorher konnten die Tabellen von `verb-sein`/`verb-haben` nicht gezeichnet werden. 3 Tabellen mit `style: interactiveGrid` (Adjektivdeklination) werden als normale Tabelle gezeigt; das Üben daran gehört zu G7. 8 Querverweise der Quelle zeigen auf Slugs ohne Lektion (z. B. `temporalsaetze`, `artikel`) — sie werden wie bisher still ausgelassen, nicht geraten. Wächter: `test/grammatik_lektionen_test.dart` (Dateien ↔ Liste, Lektion ↔ Katalog, Tabellen darstellbar, dreisprachig, alle 84 Lektionen in EN und FA gezeichnet). |
| 2026-09-16 | G7a | **336 Übungen live** (multipleChoice 85 · fillBlank 82 · wordOrder 67 · transform 51 · matching 51), Daten **unverändert** aus `assets/data/grammatik/*.json` (`exercises`). Modell + einzige Bewertungsstelle: `models/grammatik_uebung.dart`; Anzeige: `widgets/uebung_karte.dart` (deutscher Text immer LTR), Folge + Ergebnis: `widgets/uebungs_sitzung.dart` (für G7b wiederverwendbar), Seite: `screens/grammatik_uebung_screen.dart`; Knopf „تمرین این درس (n)" oben und unten in jeder Lektion. **Befunde der Quelle, im Code aufgefangen:** `alternatives` bei fillBlank sind immer falsche Wahlmöglichkeiten (82/82) · 4 wordOrder mit überzähligem/großgeschriebenem Kärtchen (ex-interr-4, ex-indefpron-4, ex-waehrend-4, ex-genitiv-4) ⇒ übrige Kärtchen erlaubt, Vergleich ohne Groß-/Kleinschreibung und Satzzeichen · 7 matching mit gleichen rechten Werten ⇒ Auswahl aus den verschiedenen Werten · **`ex-komp-1…4` gibt es zweimal** (komparativ-superlativ und komposita) ⇒ eindeutig ist nur Lektion + id (`schluessel`). transform wird streng geprüft (nur Leerzeichen/Anführungszeichen/Schlusszeichen egal); „نمایش جواب" zählt als falsch. Ergebnisse werden nicht gespeichert (Training, kein Lernstand). Wächter: `test/grammatik_uebungen_test.dart` (alle 336 lesbar, je Lektion genau `exerciseSlugs`, eigene Lösung richtig / falsche falsch, jede Übung in EN und FA per Tippen gelöst, Sitzung zählt). |
| 2026-09-16 | G7b | **Niveau-Test A1–C2 live.** Einstellungen: `assets/data/grammatik_niveautest.json` — das Quell-Dokument, das sich selbst „einzige Quelle der Einstellungen" nennt, **unverändert** übernommen (10 Fragen, 70 %, A1–C2; das zweite, gleichlautende Konfig-Dokument der Quelle unterscheidet sich nur in der Beschreibung). Modell: `models/grammatik_niveautest.dart` (Prüfung der Einstellungen, Vorrat, Ziehen); Seite: `screens/grammatik_niveautest_screen.dart` (Einführung → Sitzung mit Bestehensgrenze → „آزمون تازه" zieht neu) + `NiveauTestKarte` oben in der Niveau-Ansicht des Katalogs; Route `quiz-niveau/:level` vor `:level`. **Entscheidung (Claude):** Fragen **ohne `transform`** — frei getippt und streng verglichen wäre eine andere richtige Formulierung im Test ein Fehler. Vorrat je Niveau: A1 86 · A2 146 · B1 170 · B2 107 · C1 24 · **C2 nur 3** (eine einzige C2-Lektion in der Quelle) ⇒ der C2-Test hat 3 Fragen; nichts wird aufgefüllt. Ergebnis wird **nicht gespeichert** (offene Frage an Lukas). Wächter: `test/grammatik_niveautest_test.dart`. |
| 2026-09-16 | G7c | **Übungen aus den 504 Beispielsätzen live** (Lukas: „vielfältig und zufällig"). `models/beispiel_uebungen.dart`: **je Beispielsatz genau eine Übung**, Art zufällig unter denen, die für diesen Satz ohne Raten stimmen — *bedeutung* (Satz → 4 Bedeutungen), *satzWahl* (Bedeutung → 4 Sätze), *richtigFalsch* (passt die gezeigte Bedeutung?), *matching* (3 Sätze ↔ 3 Bedeutungen, rechte Seite nie in linker Reihenfolge), *wordOrder* (Satz legen, **erstes Wort vorgegeben**, Bedeutung als Hilfe; nur einfache Sätze: ein Satz, 4–10 Wörter, keine →/+/Klammern/Doppelpunkte/Striche/Zitate). Ablenker nur aus derselben Lektion und in DE, FA **und** EN vom richtigen verschieden; alle Texte stehen so in der Quelle, nichts wird erfunden. Eine Lektionsrunde = 4 Quell-Übungen + 6 erzeugte = **10, gemischt**; „دوباره از اول" erzeugt neu. Niveau-Test: nimmt die erzeugten dazu, **außer Satzbau** (eine zweite richtige Wortstellung ist auch mit festem Anfang nicht ganz ausgeschlossen — Regel `GrammatikUebung.testTauglich`). Modell: drei neue Arten (nur für erzeugte, `ausJson` lehnt sie ab), Felder für übersetzte Optionen, Vorgabe, Beispiel-Rückmeldung. Nach dem Prüfen zeigt jede erzeugte Übung den Lektionssatz mit Bedeutung (+ `note`, falls vorhanden). **Nicht gebaut:** Lückentext aus Beispielsätzen — welches Wort fehlt und welche Ablenker sicher falsch sind, lässt sich aus den Daten nicht zuverlässig bestimmen (z. B. `weil`/`da` beide richtig). Wächter: `test/grammatik_uebungen_test.dart` (Gruppe G7c + Bedienung aller erzeugten in EN/FA), `test/grammatik_niveautest_test.dart`. |
| 2026-09-18 | L.6 | **Buch-Lektionen von Lukas, Folge 1.** Lukas schickt die Grammatik-Lektionen seiner Bücher der Reihe nach; seine Nummerierung ist NICHT die der App — die Zuordnung macht Claude und hält sie in PLAN.md → L.6 fest. ⚠️ **Kein Satz aus dem Buch wird übernommen:** aus dem Buch kommt nur das Thema, alle Erklärungen, Beispiele, Tabellen und Übungen schreibt Claude neu (andere Nomen, andere Sätze). **Lektion 1 „Grammatik aktiv" (Personalpronomen) → App-Lektion `personalpronomen`** (pronomen.json): neu sind die Blöcke „Person, Zahl und Anrede" und „Pronomen für Sachen", die Tabellen „Nominativ: Person und Zahl" und „Welches Pronomen für welches Nomen?", 4 Beispiele (ex-7…ex-10) und 6 Übungen (ex-pers-5…ex-pers-10: 1 multipleChoice, 2 fillBlank, 1 matching, 1 wordOrder, 1 transform). Bestand danach: 342 Übungen (336 + 6); A1-Vorrat des Niveau-Tests 91 (+5, transform zählt dort nie). Nichts Vorhandenes wurde gelöscht oder umgeschrieben. Tests angepasst: `grammatik_uebungen_test.dart`, `grammatik_niveautest_test.dart`. |
| 2026-11-16 | G8 | **Globale Suche über die ganze App + Glossar A–Z.** Entscheidungen Lukas: gesucht wird in allem außer den Lesetexten; Treffer **gruppiert** (Wörter → Grammatik → jedes Deck), je Gruppe 5 Treffer + «alle zeigen»; Wörter sehen aus wie in «Alle Wörter» (Symbol, Ton, Leitner-Knopf). Vorher fand die globale Suche Grammatik und Decks **gar nicht** (sie las zwei Datenbank-Tabellen, die nur der Import füllt). Regeln: `lib/features/home/data/such_index.dart` (Titel, feste Formen als ganzes Wort, Bedeutung fa/en; **keine** Beispielsätze; persische Schreibvarianten vereinheitlicht). Quellen: `home/controllers/search_controller.dart` (`suchIndexProvider`: Katalog + 13 Decks + importierte Inhalte; Decks nur wenn `FeatureFlags.isLive`). Screen: `home/screens/search_results_screen.dart`. Wortzeile jetzt EINE Stelle: `wortschatz/widgets/wortschatz_zeile.dart` (Liste + Suche). Glossar: fünfte Ansicht «A–Z»; die Ansicht-Knöpfe brechen jetzt um (Wrap), damit alle fünf auf dem Handy sichtbar sind. Wächter: `test/such_index_test.dart`, `test/globale_suche_test.dart` (jeder Bereich hat Einträge, jede Route führt auf eine Seite). |
