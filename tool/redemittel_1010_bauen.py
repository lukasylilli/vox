#!/usr/bin/env python3
"""Deck 1010 Redemittel: baut aus einer Runden-Datei die Karten (UEBUNGEN «۴ث»).

  python3 tool/redemittel_1010_bauen.py <Runde> /tmp/batch.json
  source tool/dart_umgebung.sh
  bash tool/wort_runde.sh --teil daten /tmp/batch.json --update
  python3 tool/redemittel_1010_bauen.py <Runde> --deck     (Feld karte + Korrekturen im Deck)

Runden-Datei: tool/daten/redemittel_1010/runde_<n>.txt
  @Zeile|Struktur|Wörter für bestandteile|wort (leer = Deck)|fa (leer = Deck)
  Satz A2;;fa;;en
  Satz B2;;fa;;en
Struktur: Kürzel aus STRUKTUR oder «M:<Text>». Markierung in den Sätzen (für
die Übungen, Stufe «ب»): {fester Teil} · ~finit:Infinitiv~ · _Artikel_.
Der Deck-Satz kommt wörtlich nach weitere_beispiele (Prompt-Regel 24).
Tabellen (Links, Lautschrift, gemeinsame Karten): tabellen.json daneben.
Eine frühere Runde NIE allein neu importieren: ihre Karten verlieren sonst, was
spätere Runden als gemeinsame Karte ergänzt haben ⇒ alle Runden danach auch.
Deck Goethe B2: überall `--fuer goethe_b2` (redemittel_deck.py).
Das Werkzeug rät nicht: unbekannte Lautschrift oder id ⇒ Abbruch.
"""
import collections, glob, json, os, re, sys

from redemittel_deck import deck_waehlen

B = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '')
CFG = deck_waehlen()
DATEN = B + f"tool/daten/{CFG['schluessel']}/"
DECK = B + f"assets/data/{CFG['schluessel']}.json"
STRUKTUR = {'D': 'dass + Nebensatz (Verb am Ende)',
 'W': 'weil + Nebensatz (Verb am Ende)',
 'Da': 'da + Nebensatz (Verb am Ende)',
 'We': 'wenn + Nebensatz (Verb am Ende)',
 'O': 'ob + Nebensatz (Verb am Ende)',
 'I': 'konjugiertes Verb, dann Subjekt (Inversion)',
 'N': 'Nomen im Nominativ',
 'N2': 'Artikel und Nomen im Nominativ (mit Adjektiv)',
 'A': 'Nomen im Akkusativ',
 'DAT': 'Nomen im Dativ',
 'G': 'nichts — der Satz ist vollständig',
 'H': 'konjugiertes Verb, dann Subjekt (Inversion) — in beiden Teilen',
 'H0': 'Hauptsatz: Subjekt, dann Verb (Position 2)',
 'P': 'nach dem Doppelpunkt: Hauptsatz',
 'If': 'Infinitiv am Ende',
 'Z': 'Infinitiv mit zu (am Ende)',
 'L': 'nach dem Doppelpunkt: Nomen oder Hauptsatz',
 'De': 'denn + Hauptsatz (Verb an Position 2)',
 'De2': 'denn + Hauptsatz (Verb an Position 2) oder da + Nebensatz (Verb am Ende)'}
THEMA = {'praesentation': 'Vortrag',
 'diskussion': 'Diskussion',
 'essay': 'Schreiben',
 'general': 'Alltag',
 'vortrag': 'Vortrag',
 'brief_formell': 'Formeller Brief',
 'grafik': 'Grafikbeschreibung',
 'telefon': 'Telefon',
 'bewerbung': 'Bewerbung',
 'email': 'E-Mail',
 'travel': 'Reise'}
REGISTER = {'neutral': 'neutral', 'formal': 'formell', 'colloquial': 'umgangssprachlich'}


def lies(p):
    with open(p, encoding='utf-8') as f:
        return json.load(f)


def pfad(i):
    return f"{B}assets/vocab/{i.split('_')[0]}/{i}.json"


def ausdruck_id(wort):
    """Wie vokabId('ausdruck', …) — der Import prüft es noch einmal."""
    s = re.sub(r'^(der|die|das) ', '', wort, flags=re.I).lower()
    for a, b in (('ä', 'ae'), ('ö', 'oe'), ('ü', 'ue'), ('ß', 'ss')):
        s = s.replace(a, b)
    return 'ausdruck_' + re.sub(r'[^a-z0-9]+', '_', s).strip('_')


def woerter(s):
    return re.findall(r"[A-Za-zÄÖÜäöüß\-']+", re.sub(r'\bXY?\b', '', s))


def punkte(s):
    return re.sub(r'\.{2,}', '...', s).strip()


def rein(s):
    return re.sub(r'[{}_]', '', re.sub(r'~([^:~]+):[^~]+~', r'\1', s))


def runde_lesen(n):
    zeilen, z = [], None
    with open(f'{DATEN}runde_{n}.txt', encoding='utf-8') as f:
        for l in f:
            l = l.rstrip('\n')
            if not l or l[0] == '#':
                continue
            if l[0] == '@':
                nr, typ, w, wort, fa = l[1:].split('|')
                z = {'id': int(nr), 'typ': typ, 'w': w.split(','), 'wort': wort, 'fa': fa, 's': []}
                zeilen.append(z)
            else:
                de, fa, en = l.split(';;')
                if '{' not in de or de.count('{') != de.count('}') or de.count('_') % 2 or de.count('~') % 2:
                    sys.exit(f"Markierung falsch in Zeile {z['id']}: {de}")
                z['s'].append((de, fa, en))
    for z in zeilen:
        if len(z['s']) != 2:
            sys.exit(f"Zeile {z['id']}: genau zwei Sätze nötig")
    return zeilen


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    runde, ziel = sys.argv[1:]
    zeilen, T = runde_lesen(runde), lies(DATEN + 'tabellen.json')
    for s in CFG['tabellen'][:-1]:  # Links und Lautschrift früherer Decks gelten weiter
        frueher = lies(f'{B}tool/daten/{s}/tabellen.json')
        for feld in ('links', 'ipa'):
            T[feld] = {**frueher[feld], **T[feld]}
    deck = {r['id']: r for r in lies(DECK)}
    zahl = lambda d: {int(k): v for k, v in d.items()}
    zusammen, gemeinsam = zahl(T['zusammen']), zahl(T['gemeinsam'])
    sprich, en_neu, anm = zahl(T['sprich']), zahl(T['en']), zahl(T['anmerkung'])
    ausnahme = {(a, b): c for a, b, c in T['links_zeile']}
    nummern = [i for z in zeilen for i in zusammen.get(z['id'], [z['id']])]
    von, bis = min(nummern + [1 if runde == '1' else 10**6]), max(nummern)
    while bis + 1 in gemeinsam:  # gemeinsame Zeilen am Ende der Runde
        bis += 1
    gem = {i: k for i, k in gemeinsam.items() if von <= i <= bis}
    wort_von = lambda z: z['wort'] or punkte(deck[z['id']]['phrase_de'])

    if ziel == '--deck':
        karte = dict(gem)
        for z in zeilen:
            for i in zusammen.get(z['id'], [z['id']]):
                karte[i] = ausdruck_id(wort_von(z))
        for i, k in karte.items():
            if not os.path.exists(pfad(k)):
                sys.exit(f'Karte fehlt: {k}')
            deck[i]['karte'] = k
        # Fehler im Deck korrigieren (Lukas 2026-12-23), alter Text bleibt in
        # alter_text — nichts geht verloren.
        # Leerzeichen nur um ... / : sind egal; «nochgerne», «Ordnung,dass» sind Fehler.
        ohne = lambda t: re.sub(r'\s*(\.{3}|/|:)\s*', r'\1', ' '.join(punkte(t).split()))
        neu = {i: dict(f) for i, f in zahl(T['deck_neu']).items() if von <= i <= bis}
        for i, k in karte.items():
            c, f = lies(pfad(k)), neu.setdefault(i, {})
            f.setdefault('structure_after', c['details']['struktur_danach'])
            if i not in gem:
                f.setdefault('phrase_de', c['wort'])
                f.setdefault('phrase_fa', c['uebersetzung']['fa'][0])
                f.setdefault('phrase_en', c['uebersetzung']['en'][0])
        zahl_neu = 0
        for i, f in neu.items():
            for feld, wert in f.items():
                if ohne(deck[i][feld]) == ohne(wert):
                    continue
                deck[i].setdefault('alter_text', {}).setdefault(feld, deck[i][feld])
                deck[i][feld] = wert
                zahl_neu += 1
        print(f'Deck-Felder korrigiert: {zahl_neu}')
        with open(DECK, 'w', encoding='utf-8') as f:
            f.write(json.dumps(list(deck.values()), ensure_ascii=False, indent=CFG['einzug']) + '\n')
        offen = [i for i in range(von, bis + 1) if 'karte' not in deck[i]]
        print(f'karte gesetzt: {len(karte)} · in {von}–{bis} noch offen: {offen}')
        return

    # Lautschrift und Links aus den vorhandenen Karten.
    lp, link = collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter)
    for f in sorted(glob.glob(B + 'assets/vocab/ausdruck/*.json')):
        k = lies(f)
        a, b = woerter(k['wort']), re.sub(r'[/…,.()?!:|]', ' ', k['ipa'] or '').split()
        if len(a) == len(b):
            for x, y in zip(a, b):
                lp[x.lower()][y] += 1
        if k['details']['typ'] == 'redemittel':
            for t in k['details']['bestandteile']:
                link[t['wort']][t['id_ref']] += 1
    einzeln = {}
    for f in sorted(glob.glob(B + 'assets/vocab/*/*.json')):
        if '/ausdruck/' in f or '/zusammenfassung/' in f:
            continue
        k = lies(f)
        if k.get('ipa') and ' ' not in k['ipa']:
            einzeln.setdefault(re.sub(r'^(der|die|das|sich) ', '', k['wort']).lower(), k['ipa'])

    ohne_ipa, ohne_karte = set(), set()

    def lautschrift(z, wort):
        s = sprich.get(z['id']) or re.sub(r'(\S+?)(/[^\s/,]+)+', r'\1',
                                          re.sub(r'\([^)]*\)', '', re.sub(r'\s+/\s+', '/', wort)))
        o = []
        for t in (x.lower() for x in woerter(s)):
            v = T['ipa'].get(t) or (lp[t].most_common(1)[0][0] if t in lp else einzeln.get(t))
            if not v:
                ohne_ipa.add(t)
            o.append(v or '?')
        return ' '.join(o)

    def teile(z):
        o = []
        for w in z['w']:
            if (z['id'], w) in ausnahme:
                i = ausnahme[(z['id'], w)]
            else:
                i = T['links'].get(w) or (link[w].most_common(1)[0][0] if w in link else None)
                if not i:
                    ohne_karte.add(w)
            if not i:
                continue
            k = lies(pfad(i))
            t = {'wort': k['wort'], 'wortart': k['wortart']}
            if k.get('homograph'):
                t['homograph'] = k['homograph']
            o.append({**t, 'id_ref': i})
        return o

    def deck_satz(i):
        r = {**deck[i], **zahl(T['deck_neu']).get(i, {})}
        return {'satz': r['example_de'], 'uebersetzung': {'fa': r['example_fa'], 'en': r['example_en']},
                'quelle': CFG['schluessel']}

    karten = []
    for z in zeilen:
        r, wort = deck[z['id']], wort_von(z)
        k = {'schema': '3.0', 'id': ausdruck_id(wort), 'wort': wort, 'wortart': 'ausdruck',
             'uebersetzung': {'fa': [(z['fa'] or punkte(r['phrase_fa'])).replace(', ', '، ')],
                              'en': [en_neu.get(z['id']) or punkte(r['phrase_en'])]},
             'niveau': r['cefr_level'], 'themen': ['Redemittel', THEMA[r['topic']]],
             'ipa': lautschrift(z, wort), 'anmerkung': None, 'berufe': [], 'anstoessig': None,
             'zeitlich': None, 'ersatz': None,
             'beispiele': [{'niveau': n, 'satz': rein(s[0]), 'uebersetzung': {'fa': s[1], 'en': s[2]}}
                           for n, s in zip(('A2', 'B2'), z['s'])]}
        wb = [deck_satz(i) for i in zusammen.get(z['id'], [z['id']]) if i not in T['satz_falsch']]
        if wb:
            k['weitere_beispiele'] = wb
        k.update({'synonyme': [], 'antonyme': [], 'komposita': [], 'etymologie': None,
                  'details': {'typ': 'redemittel', 'bestandteile': teile(z), 'praeposition': None,
                              'verb_synonym': None, 'woertlich': None, 'funktion': r['section_title_de'],
                              'struktur_danach': z['typ'][2:] if z['typ'].startswith('M:') else STRUKTUR[z['typ']],
                              'register': REGISTER[r['register']]},
                  'wortnetz': None, 'box': 1, 'nextReviewDate': None})
        karten.append(k)
    if ohne_ipa:
        sys.exit(f'Lautschrift fehlt (tabellen.json → ipa): {sorted(ohne_ipa)}')

    # Gemeinsame Karten: nur ergänzen, nie ändern.
    neu = {}
    for i, c in gem.items():
        k = neu.get(c) or lies(pfad(c))
        if i in anm and not k.get('anmerkung'):
            k['anmerkung'] = anm[i]
        if 'Redemittel' not in k['themen']:
            k['themen'] = k['themen'] + ['Redemittel']
        wb, s = k.pop('weitere_beispiele', []), deck_satz(i)
        if s['satz'] not in [x['satz'] for x in wb + k['beispiele']]:
            wb.append(s)
        neu[c] = {}
        for a, v in k.items():
            neu[c][a] = v
            if a == 'beispiele' and wb:
                neu[c]['weitere_beispiele'] = wb
    with open(ziel, 'w', encoding='utf-8') as f:
        json.dump(karten + list(neu.values()), f, ensure_ascii=False)
    print(f'neu: {len(karten)} · gemeinsam: {len(neu)} · Wörter ohne Karte (Stufe «ج»): {sorted(ohne_karte)}')


main()
