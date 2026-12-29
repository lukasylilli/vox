#!/usr/bin/env python3
# FILE: tool/sprechen_text.py
# PURPOSE: Textdatei(en) → assets/data/sprechen/<slug>.json und Zeile im
#          assets/data/sprechen_katalog.json (docs/zukunft/SPRECHEN.md).
#          Vorhandene slugs werden ersetzt, neue hinten angehängt.
#
#   python3 tool/sprechen_text.py text1.txt text2.txt …
#
#   @slug …            @de  Deutsch | فارسی | English
#   @niveau b2 c1      @teil Teil-id (grammatik_katalog.json)
#   @kapitel a01 a02   @schlagwoerter ids (grammatik_katalog.json)
#   @tags, @situation, @form   deutsche Wörter, mit Komma getrennt
#   @rollen Name A | Name B    @intro فارسی | English
#   # Abschnitt | فارسی | English
#   A|Deutscher Satz|فارسی|English        (B|… für die zweite Person)
import json, os, sys

DATEN = os.path.join(os.path.dirname(__file__), '..', 'assets', 'data')
LISTEN = ('niveau', 'kapitel', 'schlagwoerter')
KOMMA = ('tags', 'situation', 'form')


def lesen(pfad):
    kopf, abschnitte = {}, []
    for nr, zeile in enumerate(open(pfad, encoding='utf-8'), 1):
        z = zeile.strip()
        if not z:
            continue
        if z[0] == '@':
            name, _, wert = z[1:].partition(' ')
            kopf[name] = wert.strip()
        elif z[0] == '#':
            de, fa, en = (t.strip() for t in z[1:].split('|'))
            abschnitte.append({'de': de, 'fa': fa, 'en': en, 'zeilen': []})
        else:
            teile = [t.strip() for t in z.split('|')]
            if len(teile) != 4 or teile[0] not in 'AB' or not all(teile):
                sys.exit(f'{pfad}:{nr}: {z}')
            abschnitte[-1]['zeilen'].append(
                dict(zip(('wer', 'de', 'fa', 'en'), [teile[0].lower(), *teile[1:]])))
    de, fa, en = (t.strip() for t in kopf['de'].split('|'))
    ifa, ien = (t.strip() for t in kopf['intro'].split('|'))
    a, b = (t.strip() for t in kopf['rollen'].split('|'))
    eintrag = {'slug': kopf['slug'], 'de': de, 'fa': fa, 'en': en,
               'niveaus': kopf['niveau'].split(), 'teil': kopf['teil'],
               'kapitel': kopf['kapitel'].split(),
               'schlagwoerter': kopf.get('schlagwoerter', '').split()}
    for k, ziel in (('situation', 'situationen'), ('form', 'formen'), ('tags', 'tags')):
        eintrag[ziel] = [t.strip() for t in kopf.get(k, '').split(',') if t.strip()]
    text = {'slug': kopf['slug'], 'rollen': {'a': a, 'b': b},
            'einleitung': {'fa': ifa, 'en': ien}, 'abschnitte': abschnitte}
    return eintrag, text


def schreiben(pfad, daten):
    with open(pfad, 'w', encoding='utf-8') as f:
        json.dump(daten, f, ensure_ascii=False, indent=1)
        f.write('\n')


def main():
    kpfad = os.path.join(DATEN, 'sprechen_katalog.json')
    katalog = json.load(open(kpfad, encoding='utf-8'))
    for p in sys.argv[1:]:
        eintrag, text = lesen(p)
        i = next((i for i, t in enumerate(katalog['texte'])
                  if t['slug'] == eintrag['slug']), None)
        if i is None:
            katalog['texte'].append(eintrag)
        else:
            katalog['texte'][i] = eintrag
        schreiben(os.path.join(DATEN, 'sprechen', eintrag['slug'] + '.json'), text)
        print(eintrag['slug'], sum(len(a['zeilen']) for a in text['abschnitte']))
    schreiben(kpfad, katalog)


if __name__ == '__main__':
    main()
