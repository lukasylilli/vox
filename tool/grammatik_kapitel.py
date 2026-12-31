#!/usr/bin/env python3
"""Übungen eines Kapitels (GRAMMATIK_GERUEST.md, Stufe 4) aus einer kurzen
Textdatei in assets/data/grammatik/*.json eintragen.

    python3 tool/grammatik_kapitel.py <datei.txt> [...]   einmal eintragen
    python3 tool/grammatik_kapitel.py --zahl a01 a02      Fragen je Kapitel

Die JSON-Dateien bleiben die einzige Quelle; die Textdatei ist nur der Weg
hinein und kommt nicht ins Repo. Eine Zeile = eine Übung, Felder mit « | »:

    @lektion slug                     alles danach gehört zu dieser Lektion
    @auftrag k | de | fa | en         Arbeitsauftrag k
    @regel k | de | fa | en           Erklärung nach der Antwort
    @bild code                        Zeichnung (BILDER.md) für die nächste Übung
    F auftrag | regel | Satz mit ___ (Hinweis) | Lösung | falsch;falsch | fa | en | Symbol
    S regel | richtiger Satz | falsch;falsch | fa | en | Symbol
    W regel | Satz | fa | en | Symbol                   Wörter ordnen
    T regel | Ausgang | de ~ fa ~ en (Anweisung) | Lösung | fa | en | Symbol
    Q auftrag | regel | richtig;falsch;falsch | Satz | fa | en | Symbol
    A auftrag | regel | richtig;falsch;falsch            Wort wählen, ohne Satz
    P auftrag | regel | links=rechts ; links=rechts      Zuordnen

Symbol: `v.w` (gilt für die Lösung) oder `steht … auf=v.w.t`; darf fehlen.
Nach der Antwort steht die Regel und der ganze Satz mit Übersetzung; ein
Hinweis in runden Klammern gehört nur zur Aufgabe, nicht zum gelösten Satz.
"""
import glob
import json
import re
import sys
import zlib

ORDNER = 'assets/data/grammatik/'


def lies(f):
    return json.load(open(f, encoding='utf-8'))


def schreib(f, d):
    alt = open(f, encoding='utf-8').read()
    z = alt.split('\n')[1]
    einzug = len(z) - len(z.lstrip())
    neu = json.dumps(d, ensure_ascii=False, indent=einzug)
    open(f, 'w', encoding='utf-8').write(neu + ('\n' if alt.endswith('\n') else ''))


def alle():
    return {f: lies(f) for f in sorted(glob.glob(ORDNER + '*.json'))}


def fragen(e):
    """Eine Zuordnung zählt je Paar, alles andere als eine Frage."""
    return len(e['payload']['pairs']) if e['type'] == 'matching' else 1


def zahl(kapitel):
    k = lies('assets/data/grammatik_katalog.json')
    je = {}
    for d in alle().values():
        for e in d['exercises']:
            je[e['lessonSlug']] = je.get(e['lessonSlug'], 0) + fragen(e)
    for c in kapitel:
        ls = {e['slug']: je.get(e['slug'], 0)
              for e in k['eintraege'] if e.get('kapitel') == c}
        print(c, sum(ls.values()), ls)


def mische(woerter, satz):
    w = sorted(woerter, key=lambda x: zlib.crc32((satz + x).encode()))
    return w if w != woerter else w[1:] + w[:1]


def ohne_hinweis(satz):
    return re.sub(r'\s*\([^()]*\)', '', satz)


def symbole(feld, loesung):
    if not feld:
        return None
    return [s if '=' in s else f'{loesung}={s}' for s in feld.split(' ; ')]


def baue(datei):
    dateien = alle()
    wo = {l['slug']: (f, l) for f, d in dateien.items() for l in d['lessons']}
    auftrag, regel, slug, neu, n = {}, {}, None, 0, 0
    bild = None
    for nr, z in enumerate(open(datei, encoding='utf-8'), 1):
        z = z.strip()
        if not z or z.startswith('#'):
            continue
        art, rest = z.split(' ', 1)
        t = [x.strip() for x in rest.removesuffix(' |').split(' | ')]
        ort = f'{datei}:{nr}'
        if art == '@lektion':
            slug = t[0]
            assert slug in wo, f'{ort}: {slug}'
            vorhanden = {e['id'] for e in dateien[wo[slug][0]]['exercises']}
            n = 0
            continue
        if art in ('@auftrag', '@regel'):
            assert len(t) == 4, ort
            (auftrag if art == '@auftrag' else regel)[t[0]] = t[1:]
            continue
        if art == '@bild':
            bild = t[0]
            continue
        n += 1
        while f'ex-{slug}-k{n}' in vorhanden:
            n += 1
        t += [''] * 8

        def bau(typ, a, r, payload, satz=None, fa='', en='', sym=None):
            assert (satz is None) or (fa and en), f'{ort}: Übersetzung fehlt'
            de, rfa, ren = regel[r]
            e = {'id': f'ex-{slug}-k{n}', 'lessonSlug': slug, 'type': typ,
                 'promptDE': a[0], 'promptFA': a[1], 'promptEN': a[2],
                 'payload': {'type': typ, **payload},
                 'explanationAfterAnswerDE': de,
                 'erklaerung': [{'fa': rfa, 'en': ren}]}
            if satz:
                e['erklaerung'].append({'de': satz, 'fa': fa, 'en': en})
            if sym:
                e['symbole'] = sym
            return e

        if art == 'F':
            a, r, satz, loes, falsch, fa, en, sy = t[:8]
            assert satz.count('___') == 1, f'{ort}: Lücke'
            alt = falsch.split(';')
            assert loes not in alt and len(set(alt)) == len(alt), ort
            assert not re.search(rf'(?<!\w){re.escape(loes)}(?!\w)',
                                 satz.replace('___', ' ')), f'{ort}: verraten'
            e = bau('fillBlank', auftrag[a], r,
                    {'sentenceWithBlank': satz, 'correctAnswer': loes,
                     'alternatives': alt},
                    ohne_hinweis(satz).replace('___', loes), fa, en, symbole(sy, loes))
        elif art in ('S', 'Q'):
            if art == 'S':
                r, richtig, falsch, fa, en, sy = t[:6]
                a = ('Welcher Satz ist richtig?', 'کدام جمله درست است؟',
                     'Which sentence is correct?')
                satz = richtig
            else:
                a, r, optionen, satz, fa, en, sy = t[:7]
                a = auftrag[a]
                a = (f'„{satz}“ {a[0]}', a[1], a[2])
                richtig, falsch = optionen.split(';', 1)
            opt = falsch.split(';')
            i = zlib.crc32(satz.encode()) % (len(opt) + 1)
            opt.insert(i, richtig)
            assert len(set(opt)) == len(opt), ort
            e = bau('multipleChoice', a, r, {'options': opt, 'correctIndex': i},
                    satz, fa, en, symbole(sy, richtig))
        elif art == 'W':
            r, satz, fa, en, sy = t[:5]
            w = re.sub(r'[.,!?]', '', satz).split()
            e = bau('wordOrder',
                    (f'Bilde einen Satz. Beginne mit: {w[0]}',
                     f'جمله را بچین. با این کلمه شروع کن: {w[0]}',
                     f'Put the words in order. Start with: {w[0]}'), r,
                    {'shuffledWords': mische(w, satz), 'correctSentence': satz},
                    satz, fa, en, symbole(sy, ''))
        elif art == 'T':
            r, quelle, anw, loes, fa, en, sy = t[:7]
            de, afa, aen = [x.strip() for x in anw.split(' ~ ')]
            assert 'کل جمله را بنویس' in afa, f'{ort}: Anweisung'
            e = bau('transform', ('Forme den Satz um.', 'جمله را تغییر بده.',
                                  'Rewrite the sentence.'), r,
                    {'sourceSentence': quelle, 'instructionDE': de,
                     'instructionFA': afa, 'instructionEN': aen,
                     'correctAnswer': loes}, loes, fa, en, symbole(sy, loes))
        elif art == 'A':
            a, r, optionen = t[:3]
            opt = optionen.split(';')
            richtig = opt.pop(0)
            i = zlib.crc32(optionen.encode()) % (len(opt) + 1)
            opt.insert(i, richtig)
            e = bau('multipleChoice', auftrag[a], r,
                    {'options': opt, 'correctIndex': i})
        elif art == 'P':
            a, r, paare = t[:3]
            p = [x.strip().split('=') for x in paare.split(' ; ')]
            assert all(len(x) == 2 for x in p), ort
            e = bau('matching', auftrag[a], r,
                    {'pairs': [{'left': x, 'right': y} for x, y in p]})
        else:
            raise SystemExit(f'{ort}: unbekannt {art}')
        if bild:
            e['bild'] = bild
            bild = None
        f, l = wo[slug]
        dateien[f]['exercises'].append(e)
        l['exerciseSlugs'].append(e['id'])
        neu += 1
    for f, d in dateien.items():
        schreib(f, d)
    print(datei, neu, 'neue Übungen')


if __name__ == '__main__':
    if sys.argv[1] == '--zahl':
        zahl(sys.argv[2:])
    else:
        for x in sys.argv[1:]:
            baue(x)
