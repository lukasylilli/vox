// FILE: lib/core/constants/kasus_namen.dart
// PURPOSE: EINZIGE Quelle für die Namen der Fälle in der App (Lukas
//          2026-12-30): überall steht derselbe Name, ausgeschrieben, ohne
//          Abkürzung und ohne Zusatz — «Akkusativ», nie «Akk», «اکوزاتیو»
//          oder «Akkusativ (!)». Zwei Akkusative heißen «Doppelakkusativ».
//          Rein (kein Flutter). Wächter: test/kasus_namen_test.dart.

const kasusNamen = {
  'nominativ': 'Nominativ',
  'akkusativ': 'Akkusativ',
  'dativ': 'Dativ',
  'genitiv': 'Genitiv',
};

/// Kasus-Typ eines Verbs (`kasus_karte.typ` der Wortkarte und `case_type`
/// des Decks «Dativ und Akkusativ Verben») ⇒ Name.
const kasusTypNamen = {
  'dativ': 'Dativ',
  'akkusativ': 'Akkusativ',
  'dativ_akkusativ': 'Dativ + Akkusativ',
  'doppelakkusativ': 'Doppelakkusativ',
  'dativ_only': 'Dativ',
  'akkusativ_only_confusable': 'Akkusativ',
};

/// Grammatik-Notiz eines gespeicherten Worts, wie sie angezeigt wird.
/// Früher wurden Schlüssel roh gespeichert («akkusativ_only_confusable»,
/// «auf + akkusativ», «auf + Akk»); die Zeilen auf den Geräten der Nutzer
/// bleiben unverändert, nur die Anzeige bekommt den richtigen Namen.
String? grammatikNotizText(String? notiz) {
  final n = notiz?.trim() ?? '';
  if (n.isEmpty) return null;
  final typ = kasusTypNamen[n] ?? _satzbau[n];
  if (typ != null) return typ;
  return n.replaceAllMapped(
    RegExp(r'\+ ?(nominativ|akkusativ|dativ|genitiv|Akk|Dat|Gen|Nom)\b\.?'),
    (m) => '+ ${kasusNamen[m[1]] ?? _kurz[m[1]]}',
  );
}

const _kurz = {
  'Nom': 'Nominativ',
  'Akk': 'Akkusativ',
  'Dat': 'Dativ',
  'Gen': 'Genitiv',
};

/// `connector_type` des Decks Konnektoren (ebenfalls roh gespeichert).
const _satzbau = {
  'nullposition': 'Nullposition',
  'nebensatz': 'Nebensatz',
  'adverbial': 'Adverbial',
  'doppelkonnektor': 'Doppelkonnektor',
  'praeposition': 'Präposition',
  'relativsatz': 'Relativsatz',
};
