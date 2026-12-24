#!/usr/bin/env python3
"""Deck 1010 Redemittel — baut assets/data/redemittel_1010_grammar.json.

Das Deck hat kein Skript von Lukas; den Text schreibt Claude (Lukas,
2026-12-23). Quelle des Textes: tool/daten/redemittel_1010/grammatik_1.txt und
grammatik_2.txt. Die JSON-Datei nie von Hand ändern, sondern:

    python3 tool/redemittel_1010_grammatik.py            # schreiben
    python3 tool/redemittel_1010_grammatik.py --pruefen  # nur vergleichen

Format der Textdateien:
    === section_id | Niveau | Deck-Abschnitte (section_id im Deck, Leerzeichen)
    fa: / en:        Titel (die Nummer setzt das Werkzeug)
    --fa / --en      Erklärung; {n:dass_satz} = Zahl der Redemittel mit diesem
                     grammar_pattern, {r:formal} = Zahl mit diesem register
    --bsp            «@ 1 2 3» = Redemittel mit diesen ids, Wortlaut immer aus
                     dem Deck; «* de | fa | en» = neues Beispiel (\\n = Zeile)
    *** section_id   «آموزش ویژه» mit !fa/!en (Hinweis), ?fa/?en (Titel des
                     Quiz) und «? Satz | Hinweis fa | Hinweis en | a // b // c
                     | Antwort | Erklärung fa | Erklärung en»
Wächter: test/redemittel_1010_grammatik_test.dart
"""
import collections
import json
import pathlib
import re
import sys

WURZEL = pathlib.Path(__file__).resolve().parent.parent
QUELLEN = [WURZEL / 'tool/daten/redemittel_1010' / f'grammatik_{n}.txt'
           for n in (1, 2)]
DECK = WURZEL / 'assets/data/redemittel_1010.json'
ZIEL = WURZEL / 'assets/data/redemittel_1010_grammar.json'
FA = str.maketrans('0123456789', '۰۱۲۳۴۵۶۷۸۹')


# Kapitel (Ordner) der Seite: id, fa, en, Symbol, erster und letzter
# Abschnitt (Lukas 2026-12-24).
KAPITEL = [
    ('muster', 'الگوهای جمله و لحن',
     'Sentence patterns and tone', 'muster',
     'so_lernst_du', 'register'),
    ('meinung', 'نظر، دلیل و بحث',
     'Opinions, reasons and discussion', 'meinung',
     'meinung', 'diskussion_muster'),
    ('gespraech', 'گفت\u200cوگو: پیشنهاد، خواهش و واکنش',
     'Conversation: suggestions, requests and reactions', 'gespraech',
     'vorschlaege', 'beschwerde_muendlich'),
    ('schreiben', 'نوشتن و توصیف کردن',
     'Writing and describing', 'schreiben',
     'beschwerdebrief', 'bild'),
    ('vortrag', 'ارائه دادن',
     'Giving a talk', 'vortrag',
     'vortrag_einleiten', 'historisches'),
    ('situationen', 'سفر، داستان و تلفن',
     'Travel, stories and the phone', 'telefon',
     'event_reise', 'telefon'),
    ('grammatik', 'گرامر و برنامه',
     'Grammar and study plan', 'grammatik',
     'grammatik_kasus', 'lernplan'),
]


def fehler(text):
    sys.exit(f'FEHLER: {text}')


def bloecke(text):
    """[(art, kopf, zeilen)] — art 'sektion' oder 'spezial'."""
    aus = []
    for zeile in text.split('\n'):
        if zeile.startswith('=== '):
            aus.append(('sektion', zeile[4:], []))
        elif zeile.startswith('*** '):
            aus.append(('spezial', zeile[4:].strip(), []))
        elif aus:
            aus[-1][2].append(zeile)
        elif zeile.strip():
            fehler(f'Text vor dem ersten Abschnitt: {zeile}')
    return aus



def kapitel_bilden(sektionen):
    ids = [s['section_id'] for s in sektionen]
    aus = [dict(id=i, title_fa=fa, title_en=en, icon=symbol,
                sections=ids[ids.index(von):ids.index(bis) + 1])
           for i, fa, en, symbol, von, bis in KAPITEL]
    if [s for k in aus for s in k['sections']] != ids:
        fehler('KAPITEL deckt nicht jeden Abschnitt genau einmal ab')
    return aus


def bauen():
    deck = json.loads(DECK.read_text(encoding='utf-8'))
    nach_id = {z['id']: z for z in deck}
    muster = collections.Counter(z['grammar_pattern'] for z in deck)
    register = collections.Counter(z['register'] for z in deck)

    def zahlen(text, fa):
        def ersatz(m):
            quelle = muster if m[1] == 'n' else register
            if m[2] not in quelle:
                fehler(f'unbekannte Zahl {m[0]}')
            z = str(quelle[m[2]])
            return z.translate(FA) if fa else z
        return re.sub(r'\{([nr]):(\w+)\}', ersatz, text)

    def teile(zeile, anzahl):
        t = [x.strip().replace('\\n', '\n') for x in zeile.split(' | ')]
        if len(t) != anzahl or not all(t):
            fehler(f'{anzahl} Teile erwartet: {zeile[:90]}')
        return t

    sektionen, spezial = [], []
    for quelle in QUELLEN:
        for art, kopf, zeilen in bloecke(quelle.read_text(encoding='utf-8')):
            werte, bsp, quiz, modus = {}, [], [], None
            texte = {'fa': [], 'en': []}
            for z in zeilen:
                if z in ('--fa', '--en', '--bsp'):
                    modus = z[2:]
                elif m := re.match(r'([!?]?(?:fa|en)): (.+)', z):
                    werte[m[1]] = m[2].strip()
                elif z.startswith('? '):
                    de, hfa, hen, opt, antwort, fa, en = teile(z[2:], 7)
                    optionen = [o.strip() for o in opt.split('//')]
                    if optionen.count(antwort) != 1:
                        fehler(f'Antwort nicht genau einmal dabei: {de}')
                    quiz.append(dict(de=de, hinweis_fa=hfa, hinweis_en=hen,
                                     optionen=optionen, antwort=antwort,
                                     fa=fa, en=en))
                elif modus in texte:
                    texte[modus].append(z)
                elif modus == 'bsp' and z.startswith('@ '):
                    for nr in map(int, z[2:].split()):
                        d = nach_id[nr]
                        bsp.append(dict(de=d['phrase_de'], fa=d['phrase_fa'],
                                        en=d['phrase_en'], quelle='deck',
                                        deck_id=nr))
                elif modus == 'bsp' and z.startswith('* '):
                    de, fa, en = teile(z[2:], 3)
                    neu = dict(de=de, fa=fa, en=en)
                    if art == 'sektion':
                        neu['quelle'] = 'ergaenzt'
                    bsp.append(neu)
                elif z.strip():
                    fehler(f'{kopf}: Zeile nicht verstanden: {z}')
            text = {s: zahlen('\n'.join(texte[s]).strip(), s == 'fa')
                    for s in texte}
            if art == 'sektion':
                kennung, niveau, abschnitte = [t.strip()
                                               for t in kopf.split('|')]
                nr = len(sektionen) + 1
                sektionen.append(dict(
                    section_id=kennung, level=niveau,
                    title_fa=f'{str(nr).translate(FA)}. {werte["fa"]}',
                    title_en=f'{nr}. {werte["en"]}',
                    explanation_fa=text['fa'], explanation_en=text['en'],
                    deck_abschnitte=[int(a) for a in abschnitte.split()],
                    examples=bsp))
            else:
                spezial.append(dict(
                    section_id=kopf, title_fa=werte['fa'],
                    title_en=werte['en'], explanation_fa=text['fa'],
                    explanation_en=text['en'], examples=bsp,
                    important_note_fa=werte['!fa'],
                    important_note_en=werte['!en'],
                    quiz_titel_fa=werte['?fa'], quiz_titel_en=werte['?en'],
                    quiz=quiz))

    alle = {z['section_id'] for z in deck}
    da = [a for s in sektionen for a in s['deck_abschnitte']]
    if set(da) != alle or len(da) != len(set(da)):
        fehler(f'Deck-Abschnitte fehlen {sorted(alle - set(da))}, '
               f'unbekannt {sorted(set(da) - alle)}, doppelt '
               f'{[a for a, n in collections.Counter(da).items() if n > 1]}')
    for s in sektionen:
        for e in s['examples']:
            if 'deck_id' in e and s['deck_abschnitte'] and nach_id[
                    e['deck_id']]['section_id'] not in s['deck_abschnitte']:
                fehler(f"{s['section_id']}: Redemittel {e['deck_id']} "
                       'gehört in einen anderen Abschnitt')

    return dict(
        title_de='Redemittel: Grammatik und Gebrauch',
        title_fa='آموزش ردمیتل‌ها: گرامر و کاربرد',
        title_en='Redemittel: grammar and use',
        summary_fa='گرامر عمومی همه‌ی ردمیتل‌های دک ۱۰۱۰: الگوهای جمله، لحن، '
                   'همه‌ی موضوع‌ها با نکته‌های گرامری، نمونه‌متن‌ها و '
                   'گفت‌وگوها، اشتباه‌های رایج و برنامه‌ی یادگیری.',
        summary_en='General grammar for all phrases of the 1010 deck: sentence '
                   'patterns, tone, every topic with its grammar, sample texts '
                   'and conversations, common mistakes and a study plan.',
        spezial_lektionen=spezial,
        kapitel=kapitel_bilden(sektionen),
        sections=sektionen,
        uebungen_thema=dict(thema='redemittel_1010',
                            titel_fa='تمرین‌های Redemittel 1010',
                            titel_en='Redemittel 1010 exercises'),
        displayed_in=['grammatik_home', 'redemittel_1010_deck'],
        uebungen_lektionen=[],
        source_note='Von Claude geschrieben (Lukas, 2026-12-23: kein Skript für '
                    'dieses Deck). quelle=deck ⇒ Redemittel aus '
                    'redemittel_1010.json (deck_id), quelle=ergaenzt ⇒ neu. '
                    'Nicht von Hand ändern: '
                    'tool/redemittel_1010_grammatik.py.')


if __name__ == '__main__':
    neu = json.dumps(bauen(), ensure_ascii=False, indent=1) + '\n'
    if '--pruefen' in sys.argv:
        if not ZIEL.exists() or ZIEL.read_text(encoding='utf-8') != neu:
            fehler('JSON ist nicht aktuell — Werkzeug ohne --pruefen starten')
        print('aktuell')
    else:
        ZIEL.write_text(neu, encoding='utf-8')
        d = json.loads(neu)
        bsp = [e for s in d['sections'] for e in s['examples']]
        print(f"{len(d['sections'])} Abschnitte · "
              f"{sum('deck_id' in e for e in bsp)} Redemittel aus dem Deck · "
              f"{sum('deck_id' not in e for e in bsp)} neue Beispiele · "
              f"{len(d['spezial_lektionen'])} Spezial-Lektionen")
