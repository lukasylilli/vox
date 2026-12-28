// FILE: lib/core/grammatikon/grammatikon_katalog.dart
// PURPOSE: DIE Liste aller Symbole der App (Entscheidung Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md): Form, Logik, Erklärung und Beispiel.
//          Die Anleitung (Fragen › App-Anleitung › Symbole) zeigt genau diese
//          Liste; test/grammatikon_katalog_test.dart zeichnet jedes Symbol und
//          schlägt fehl, wenn eines fehlt, leer ist oder zwei gleich aussehen.
//          Neues Symbol = hier eintragen, sonst nirgends.
import 'grammatikon_resolver.dart';
import 'grammatikon_spec.dart';

/// Ein Symbol mit seiner Erklärung.
class GrammatikonEintrag {
  const GrammatikonEintrag({
    required this.id,
    required this.wort,
    this.endung = '',
    required this.name,
    required this.symbol,
    required this.logikFa,
    required this.logikEn,
    required this.satzDe,
    required this.satzFa,
    required this.satzEn,
  });

  final String id;

  /// Beispielwort und seine Endung (leer = nichts hervorheben).
  final String wort, endung;

  /// Deutscher Fachname, z. B. «Nominativ».
  final String name;
  final GrammatikonDescriptor symbol;

  /// Warum das Symbol so aussieht.
  final String logikFa, logikEn;

  /// Beispielsatz; `**Wort**` = hervorgehoben.
  final String satzDe, satzFa, satzEn;
}

/// Eine Familie von Symbolen (Nomen, Verb …).
class GrammatikonGruppe {
  const GrammatikonGruppe({
    required this.id,
    required this.titelDe,
    required this.titelFa,
    required this.logikFa,
    required this.logikEn,
    required this.eintraege,
  });

  final String id, titelDe, titelFa, logikFa, logikEn;
  final List<GrammatikonEintrag> eintraege;
}

/// Der Eintrag, der das Symbol [d] eines Wortes erklärt (Antippen auf der
/// Wort-Seite und in den Lektionen öffnet ihn in der Anleitung). Die Genusfarbe zählt nur, wenn
/// zwei Einträge sonst gleich sind. Verb: die Anleitung erklärt Umriss und
/// Präfix je einzeln — fehlt die genaue Verbindung, gilt das Präfix.
GrammatikonEintrag? grammatikonEintragFuer(GrammatikonDescriptor d) {
  if (d.shape == GrammatikonDescriptor.keinSymbol) return null;
  final istVerb = d.color == GrammatikonSpec.verb;
  final alle = [
    for (final g in grammatikonKatalog)
      for (final e in g.eintraege)
        if ((e.symbol.color == GrammatikonSpec.verb) == istVerb) e,
  ];
  for (final e in alle) {
    if (e.symbol == d) return e;
  }
  for (final e in alle) {
    final s = e.symbol;
    if (s.shape == d.shape &&
        s.fuellung == d.fuellung &&
        s.marker == d.marker &&
        s.innen == d.innen &&
        s.groesse == d.groesse &&
        s.rahmen == d.rahmen) {
      return e;
    }
  }
  // Verbindungen, die keinen eigenen Eintrag haben, weil jeder Teil schon
  // erklärt ist: verb + Präfix, Zeitform auf anderem Umriss, «einem» (Dativ
  // des leeren Artikels), Endung mit dickem Rand.
  final passt = <bool Function(GrammatikonDescriptor)>[
    if (istVerb) ...[
      if (d.innen != null) (s) => s.innen == d.innen,
      if (d.marker != null) (s) => s.marker == d.marker,
      if (d.fuellung.startsWith('streifen')) (s) => s.fuellung == d.fuellung,
    ] else ...[
      (s) =>
          s.fuellung == d.fuellung &&
          s.groesse == d.groesse &&
          s.shape == d.shape,
      (s) => s.fuellung == d.fuellung && s.groesse == d.groesse,
    ],
  ];
  for (final p in passt) {
    for (final e in alle) {
      if (p(e.symbol)) return e;
    }
  }
  return null;
}

const List<GrammatikonGruppe> grammatikonKatalog = [
  GrammatikonGruppe(
    id: 'nomen',
    titelDe: 'Nomen',
    titelFa: 'اسم',
    logikFa:
        'مربع یعنی اسم. رنگ، جنس اسم را نشان می‌دهد و شکل، حالت آن در جمله (Kasus) را.',
    logikEn:
        'A square stands for a noun. The colour shows the gender and the shape shows the case.',
    eintraege: [
      GrammatikonEintrag(
        id: 'nomen_nominativ',
        wort: 'Buch',
        name: 'Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'مربع پر: اسم در Nominativ، یعنی فاعل جمله. مربع محکم روی زمین ایستاده است.',
        logikEn:
            'Filled square: the noun is in the nominative, the subject. A square stands firmly on the ground.',
        satzDe: 'Das **Buch** ist neu.',
        satzFa: 'کتاب نو است.',
        satzEn: 'The book is new.',
      ),
      GrammatikonEintrag(
        id: 'nomen_akkusativ',
        wort: 'Buch',
        name: 'Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'همان مربع، ولی چرخیده: کار روی اسم انجام می‌شود، پس دیگر محکم نایستاده است.',
        logikEn:
            'The same square, turned: something is done to the noun, so it no longer stands firmly.',
        satzDe: 'Ich lese das **Buch**.',
        satzFa: 'من کتاب را می‌خوانم.',
        satzEn: 'I am reading the book.',
      ),
      GrammatikonEintrag(
        id: 'nomen_dativ',
        wort: 'Buch',
        name: 'Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'مثلث مثل یک فلش است: چیزی به طرف این اسم می‌رود یا به آن ربط دارد.',
        logikEn:
            'The triangle is like an arrow: something goes to this noun or relates to it.',
        satzDe: 'Ich lese in dem **Buch**.',
        satzFa: 'من در آن کتاب می‌خوانم.',
        satzEn: 'I am reading in the book.',
      ),
      GrammatikonEintrag(
        id: 'nomen_genitiv',
        wort: 'Buches',
        endung: 'es',
        name: 'Genitiv',
        symbol: GrammatikonDescriptor(
          shape: 'ellipse',
          fuellung: 'voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa: 'شکل چشم: نشان می‌دهد چیزی مال چه کسی یا چه چیزی است.',
        logikEn: 'The eye shape shows who or what something belongs to.',
        satzDe: 'Der Titel des **Buches** ist lang.',
        satzFa: 'عنوان کتاب طولانی است.',
        satzEn: 'The title of the book is long.',
      ),
      GrammatikonEintrag(
        id: 'verb_als_nomen',
        wort: 'Essen',
        name: 'Verb als Nomen',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'verb_innen',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'دایره‌ی خاکستری یعنی فعل. اینجا فعل داخل یک اسم نشسته است: essen می‌شود das Essen. چنین اسمی همیشه das است.',
        logikEn:
            'A grey circle stands for a verb. Here the verb sits inside a noun: essen becomes das Essen. Such a noun is always das.',
        satzDe: 'Das **Essen** schmeckt gut.',
        satzFa: 'غذا خوشمزه است.',
        satzEn: 'The food tastes good.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_als_nomen',
        wort: 'Gute',
        endung: 'e',
        name: 'Adjektiv als Nomen',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'halb_unten',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'نیمه‌ی بالا خالی مثل صفت، نیمه‌ی پایین رنگی مثل اسم: نصف صفت، نصف اسم.',
        logikEn:
            'The upper half is empty like an adjective, the lower half is coloured like a noun: half adjective, half noun.',
        satzDe: 'Das **Gute** daran ist der Preis.',
        satzFa: 'خوبی‌اش قیمتش است.',
        satzEn: 'The good thing about it is the price.',
      ),
      GrammatikonEintrag(
        id: 'beide_genera',
        wort: 'Abgeordnete',
        endung: 'e',
        name: 'Adjektiv als Nomen, der und die',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'halb_unten',
          color: GrammatikonSpec.beideGenera,
        ),
        logikFa:
            'همان شکل، ولی بنفش: این اسم هم der دارد و هم die، بسته به اینکه درباره‌ی مرد است یا زن.',
        logikEn:
            'The same shape in purple: this noun can take der or die, depending on whether it refers to a man or a woman.',
        satzDe: 'Die **Abgeordnete** spricht im Parlament.',
        satzFa: 'نماینده در مجلس صحبت می‌کند.',
        satzEn: 'The member of parliament is speaking in parliament.',
      ),
      GrammatikonEintrag(
        id: 'partizip1_als_nomen',
        wort: 'Lesende',
        endung: 'e',
        name: 'Partizip I als Nomen',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_vertikal',
          color: GrammatikonSpec.feminin,
        ),
        logikFa:
            'خط‌های عمودی یعنی Partizip I (lesend). مربع رنگی یعنی حالا اسم است: کسی که دارد می‌خواند.',
        logikEn:
            'Vertical lines stand for the present participle (lesend). The coloured square means it is now a noun: someone who is reading.',
        satzDe: 'Die **Lesende** sitzt am Fenster.',
        satzFa: 'زنی که دارد می‌خواند، کنار پنجره نشسته است.',
        satzEn: 'The woman who is reading sits by the window.',
      ),
      GrammatikonEintrag(
        id: 'partizip2_als_nomen',
        wort: 'Verletzte',
        endung: 'e',
        name: 'Partizip II als Nomen',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_diagonal',
          color: GrammatikonSpec.feminin,
        ),
        logikFa:
            'خط‌های مورب یعنی Partizip II (verletzt). مربع رنگی یعنی حالا اسم است: کسی که زخمی شده.',
        logikEn:
            'Diagonal lines stand for the past participle (verletzt). The coloured square means it is now a noun: someone who has been injured.',
        satzDe: 'Die **Verletzte** liegt im Krankenhaus.',
        satzFa: 'زن زخمی در بیمارستان بستری است.',
        satzEn: 'The injured woman is in hospital.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'artikel',
    titelDe: 'Artikel',
    titelFa: 'آرتیکل',
    logikFa:
        'آرتیکل کوچک است، چون فقط همراه اسم می‌آید. آرتیکل معین (der، die، das) پر است؛ آرتیکل نامعین (ein) خالی است.',
    logikEn:
        'The article is small because it only accompanies a noun. The definite article (der, die, das) is filled, the indefinite one (ein) is empty.',
    eintraege: [
      GrammatikonEintrag(
        id: 'artikel_bestimmt_nominativ',
        wort: 'das',
        endung: 'as',
        name: 'Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          groesse: 'klein',
        ),
        logikFa:
            'مربع کوچک پر: جنس معلوم است، پس رنگ دارد. der آبی است، die قرمز و das سبز.',
        logikEn:
            'Small filled square: the gender is clear, so it has a colour. der is blue, die is red and das is green.',
        satzDe: '**Das** Kind spielt.',
        satzFa: 'بچه بازی می‌کند.',
        satzEn: 'The child is playing.',
      ),
      GrammatikonEintrag(
        id: 'artikel_bestimmt_akkusativ',
        wort: 'das',
        endung: 'as',
        name: 'Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          groesse: 'klein',
        ),
        logikFa: 'لوزی کوچک: آرتیکل همیشه همان شکل اسم خودش را دارد.',
        logikEn:
            'Small diamond: the article always has the same shape as its noun.',
        satzDe: 'Ich sehe **das** Kind.',
        satzFa: 'من بچه را می‌بینم.',
        satzEn: 'I see the child.',
      ),
      GrammatikonEintrag(
        id: 'artikel_bestimmt_dativ',
        wort: 'dem',
        endung: 'em',
        name: 'Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          groesse: 'klein',
        ),
        logikFa: 'مثلث کوچک: das در Dativ می‌شود dem.',
        logikEn: 'Small triangle: in the dative, das becomes dem.',
        satzDe: 'Ich helfe **dem** Kind.',
        satzFa: 'من به بچه کمک می‌کنم.',
        satzEn: 'I am helping the child.',
      ),
      GrammatikonEintrag(
        id: 'artikel_bestimmt_genitiv',
        wort: 'des',
        endung: 'es',
        name: 'Genitiv',
        symbol: GrammatikonDescriptor(
          shape: 'ellipse',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          groesse: 'klein',
        ),
        logikFa: 'چشم کوچک: das در Genitiv می‌شود des.',
        logikEn: 'Small eye: in the genitive, das becomes des.',
        satzDe: 'Der Name **des** Kindes ist Mia.',
        satzFa: 'اسم بچه میا است.',
        satzEn: 'The name of the child is Mia.',
      ),
      GrammatikonEintrag(
        id: 'artikel_unbestimmt_nominativ',
        wort: 'ein',
        name: 'Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          groesse: 'klein',
        ),
        logikFa:
            'مربع کوچک خالی: ein پایانه ندارد و جنس را نشان نمی‌دهد، پس رنگ ندارد.',
        logikEn:
            'Small empty square: ein has no ending and does not show the gender, so it has no colour.',
        satzDe: '**Ein** Kind spielt.',
        satzFa: 'یک بچه بازی می‌کند.',
        satzEn: 'A child is playing.',
      ),
      GrammatikonEintrag(
        id: 'artikel_unbestimmt_akkusativ',
        wort: 'ein',
        name: 'Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          groesse: 'klein',
        ),
        logikFa: 'لوزی کوچک خالی: همان ein، این بار در Akkusativ.',
        logikEn:
            'Small empty diamond: the same ein, this time in the accusative.',
        satzDe: 'Ich sehe **ein** Kind.',
        satzFa: 'من یک بچه می‌بینم.',
        satzEn: 'I see a child.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'adjektiv',
    titelDe: 'Adjektiv',
    titelFa: 'صفت',
    logikFa:
        'صفت مربع خالی است، چون خودش جنس ندارد. وقتی پایانه می‌گیرد، فقط همان پایانه رنگی می‌شود. صفت از آرتیکل بزرگ‌تر و از اسم کوچک‌تر است.',
    logikEn:
        'An adjective is an empty square because it has no gender of its own. When it takes an ending, only that ending is coloured. It is larger than an article and smaller than a noun.',
    eintraege: [
      GrammatikonEintrag(
        id: 'adjektiv_grundform',
        wort: 'klein',
        name: 'Grundform',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          groesse: 'mittel',
        ),
        logikFa: 'مربع خالی: صفت بدون پایانه.',
        logikEn: 'Empty square: the adjective without an ending.',
        satzDe: 'Das Haus ist **klein**.',
        satzFa: 'خانه کوچک است.',
        satzEn: 'The house is small.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_komparativ',
        wort: 'kleiner',
        endung: 'er',
        name: 'Komparativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          rahmen: 'dick',
          groesse: 'mittel',
        ),
        logikFa: 'خط دور ضخیم‌تر: «کوچک‌تر». هرچه مقایسه قوی‌تر، خط ضخیم‌تر.',
        logikEn:
            'Thicker outline: “smaller”. The stronger the comparison, the thicker the line.',
        satzDe: 'Mein Haus ist **kleiner**.',
        satzFa: 'خانه‌ی من کوچک‌تر است.',
        satzEn: 'My house is smaller.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_superlativ',
        wort: 'kleinsten',
        endung: 'sten',
        name: 'Superlativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          rahmen: 'sehr_dick',
          groesse: 'mittel',
        ),
        logikFa: 'ضخیم‌ترین خط: «از همه کوچک‌تر».',
        logikEn: 'The thickest outline: “the smallest”.',
        satzDe: 'Dieses Haus ist am **kleinsten**.',
        satzFa: 'این خانه از همه کوچک‌تر است.',
        satzEn: 'This house is the smallest.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_endung_nominativ',
        wort: 'kleines',
        endung: 'es',
        name: 'Mit Endung, Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa:
            'فقط تکه‌ی سمت راست رنگی است، چون فقط پایانه‌ی es جنس را نشان می‌دهد. خود klein بی‌رنگ می‌ماند.',
        logikEn:
            'Only the right part is coloured because only the ending es shows the gender. klein itself stays colourless.',
        satzDe: 'Ein **kleines** Kind spielt.',
        satzFa: 'یک بچه‌ی کوچک بازی می‌کند.',
        satzEn: 'A small child is playing.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_endung_akkusativ',
        wort: 'kleines',
        endung: 'es',
        name: 'Mit Endung, Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa: 'لوزی با پایانه‌ی رنگی: شکل با اسم یکی است.',
        logikEn: 'Diamond with a coloured ending: the shape matches the noun.',
        satzDe: 'Ich sehe ein **kleines** Kind.',
        satzFa: 'من یک بچه‌ی کوچک می‌بینم.',
        satzEn: 'I see a small child.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_endung_dativ',
        wort: 'kleinem',
        endung: 'em',
        name: 'Mit Endung, Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa: 'مثلث با پایانه‌ی رنگی: پایانه‌ی em یعنی Dativ.',
        logikEn:
            'Triangle with a coloured ending: the ending em shows the dative.',
        satzDe: 'Er reist mit **kleinem** Gepäck.',
        satzFa: 'او با بار کم سفر می‌کند.',
        satzEn: 'He travels with little luggage.',
      ),
      GrammatikonEintrag(
        id: 'adjektiv_endung_genitiv',
        wort: 'kleinen',
        endung: 'en',
        name: 'Mit Endung, Genitiv',
        symbol: GrammatikonDescriptor(
          shape: 'ellipse',
          fuellung: 'endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa: 'چشم با پایانه‌ی رنگی: صفت در Genitiv.',
        logikEn: 'Eye with a coloured ending: the adjective in the genitive.',
        satzDe: 'Das Zimmer des **kleinen** Kindes ist hell.',
        satzFa: 'اتاق بچه‌ی کوچک روشن است.',
        satzEn: 'The small child’s room is bright.',
      ),
      GrammatikonEintrag(
        id: 'partizip1_grundform',
        wort: 'spannend',
        name: 'Partizip I als Adjektiv',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_vertikal',
          color: GrammatikonSpec.kontur,
          groesse: 'mittel',
        ),
        logikFa:
            'مربع خالی مثل klein، با خط‌های عمودی: این صفت از یک فعل آمده است (spannen می‌شود spannend). پایانه ندارد، پس رنگ هم ندارد.',
        logikEn:
            'An empty square like klein, with vertical lines: this adjective comes from a verb (spannen becomes spannend). It has no ending, so it has no colour.',
        satzDe: 'Der Film ist **spannend**.',
        satzFa: 'فیلم هیجان‌انگیز است.',
        satzEn: 'The film is exciting.',
      ),
      GrammatikonEintrag(
        id: 'partizip2_grundform',
        wort: 'verliebt',
        name: 'Partizip II als Adjektiv',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_diagonal',
          color: GrammatikonSpec.kontur,
          groesse: 'mittel',
        ),
        logikFa:
            'مربع خالی با خط‌های مورب: این صفت هم از یک فعل آمده است، این بار از Partizip II (sich verlieben می‌شود verliebt).',
        logikEn:
            'An empty square with diagonal lines: this adjective also comes from a verb, this time from the past participle (sich verlieben becomes verliebt).',
        satzDe: 'Sie ist **verliebt**.',
        satzFa: 'او عاشق شده است.',
        satzEn: 'She is in love.',
      ),
      GrammatikonEintrag(
        id: 'partizip1_adjektiv',
        wort: 'kochendes',
        endung: 'es',
        name: 'Partizip I mit Endung',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_vertikal_endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa:
            'خط‌های عمودی یعنی Partizip I (kochend)، تکه‌ی رنگی یعنی پایانه. کار همین الان در حال انجام است.',
        logikEn:
            'Vertical lines stand for the present participle (kochend), the coloured part is the ending. The action is happening right now.',
        satzDe: '**Kochendes** Wasser ist heiß.',
        satzFa: 'آب در حال جوش داغ است.',
        satzEn: 'Boiling water is hot.',
      ),
      GrammatikonEintrag(
        id: 'partizip2_adjektiv',
        wort: 'gekochtes',
        endung: 'es',
        name: 'Partizip II mit Endung',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'streifen_diagonal_endung',
          color: GrammatikonSpec.neutral,
          groesse: 'mittel',
        ),
        logikFa:
            'خط‌های مورب یعنی Partizip II (gekocht)، تکه‌ی رنگی یعنی پایانه. کار تمام شده است.',
        logikEn:
            'Diagonal lines stand for the past participle (gekocht), the coloured part is the ending. The action is finished.',
        satzDe: 'Ich esse ein **gekochtes** Ei.',
        satzFa: 'من یک تخم‌مرغ آب‌پز می‌خورم.',
        satzEn: 'I am eating a boiled egg.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'pronomen',
    titelDe: 'Pronomen',
    titelFa: 'ضمیر',
    logikFa:
        'ضمیر دو شکل داخل هم است، چون جای یک اسم نشسته است. رنگ فقط جایی می‌آید که ضمیر جنس را نشان می‌دهد.',
    logikEn:
        'A pronoun is a shape inside a shape because it takes the place of a noun. It is coloured only where it shows the gender.',
    eintraege: [
      GrammatikonEintrag(
        id: 'pronomen_ohne_genus_nominativ',
        wort: 'ich',
        name: 'Ohne Genus, Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'doppel_hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'خالی: ich هم برای زن است و هم برای مرد، پس جنس ندارد.',
        logikEn:
            'Empty: ich is used by women and men alike, so it has no gender.',
        satzDe: '**Ich** komme aus Wien.',
        satzFa: 'من اهل وین هستم.',
        satzEn: 'I come from Vienna.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_ohne_genus_akkusativ',
        wort: 'mich',
        name: 'Ohne Genus, Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'doppel_hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'همان ich، ولی در Akkusativ: لوزی.',
        logikEn: 'The same ich, but in the accusative: a diamond.',
        satzDe: 'Er sieht **mich**.',
        satzFa: 'او مرا می‌بیند.',
        satzEn: 'He sees me.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_ohne_genus_dativ',
        wort: 'mir',
        name: 'Ohne Genus, Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'doppel_hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'همان ich، ولی در Dativ: مثلث.',
        logikEn: 'The same ich, but in the dative: a triangle.',
        satzDe: 'Er hilft **mir**.',
        satzFa: 'او به من کمک می‌کند.',
        satzEn: 'He helps me.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_genus_nominativ',
        wort: 'es',
        name: 'Mit Genus, Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'doppel_voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'کاملاً رنگی: es خودش جنس را نشان می‌دهد. er آبی است و sie قرمز.',
        logikEn:
            'Fully coloured: es itself shows the gender. er is blue and sie is red.',
        satzDe: 'Das Kind lacht. **Es** ist froh.',
        satzFa: 'بچه می‌خندد. او خوشحال است.',
        satzEn: 'The child is laughing. It is happy.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_genus_akkusativ',
        wort: 'es',
        name: 'Mit Genus, Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'doppel_voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa: 'لوزی رنگی: es در Akkusativ.',
        logikEn: 'Coloured diamond: es in the accusative.',
        satzDe: 'Das Buch ist gut. Ich lese **es**.',
        satzFa: 'کتاب خوب است. من آن را می‌خوانم.',
        satzEn: 'The book is good. I am reading it.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_genus_dativ',
        wort: 'ihm',
        name: 'Mit Genus, Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'doppel_voll',
          color: GrammatikonSpec.neutral,
        ),
        logikFa: 'مثلث رنگی: es در Dativ می‌شود ihm.',
        logikEn: 'Coloured triangle: in the dative, es becomes ihm.',
        satzDe: 'Das Kind weint. Ich helfe **ihm**.',
        satzFa: 'بچه گریه می‌کند. من به او کمک می‌کنم.',
        satzEn: 'The child is crying. I am helping it.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_endung_nominativ',
        wort: 'meins',
        endung: 's',
        name: 'Genus in der Endung, Nominativ',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'doppel_innen',
          color: GrammatikonSpec.neutral,
        ),
        logikFa:
            'فقط شکل داخلی رنگی است: mein جنس ندارد، ولی پایانه‌ی s جنس را نشان می‌دهد. dieser و jeder هم همین‌طورند.',
        logikEn:
            'Only the inner shape is coloured: mein has no gender, but the ending s shows it. dieser and jeder work the same way.',
        satzDe: 'Das Buch hier ist **meins**.',
        satzFa: 'این کتاب مال من است.',
        satzEn: 'This book is mine.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_endung_akkusativ',
        wort: 'meins',
        endung: 's',
        name: 'Genus in der Endung, Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'raute',
          fuellung: 'doppel_innen',
          color: GrammatikonSpec.neutral,
        ),
        logikFa: 'لوزی با شکل داخلی رنگی: همان meins در Akkusativ.',
        logikEn:
            'Diamond with a coloured inner shape: the same meins in the accusative.',
        satzDe: 'Dein Handy ist weg? Nimm **meins**.',
        satzFa: 'گوشی‌ات نیست؟ مال مرا بردار.',
        satzEn: 'Your phone is gone? Take mine.',
      ),
      GrammatikonEintrag(
        id: 'pronomen_endung_dativ',
        wort: 'meinem',
        endung: 'em',
        name: 'Genus in der Endung, Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'dreieck_links',
          fuellung: 'doppel_innen',
          color: GrammatikonSpec.neutral,
        ),
        logikFa: 'مثلث با شکل داخلی رنگی: پایانه‌ی em یعنی Dativ.',
        logikEn:
            'Triangle with a coloured inner shape: the ending em shows the dative.',
        satzDe: 'Dein Auto steht neben **meinem**.',
        satzFa: 'ماشین تو کنار مال من ایستاده است.',
        satzEn: 'Your car is parked next to mine.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'verb',
    titelDe: 'Verb',
    titelFa: 'فعل',
    logikFa:
        'فعل خاکستری و گرد است، چون جنس ندارد و حرکت می‌کند. لبه‌اش می‌گوید باقاعده است یا نه.',
    logikEn:
        'A verb is grey and round because it has no gender and is about movement. Its edge tells you whether it is regular.',
    eintraege: [
      GrammatikonEintrag(
        id: 'verb_regelmaessig',
        wort: 'lernen',
        endung: 'en',
        name: 'Regelmäßig',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
        ),
        logikFa:
            'دایره‌ی صاف: همه‌ی شکل‌ها طبق قاعده ساخته می‌شوند (lernte، gelernt).',
        logikEn: 'Smooth circle: all forms follow the rule (lernte, gelernt).',
        satzDe: 'Ich **lerne** Deutsch.',
        satzFa: 'من آلمانی یاد می‌گیرم.',
        satzEn: 'I am learning German.',
      ),
      GrammatikonEintrag(
        id: 'verb_unregelmaessig',
        wort: 'sprechen',
        endung: 'en',
        name: 'Unregelmäßig',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
        ),
        logikFa:
            'لبه‌ی موج‌دار: فعل از قاعده بیرون می‌زند و باید شکل‌هایش را یاد گرفت (sprach، gesprochen).',
        logikEn:
            'Wavy edge: the verb departs from the rule and you have to learn its forms (sprach, gesprochen).',
        satzDe: 'Ich **spreche** Deutsch.',
        satzFa: 'من آلمانی حرف می‌زنم.',
        satzEn: 'I speak German.',
      ),
      GrammatikonEintrag(
        id: 'verb_gemischt',
        wort: 'denken',
        endung: 'en',
        name: 'Gemischt',
        symbol: GrammatikonDescriptor(
          shape: 'blob_halb',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
        ),
        logikFa:
            'نصف صاف، نصف موج‌دار: پایانه مثل فعل باقاعده است، ولی صدای وسط عوض می‌شود (dachte، gedacht).',
        logikEn:
            'Half smooth, half wavy: the endings are regular, but the vowel changes (dachte, gedacht).',
        satzDe: 'Ich **denke** an dich.',
        satzFa: 'من به تو فکر می‌کنم.',
        satzEn: 'I am thinking of you.',
      ),
      GrammatikonEintrag(
        id: 'verb_hilfsverb',
        wort: 'sein',
        name: 'Hilfsverb',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'leer',
          color: GrammatikonSpec.verb,
        ),
        logikFa:
            'خالی: فعل کمکی اغلب فعل دیگری را همراهی می‌کند و خودش معنی کمی دارد. فقط sein، haben و werden.',
        logikEn:
            'Empty: an auxiliary verb often accompanies another verb and carries little meaning itself. Only sein, haben and werden.',
        satzDe: 'Ich **bin** nach Hause gegangen.',
        satzFa: 'من به خانه رفته‌ام.',
        satzEn: 'I went home.',
      ),
      GrammatikonEintrag(
        id: 'verb_modalverb',
        wort: 'können',
        endung: 'en',
        name: 'Modalverb',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'loch',
          color: GrammatikonSpec.verb,
        ),
        logikFa:
            'سوراخ وسط: جای فعل دوم است. فعل وجهی معمولاً یک فعل دیگر لازم دارد.',
        logikEn:
            'The hole is the place for a second verb. A modal verb usually needs another verb.',
        satzDe: 'Ich **kann** gut schwimmen.',
        satzFa: 'من خوب شنا بلدم.',
        satzEn: 'I can swim well.',
      ),
      GrammatikonEintrag(
        id: 'verb_trennbar',
        wort: 'abholen',
        endung: 'en',
        name: 'Trennbar',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          innen: 'praefix_aussen',
        ),
        logikFa: 'تکه‌ی کوچک بیرون است و فاصله دارد: پیشوند از فعل جدا می‌شود.',
        logikEn:
            'The small piece is outside with a gap: the prefix separates from the verb.',
        satzDe: 'Ich **hole** dich **ab**.',
        satzFa: 'من دنبالت می‌آیم.',
        satzEn: 'I will pick you up.',
      ),
      GrammatikonEintrag(
        id: 'verb_trennbar_unregelmaessig',
        wort: 'anrufen',
        endung: 'en',
        name: 'Trennbar, unregelmäßig',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          innen: 'praefix_aussen',
        ),
        logikFa:
            'هم جداشدنی و هم بی‌قاعده: تکه‌ی بیرونی و لبه‌ی موج‌دار (rief an، angerufen).',
        logikEn:
            'Both separable and irregular: an outer piece and a wavy edge (rief an, angerufen).',
        satzDe: 'Ich **rufe** dich **an**.',
        satzFa: 'من به تو زنگ می‌زنم.',
        satzEn: 'I will call you.',
      ),
      GrammatikonEintrag(
        id: 'verb_untrennbar',
        wort: 'bezahlen',
        endung: 'en',
        name: 'Untrennbar',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          innen: 'praefix_innen',
        ),
        logikFa: 'تکه‌ی کوچک داخل فعل است: پیشوند هرگز جدا نمی‌شود.',
        logikEn:
            'The small piece is inside the verb: the prefix never separates.',
        satzDe: 'Ich **bezahle** die Rechnung.',
        satzFa: 'من صورت‌حساب را می‌پردازم.',
        satzEn: 'I am paying the bill.',
      ),
      GrammatikonEintrag(
        id: 'verb_beides',
        wort: 'umfahren',
        endung: 'en',
        name: 'Trennbar oder untrennbar',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          innen: 'praefix_beides',
        ),
        logikFa:
            'تکه‌ی کوچک روی لبه است: پیشوند گاهی جدا می‌شود و گاهی نه، و معنی عوض می‌شود.',
        logikEn:
            'The small piece is on the edge: the prefix sometimes separates and sometimes does not, and the meaning changes.',
        satzDe: 'Wir **umfahren** den Stau.',
        satzFa: 'ما ترافیک را دور می‌زنیم.',
        satzEn: 'We are driving around the traffic jam.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'verbform',
    titelDe: 'Formen des Verbs',
    titelFa: 'شکل‌های فعل',
    logikFa:
        'خط روی فعل مثل عقربه‌ی ساعت است: راست یعنی حال، کج به عقب یعنی گذشته. عقربه‌ی خالی یعنی واقعی نیست یا نقل‌قول است.',
    logikEn:
        'The mark on the verb is like the hand of a clock: upright means now, tilted back means the past. An empty hand means it is not real or is reported.',
    eintraege: [
      GrammatikonEintrag(
        id: 'form_praesens',
        wort: 'hast',
        endung: 'st',
        name: 'Präsens',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          marker: 'praesens',
        ),
        logikFa: 'عقربه‌ی راست و پر: حال.',
        logikEn: 'Upright filled hand: the present.',
        satzDe: 'Du **hast** Zeit.',
        satzFa: 'تو وقت داری.',
        satzEn: 'You have time.',
      ),
      GrammatikonEintrag(
        id: 'form_praeteritum',
        wort: 'hattest',
        endung: 'test',
        name: 'Präteritum',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          marker: 'praeteritum',
        ),
        logikFa: 'عقربه به عقب کج شده است: گذشته.',
        logikEn: 'The hand is tilted back: the past.',
        satzDe: 'Du **hattest** Zeit.',
        satzFa: 'تو وقت داشتی.',
        satzEn: 'You had time.',
      ),
      GrammatikonEintrag(
        id: 'form_konjunktiv1',
        wort: 'habest',
        endung: 'est',
        name: 'Konjunktiv I',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          marker: 'konjunktiv1',
        ),
        logikFa: 'عقربه‌ی راست ولی خالی: حرف کس دیگری نقل می‌شود.',
        logikEn:
            'Upright but empty hand: you are reporting what someone else said.',
        satzDe: 'Er sagt, du **habest** Zeit.',
        satzFa: 'او می‌گوید که تو وقت داری.',
        satzEn: 'He says that you have time.',
      ),
      GrammatikonEintrag(
        id: 'form_konjunktiv2',
        wort: 'hättest',
        endung: 'test',
        name: 'Konjunktiv II',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          marker: 'konjunktiv2',
        ),
        logikFa:
            'دو عقربه‌ی خالی و کج: از شکل گذشته ساخته می‌شود، ولی واقعی نیست؛ آرزو یا فرض است.',
        logikEn:
            'Two empty tilted hands: it is built from the past form but is not real; it is a wish or a condition.',
        satzDe: 'Wenn du Zeit **hättest**, kämst du mit.',
        satzFa: 'اگر وقت داشتی، همراه ما می‌آمدی.',
        satzEn: 'If you had time, you would come along.',
      ),
      GrammatikonEintrag(
        id: 'form_imperativ',
        wort: 'hab',
        name: 'Imperativ',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'voll',
          color: GrammatikonSpec.verb,
          marker: 'ausrufezeichen',
        ),
        logikFa: 'علامت تعجب: دستور یا خواهش.',
        logikEn: 'Exclamation mark: a command or a request.',
        satzDe: '**Hab** keine Angst!',
        satzFa: 'نترس!',
        satzEn: 'Do not be afraid!',
      ),
      GrammatikonEintrag(
        id: 'form_partizip1',
        wort: 'habend',
        endung: 'end',
        name: 'Partizip I',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'streifen_vertikal',
          color: GrammatikonSpec.verb,
        ),
        logikFa: 'خط‌های عمودی: کار در حال انجام است. ساخت: فعل + d.',
        logikEn:
            'Vertical lines: the action is in progress. Formation: verb + d.',
        satzDe: 'Nichts Böses im Sinn **habend**, ging er weiter.',
        satzFa: 'او بی‌آنکه قصد بدی داشته باشد، به راهش ادامه داد.',
        satzEn: 'Meaning no harm, he walked on.',
      ),
      GrammatikonEintrag(
        id: 'form_partizip2',
        wort: 'gehabt',
        endung: 't',
        name: 'Partizip II',
        symbol: GrammatikonDescriptor(
          shape: 'blob_wellig',
          fuellung: 'streifen_diagonal',
          color: GrammatikonSpec.verb,
        ),
        logikFa: 'خط‌های مورب: کار تمام شده است. در Perfekt و Passiv می‌آید.',
        logikEn:
            'Diagonal lines: the action is finished. It is used in the perfect and the passive.',
        satzDe: 'Ich habe Glück **gehabt**.',
        satzFa: 'من شانس آوردم.',
        satzEn: 'I was lucky.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'adverb',
    titelDe: 'Adverb',
    titelFa: 'قید',
    logikFa:
        'قید دایره‌ی خالی است: مثل فعل گرد است، چون اغلب فعل را توضیح می‌دهد، و خالی است، چون هرگز پایانه‌ی جنس نمی‌گیرد.',
    logikEn:
        'An adverb is an empty circle: round like a verb because it often describes a verb, and empty because it never takes a gender ending.',
    eintraege: [
      GrammatikonEintrag(
        id: 'adverb_grundform',
        wort: 'wohl',
        name: 'Grundform',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'دایره‌ی خالی: قید ساده.',
        logikEn: 'Empty circle: a simple adverb.',
        satzDe: 'Ich fühle mich **wohl**.',
        satzFa: 'حالم خوب است.',
        satzEn: 'I feel well.',
      ),
      GrammatikonEintrag(
        id: 'adverb_komparativ',
        wort: 'wohler',
        endung: 'er',
        name: 'Komparativ',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          rahmen: 'dick',
        ),
        logikFa: 'خط ضخیم‌تر، مثل صفت: مقایسه.',
        logikEn: 'Thicker line, as with adjectives: comparison.',
        satzDe: 'Hier fühle ich mich **wohler**.',
        satzFa: 'اینجا حالم بهتر است.',
        satzEn: 'I feel better here.',
      ),
      GrammatikonEintrag(
        id: 'adverb_superlativ',
        wort: 'wohlsten',
        endung: 'sten',
        name: 'Superlativ',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          rahmen: 'sehr_dick',
        ),
        logikFa: 'ضخیم‌ترین خط: بالاترین درجه.',
        logikEn: 'The thickest line: the highest degree.',
        satzDe: 'Zu Hause fühle ich mich am **wohlsten**.',
        satzFa: 'در خانه از همه‌جا بهترم.',
        satzEn: 'I feel best at home.',
      ),
      GrammatikonEintrag(
        id: 'partizip1_adverb',
        wort: 'singend',
        endung: 'end',
        name: 'Partizip I als Adverb',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'streifen_vertikal',
          color: GrammatikonSpec.kontur,
        ),
        logikFa:
            'خط‌های عمودی (Partizip I) در دایره‌ی قید: می‌گوید کار چطور انجام می‌شود.',
        logikEn:
            'Vertical lines (present participle) in the adverb circle: it says how something is done.',
        satzDe: 'Sie geht **singend** nach Hause.',
        satzFa: 'او آوازخوان به خانه می‌رود.',
        satzEn: 'She goes home singing.',
      ),
      GrammatikonEintrag(
        id: 'partizip2_adverb',
        wort: 'verletzt',
        endung: 't',
        name: 'Partizip II als Adverb',
        symbol: GrammatikonDescriptor(
          shape: 'kreis',
          fuellung: 'streifen_diagonal',
          color: GrammatikonSpec.kontur,
        ),
        logikFa:
            'خط‌های مورب (Partizip II) در دایره‌ی قید: می‌گوید در چه حالتی.',
        logikEn:
            'Diagonal lines (past participle) in the adverb circle: it says in what state.',
        satzDe: 'Er liegt **verletzt** am Boden.',
        satzFa: 'او زخمی روی زمین افتاده است.',
        satzEn: 'He is lying injured on the ground.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'praeposition',
    titelDe: 'Präposition',
    titelFa: 'حرف اضافه',
    logikFa:
        'حرف اضافه یک کپسول است که Kasus را در خودش دارد: شکل داخلش می‌گوید بعد از آن چه حالتی می‌آید.',
    logikEn:
        'A preposition is a capsule that carries a case: the shape inside tells you which case follows.',
    eintraege: [
      GrammatikonEintrag(
        id: 'praep_akkusativ',
        wort: 'für',
        name: 'Mit Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          innen: 'raute',
        ),
        logikFa: 'لوزی داخل کپسول: بعد از آن همیشه Akkusativ می‌آید.',
        logikEn: 'A diamond in the capsule: the accusative always follows.',
        satzDe: 'Das ist **für** dich.',
        satzFa: 'این برای توست.',
        satzEn: 'This is for you.',
      ),
      GrammatikonEintrag(
        id: 'praep_dativ',
        wort: 'aus',
        name: 'Mit Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          innen: 'dreieck_links',
        ),
        logikFa: 'مثلث داخل کپسول: بعد از آن همیشه Dativ می‌آید.',
        logikEn: 'A triangle in the capsule: the dative always follows.',
        satzDe: 'Er kommt **aus** der Schule.',
        satzFa: 'او از مدرسه می‌آید.',
        satzEn: 'He is coming from school.',
      ),
      GrammatikonEintrag(
        id: 'praep_genitiv',
        wort: 'aufgrund',
        name: 'Mit Genitiv',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          innen: 'ellipse',
        ),
        logikFa: 'چشم داخل کپسول: بعد از آن Genitiv می‌آید.',
        logikEn: 'An eye in the capsule: the genitive follows.',
        satzDe: '**Aufgrund** des Wetters bleiben wir hier.',
        satzFa: 'به خاطر هوا همین‌جا می‌مانیم.',
        satzEn: 'Because of the weather we are staying here.',
      ),
      GrammatikonEintrag(
        id: 'praep_wechsel',
        wort: 'auf',
        name: 'Wechselpräposition',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
          innen: 'beide',
        ),
        logikFa:
            'دو جهت: برای حرکت (wohin?) Akkusativ می‌آید و برای جا (wo?) Dativ.',
        logikEn:
            'Two directions: the accusative for movement (wohin?) and the dative for position (wo?).',
        satzDe: 'Das Buch liegt **auf** dem Tisch.',
        satzFa: 'کتاب روی میز است.',
        satzEn: 'The book is on the table.',
      ),
      GrammatikonEintrag(
        id: 'praep_artikel_akkusativ',
        wort: 'aufs',
        endung: 's',
        name: 'Mit Artikel, Akkusativ',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          innen: 'raute',
        ),
        logikFa:
            'شکل رنگی است، چون آرتیکل داخل کلمه هست: auf + das می‌شود aufs.',
        logikEn:
            'The shape is coloured because the article is part of the word: auf + das becomes aufs.',
        satzDe: 'Wir fahren **aufs** Land.',
        satzFa: 'ما به روستا می‌رویم.',
        satzEn: 'We are going to the countryside.',
      ),
      GrammatikonEintrag(
        id: 'praep_artikel_dativ',
        wort: 'zum',
        endung: 'm',
        name: 'Mit Artikel, Dativ',
        symbol: GrammatikonDescriptor(
          shape: 'kapsel',
          fuellung: 'voll_rand',
          color: GrammatikonSpec.neutral,
          innen: 'dreieck_links',
        ),
        logikFa: 'مثلث رنگی: zu + dem می‌شود zum.',
        logikEn: 'Coloured triangle: zu + dem becomes zum.',
        satzDe: 'Ich gehe **zum** Fenster.',
        satzFa: 'من به طرف پنجره می‌روم.',
        satzEn: 'I am going to the window.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'konnektor',
    titelDe: 'Konnektor',
    titelFa: 'حرف ربط',
    logikFa:
        'خط، جمله است و فرورفتگی، جای کلمه‌ی ربط. جای فرورفتگی چیزی درباره‌ی جای فعل می‌گوید.',
    logikEn:
        'The line is the sentence and the dip is the connecting word. The position of the dip tells you something about the verb.',
    eintraege: [
      GrammatikonEintrag(
        id: 'konnektor_nebenordnend',
        wort: 'denn',
        name: 'Konjunktion',
        symbol: GrammatikonDescriptor(
          shape: 'linie_mitte',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa:
            'فرورفتگی وسط: دو جمله‌ی برابر را وصل می‌کند و جای فعل عوض نمی‌شود.',
        logikEn:
            'Dip in the middle: it links two equal sentences and the verb stays in its place.',
        satzDe: 'Ich bleibe hier, **denn** es regnet.',
        satzFa: 'من اینجا می‌مانم، چون باران می‌بارد.',
        satzEn: 'I am staying here because it is raining.',
      ),
      GrammatikonEintrag(
        id: 'konnektor_unterordnend',
        wort: 'weil',
        name: 'Subjunktion',
        symbol: GrammatikonDescriptor(
          shape: 'linie_ende',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'فرورفتگی آخر خط: فعل به آخر جمله می‌رود.',
        logikEn: 'Dip at the end: the verb goes to the end of the sentence.',
        satzDe: 'Ich bleibe hier, **weil** es regnet.',
        satzFa: 'من اینجا می‌مانم، چون باران می‌بارد.',
        satzEn: 'I am staying here because it is raining.',
      ),
      GrammatikonEintrag(
        id: 'konnektor_adverb',
        wort: 'deshalb',
        name: 'Konjunktionaladverb',
        symbol: GrammatikonDescriptor(
          shape: 'kreis_mit_linie',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa:
            'دایره یعنی قید، خط یعنی ربط: قیدی که دو جمله را وصل می‌کند. بعد از آن فوراً فعل می‌آید.',
        logikEn:
            'Circle for adverb, line for link: an adverb that connects two sentences. The verb comes right after it.',
        satzDe: 'Es regnet, **deshalb** bleibe ich hier.',
        satzFa: 'باران می‌بارد، برای همین اینجا می‌مانم.',
        satzEn: 'It is raining, so I am staying here.',
      ),
      GrammatikonEintrag(
        id: 'konnektor_zweiteilig',
        wort: 'weder … noch',
        name: 'Zweiteilig',
        symbol: GrammatikonDescriptor(
          shape: 'linie_doppel',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'دو فرورفتگی: این حرف ربط دو بخش دارد.',
        logikEn: 'Two dips: this connector has two parts.',
        satzDe: 'Er trinkt **weder** Tee **noch** Kaffee.',
        satzFa: 'او نه چای می‌نوشد و نه قهوه.',
        satzEn: 'He drinks neither tea nor coffee.',
      ),
    ],
  ),
  GrammatikonGruppe(
    id: 'weitere',
    titelDe: 'Partikel und Zahl',
    titelFa: 'Partikel و عدد',
    logikFa: 'این دو به هیچ‌کدام از گروه‌های بالا تعلق ندارند.',
    logikEn: 'These two do not belong to any of the groups above.',
    eintraege: [
      GrammatikonEintrag(
        id: 'partikel',
        wort: 'nicht',
        name: 'Partikel',
        symbol: GrammatikonDescriptor(
          shape: 'stern',
          fuellung: 'hohl',
          color: GrammatikonSpec.kontur,
        ),
        logikFa:
            'ستاره: کلمه‌ی کوچکی که هرگز تغییر نمی‌کند و فقط به جمله رنگ یا معنی اضافه می‌دهد.',
        logikEn:
            'Star: a small word that never changes and only adds a nuance or meaning to the sentence.',
        satzDe: 'Ich komme **nicht**.',
        satzFa: 'من نمی‌آیم.',
        satzEn: 'I am not coming.',
      ),
      GrammatikonEintrag(
        id: 'zahlwort',
        wort: 'drei',
        name: 'Zahlwort',
        symbol: GrammatikonDescriptor(
          shape: 'quadrat',
          fuellung: 'wuerfel',
          color: GrammatikonSpec.kontur,
        ),
        logikFa: 'تاس: عدد. سه نقطه برای همه‌ی عددها یکی است.',
        logikEn:
            'A dice: a number. The three dots are the same for all numbers.',
        satzDe: 'Ich habe **drei** Kinder.',
        satzFa: 'من سه بچه دارم.',
        satzEn: 'I have three children.',
      ),
    ],
  ),
];
