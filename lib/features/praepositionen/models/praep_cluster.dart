// FILE: lib/features/praepositionen/models/praep_cluster.dart
import 'package:flutter/foundation.dart';
import '../../vokabular/data/vokab_schema.dart';

@immutable
class PraepMember {
  const PraepMember({
    required this.lemma,
    required this.wordClass,
    required this.preposition,
    required this.grammaticalCase,
    required this.note,
  });

  factory PraepMember.fromJson(Map<String, dynamic> j) => PraepMember(
        lemma          : j['lemma']       as String,
        wordClass      : j['word_class']  as String,
        preposition    : j['preposition'] as String,
        grammaticalCase: j['case']        as String,
        note           : (j['note'] as String?) ?? '',
      );

  final String lemma;
  final String wordClass;
  final String preposition;
  final String grammaticalCase;
  final String note;

  /// id der Wortkarte (R-2.2 / Wortschatz Schritt 4b, Lukas 2026-12-06):
  /// nur über [vokabId] — «sich …» ohne Pronomen, weil Karten das Verb ohne
  /// «sich» speichern. Ob es die Karte gibt, prüft der Aufrufer im Index
  /// (keine Karte ⇒ kein Link, nie ein kaputter).
  /// Mutterkarte Stufe 2 (Prinzip 9, Lukas 2026-12-06): id der eigenen
  /// Präpositionskarte («sich freuen auf» ⇒ verb_sich_freuen_auf).
  /// Ausnahme [praepKartenErsatz]: falsches Deck-Muster ⇒ die richtige Karte.
  String get praepKartenId {
    const wortart = {'verb': 'verb', 'adjective': 'adjektiv', 'noun': 'nomen'};
    final id = vokabId(
        wortart[wordClass] ?? wordClass, '${lemma.trim()} $preposition');
    return praepKartenErsatz[id] ?? id;
  }

  String get vokabKartenId {
    const wortart = {'verb': 'verb', 'adjective': 'adjektiv', 'noun': 'nomen'};
    final l = lemma.trim();
    return vokabId(wortart[wordClass] ?? wordClass,
        l.startsWith('sich ') ? l.substring(5).trim() : l);
  }
}

@immutable
class PraepExample {
  const PraepExample({
    required this.memberLemma,
    required this.memberPreposition,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory PraepExample.fromJson(Map<String, dynamic> j) => PraepExample(
        memberLemma       : j['member_lemma']        as String,
        memberPreposition : j['member_preposition']  as String,
        de                : j['de']                  as String,
        fa                : j['fa']                  as String,
        en                : j['en']                  as String,
      );

  final String memberLemma;
  final String memberPreposition;
  final String de, fa, en;
}

@immutable
class PraepCluster {
  const PraepCluster({
    required this.id,
    required this.clusterId,
    required this.meaningFa,
    required this.meaningEn,
    required this.cefrLevel,
    required this.topic,
    required this.members,
    required this.examples,
    required this.confusableWith,
  });

  factory PraepCluster.fromJson(Map<String, dynamic> j) => PraepCluster(
        id          : j['id']          as int,
        clusterId   : j['cluster_id']  as String,
        meaningFa   : j['meaning_fa']  as String,
        meaningEn   : j['meaning_en']  as String,
        cefrLevel   : j['cefr_level']  as String,
        topic       : j['topic']       as String,
        members     : (j['members'] as List)
            .map((m) => PraepMember.fromJson(m as Map<String, dynamic>))
            .toList(),
        examples    : (j['examples'] as List)
            .map((e) => PraepExample.fromJson(e as Map<String, dynamic>))
            .toList(),
        confusableWith: (j['confusable_with'] as List).cast<int>(),
      );

  final int              id;
  final String           clusterId;
  final String           meaningFa;
  final String           meaningEn;
  final String           cefrLevel;
  final String           topic;
  final List<PraepMember>  members;
  final List<PraepExample> examples;
  final List<int>          confusableWith;

  // All unique prepositions in this cluster
  List<String> get prepositions =>
      members.map((m) => m.preposition).toSet().toList();

  /// R-2.1 (2026-09-22): die Form für die Liste — Lemma **mit** Präposition,
  /// z. B. «abhängen · abhängig · die Abhängigkeit von».
  ///
  /// · Alle Glieder mit derselben Präposition ⇒ Präposition **einmal** am Ende.
  /// · Sonst trägt jedes Glied seine eigene: «arbeiten an · arbeiten bei ·
  ///   die Arbeit an» — nie eine Präposition, die nicht zu ihrem Wort gehört.
  /// · Ein Paar (Lemma, Präposition) erscheint nur einmal; Reihenfolge wie in
  ///   den Daten. Nichts wird erraten oder umgestellt.
  String get vollform {
    final gesehen = <String>{};
    final glieder = <PraepMember>[];
    for (final m in members) {
      if (gesehen.add('${m.lemma}\u0000${m.preposition}')) glieder.add(m);
    }
    if (glieder.isEmpty) return '';
    final praepositionen = glieder.map((m) => m.preposition).toSet();
    if (praepositionen.length == 1) {
      return '${glieder.map((m) => m.lemma).join(' · ')} '
          '${praepositionen.single}';
    }
    return glieder.map((m) => '${m.lemma} ${m.preposition}').join(' · ');
  }
}

/// Deck-Zeilen, deren Muster falsch ist (Regel 3: nie ein falsches Muster
/// auf eine Karte) ⇒ die Zeile zeigt die richtige Karte.
/// «sich erfreuen von» gibt es nicht; richtig ist «sich + Gen erfreuen».
const praepKartenErsatz = {'verb_sich_erfreuen_von': 'verb_erfreuen_3'};
