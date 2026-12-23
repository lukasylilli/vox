#!/usr/bin/env python3
"""Deck 1010 Redemittel (UEBUNGEN «۴ث», Stufe «الف») — Satzkarten und Buch.

Für jede Karte mit Fortsetzung oder Lücke (`struktur_danach` ≠ «nichts …») eine
Satzkarte `zusammenfassung_<wendung>_1010_1`: vorne die Übersetzung, hinten der
Beispielsatz des Decks (assets/data/redemittel_1010.json — einzige Quelle).
Hat die Karte schon eine Satzkarte aus ÖSD B2/C1, gilt diese (eine Karte, viele
Bücher). Teilen sich zwei Deck-Zeilen eine Karte, gilt die erste.

Aufruf (nach redemittel_1010_bauen.py … --deck):
  python3 tool/redemittel_1010_saetze.py /tmp/saetze.json
  bash tool/wort_runde.sh --teil daten /tmp/saetze.json --update
  python3 tool/redemittel_1010_saetze.py --buch      # Buch redemittel_1010
"""
import glob
import json
import os
import sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))


def lies(pfad):
    with open(pfad, encoding='utf-8') as f:
        return json.load(f)


deck = lies('assets/data/redemittel_1010.json')
fremd = {}
for f in sorted(glob.glob('assets/vocab/zusammenfassung/*_oesd_[bc][12]_*.json')):
    z = lies(f)
    fremd.setdefault(z['details']['karten'][0], []).append(z['id'])

buch, neu, gesehen = [], [], set()
for r in deck:
    kid = r.get('karte')
    if not kid:
        sys.exit(f"Zeile {r['id']} hat keine Karte")
    if kid in gesehen:
        continue
    gesehen.add(kid)
    k = lies(f'assets/vocab/ausdruck/{kid}.json')
    buch.append(kid)
    if k['details']['struktur_danach'].startswith('nichts'):
        continue
    if kid in fremd:
        buch += fremd[kid]
        continue
    zid = f"zusammenfassung_{kid.removeprefix('ausdruck_')}_1010_1"
    buch.append(zid)
    neu.append({
        'schema': '3.0', 'id': zid, 'wort': k['wort'],
        'wortart': 'zusammenfassung',
        'uebersetzung': {'fa': [r['example_fa']], 'en': [r['example_en']]},
        'niveau': k['niveau'],
        'details': {'deck': 'redemittel_1010', 'karten': [kid],
                    'satz': r['example_de']},
    })

if sys.argv[1:] == ['--buch']:
    pfad = 'assets/buecher/buecher.json'
    d = lies(pfad)
    alt = next((b for b in d['buecher'] if b['id'] == 'redemittel_1010'), None)
    if alt is None:
        alt = {'id': 'redemittel_1010', 'name': '1010 Redemittel',
               'alt_buch': None}
        d['buecher'].append(alt)
    alt['karten'] = buch
    with open(pfad, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
        f.write('\n')
    print('Buch:', len(buch), 'Karten')
else:
    with open(sys.argv[1], 'w', encoding='utf-8') as f:
        json.dump(neu, f, ensure_ascii=False, indent=1)
    print('Satzkarten:', len(neu), '· Buch:', len(buch))
