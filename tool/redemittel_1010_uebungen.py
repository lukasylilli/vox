#!/usr/bin/env python3
"""Deck 1010 Redemittel (UEBUNGEN «۴ث», Stufe «ب») — Übungsdaten je Karte.

  python3 tool/redemittel_1010_uebungen.py            schreibt
      assets/data/redemittel_1010_uebungen.json (danach vokab_index.dart)
  python3 tool/redemittel_1010_uebungen.py --zeigen   Liste zum Durchlesen

Quellen: runde_<n>.txt (markierte Beispielsätze) · Satzkarten *_1010_1 ·
uebungen_abschnitte.txt (je Abschnitt: Gruppe, Sprechabsicht, Situation) ·
uebungen_hand.json (von Hand: `falsch`, `satz`, `ordnen_auch` … je Karte; hat
immer Vorrang). Karten mit Übungen aus ÖSD B2/C1 bleiben dort (eine Karte).
Aufbau der Felder: lib/features/leitner/data/redemittel_fragen.dart.
Das Werkzeug rät nicht: was es nicht sicher zerlegen kann, lässt es weg.
"""
import glob, hashlib, json, os, random, re, sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
DATEN = 'tool/daten/redemittel_1010/'
ZIEL = 'assets/data/redemittel_1010_uebungen.json'


def lies(p):
    with open(p, encoding='utf-8') as f:
        return json.load(f)


def karte(i):
    return lies(f"assets/vocab/{i.split('_')[0]}/{i}.json")


HAND = lies(DATEN + 'uebungen_hand.json') if os.path.exists(DATEN + 'uebungen_hand.json') else {}
KLEIN = r"[a-zäöüß]"
WORT = r"[A-Za-zÄÖÜäöüßéè\-]+"

# ---------- Wörterbuch aus den Karten: Verbform ⇒ Infinitiv, Genus ----------
FORM, GENUS, INFINITIV, PRAEFIX = {}, {}, set(), {}
for f in sorted(glob.glob('assets/vocab/verb/*.json')):
    k = lies(f)
    d = k['details']
    inf = re.sub(r'^sich ', '', (d.get('stammformen') or {}).get('infinitiv') or k['wort'])
    INFINITIV.add(inf)
    p = (d.get('praefix') or {}).get('praefix') if d.get('trennbar') else None
    if p:
        PRAEFIX[inf] = p
    for zeit in ('praesens', 'praeteritum', 'konjunktiv2'):
        for v in ((d.get('konjugation') or {}).get(zeit) or {}).values():
            v = re.sub(r'\b(mich|dich|sich|uns|euch|mir|dir)\b', '', v or '').split()
            if not v:
                continue
            ganz = v[-1] + v[0] if len(v) == 2 else v[0] if len(v) == 1 else None
            if ganz:
                FORM.setdefault(ganz, []).append((zeit, inf))
for v, i in (('ist', 'sein'), ('sind', 'sein'), ('war', 'sein'), ('waren', 'sein'), ('wäre', 'sein'), ('wären', 'sein'),
             ('hat', 'haben'), ('habe', 'haben'), ('haben', 'haben'), ('hatte', 'haben'), ('hatten', 'haben'),
             ('hätte', 'haben'), ('hätten', 'haben'), ('bin', 'sein'), ('bist', 'sein'), ('hast', 'haben'),
             ('wird', 'werden'), ('werden', 'werden'), ('wurde', 'werden'), ('wurden', 'werden'), ('würde', 'werden'),
             ('würden', 'werden'), ('würdest', 'werden'), ('wirst', 'werden'), ('sei', 'sein')):
    FORM[v] = [('fest', i)]
for f in sorted(glob.glob('assets/vocab/nomen/*.json')):
    k = lies(f)
    g = (k['details'] or {}).get('genus')
    w = re.sub(r'^(der|die|das) ', '', k['wort'])
    pl = re.sub(r'^die ', '', k['details'].get('plural') or '')
    if g in ('der', 'die', 'das') and ' ' not in w:
        GENUS.setdefault(w, set()).add(g if pl != w else g + '=')


# Formen, deren Verb noch keine Karte hat oder mehrdeutig ist.
FORM.update({v: [('praesens', i)] for v, i in (
    ('überwiegen', 'überwiegen'), ('verdient', 'verdienen'), ('kostet', 'kosten'), ('ausnutzt', 'ausnutzen'),
    ('einsteht', 'einstehen'), ('kennenlernt', 'kennenlernen'), ('losgeht', 'losgehen'), ('greift', 'greifen'),
    ('klingt', 'klingen'), ('betrifft', 'betreffen'), ('erwärmt', 'erwärmen'), ('verzögert', 'verzögern'),
    ('abstimmen', 'abstimmen'), ('aufteilen', 'aufteilen'), ('anmeldest', 'anmelden'), ('besuchst', 'besuchen'),
    ('berät', 'beraten'), ('nutzen', 'nutzen'), ('hilft', 'helfen'), ('dauert', 'dauern'), ('spielt', 'spielen'),
    ('gibt', 'geben'), ('funktioniert', 'funktionieren'), ('einkaufen', 'einkaufen'), ('bleibt', 'bleiben'))})
KEIN_VERB = {'ein', 'eine', 'einen', 'einem', 'meine', 'meinen', 'meinem', 'deine', 'deinen', 'seine', 'seinen', 'liebe',
             'weit', 'alle', 'mehr', 'zu', 'heute', 'laut', 'erst', 'zweitens'}


def lemma(form):
    if form.lower() in KEIN_VERB:
        return None
    k = FORM.get(form) or FORM.get(form[:1].lower() + form[1:])
    if not k:
        return None
    infs = []
    for _, i in k:
        if i not in infs:
            infs.append(i)
    return infs[0] if len(infs) == 1 or form in infs else None if len(infs) > 1 else infs[0]


# ---------- markierter Satz ----------
ART = 'der|die|das|den|dem|des|ein|eine|einen|einem|einer|eines'
PRAEP = {'an', 'am', 'ans', 'auf', 'aufs', 'aus', 'bei', 'beim', 'für', 'gegen', 'in', 'im', 'ins', 'mit', 'nach',
         'über', 'um', 'unter', 'von', 'vom', 'vor', 'zu', 'zum', 'zur', 'durch', 'zwischen', 'seit', 'laut'}
PRON = {'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'man', 'Sie', 'jeder', 'niemand', 'alle', 'jemand', 'alles',
        'nichts', 'beide', 'viele', 'keiner', 'etwas', 'wer', 'einige', 'manche', 'mich', 'mir', 'dir', 'dich', 'uns',
        'ihm', 'ihn', 'ihnen', 'Ihnen', 'sich', 'dort', 'hier', 'heute', 'morgen', 'gestern', 'dann'}


def rein(s):
    return re.sub(r'[{}_^]', '', re.sub(r'~([^:~]+):[^~]+~', r'\1', s))


def segmente(s):
    """[(fest?, Text mit Markierung)]"""
    out = []
    for t in re.split(r'(\{[^}]*\})', s):
        if t:
            out.append((t[0] == '{', t[1:-1] if t[0] == '{' else t))
    return out


def markiere(s):
    """Artikel und Präpositionen des festen Teils markieren."""
    s = re.sub(r'zu ~([^:~]+):\1~', r'~zu \1:\1~', s)
    # Nur echte Artikel: bei «meiner» wäre auch «der» richtig.
    s = re.sub(r'_([^_]+)_', lambda m: m.group(0) if re.fullmatch(ART, m.group(1), re.I) else m.group(1), s)
    out = []
    seg = segmente(s)
    for n, (fest, t) in enumerate(seg):
        if fest:
            nachher = seg[n + 1][1] if n + 1 < len(seg) else ''
            tok = re.split(rf'({WORT})', t)
            for i in range(1, len(tok), 2):
                w, zw = tok[i], tok[i + 1]
                rest = [x for x in re.findall(WORT + r'|[,.:;?!–]', ''.join(tok[i + 1:]) + rein(nachher))]
                n1 = rest[0] if rest else ''
                if '_' in zw or '_' in tok[i - 1] or '~' in tok[i - 1]:
                    continue
                if w.lower() in PRAEP and n1 and re.match(WORT, n1) and n1 != 'wegen':
                    if w.lower() == 'zu' and not (n1[0].isupper() or re.fullmatch(
                            rf'({ART}|(m|d|s|uns|ihr|kein|dies)\w*(em|er|en)|dem|der)', n1)):
                        continue
                    if w.lower() == 'zu' and n1 in ('denken', 'diesen'):
                        continue
                    if w.lower() == 'um' and tok[i - 1].rstrip().endswith(','):
                        continue
                    if w.lower() in ('nach', 'über') and n1 in ('und', 'oder'):
                        continue
                    tok[i] = f'^{w}^'
                elif w.lower() == 'nach' and i > 1 and tok[i - 2] in ('Meinung', 'Ansicht', 'Erfahrung', 'Auffassung'):
                    tok[i] = f'^{w}^'
                elif re.fullmatch(ART, w.lower()):
                    m = [x for x in rest[:3]]
                    ok = bool(m) and w.lower() not in ('einer', 'eines', 'des') and m[0] not in ART.split('|') and (m[0][0].isupper() or (len(m) > 1 and re.match(KLEIN, m[0]) and len(m[0]) > 3 and
                                                            re.search(r'(e|en|er|es|em)$', m[0]) and m[1][0].isupper()))
                    if ok and m[0] not in ('Sie', 'Ihnen', 'einen') and not tok[i - 1].rstrip().endswith(','):
                        tok[i] = f'_{w}_'
            t = '{' + ''.join(tok) + '}'
        out.append(t)
    return ''.join(out)


def satz_mit(s):
    """Markierter Satz ⇒ (Kontext davor, eigentlicher Satz)."""
    seg = segmente(s)
    if seg[0][0]:
        return '', s
    m = list(re.finditer(r'[.!?:–“] (?=[^.!?–]*$)', seg[0][1]))
    if m:
        j = m[-1].end()
        return seg[0][1][:j], seg[0][1][j:] + s[len(seg[0][1]):]
    return '', s


KONJ = {'dass': 'dass', 'weil': 'weil', 'wenn': 'wenn', 'da': 'da', 'ob': 'ob', 'wie': 'frage', 'warum': 'frage',
        'wieso': 'frage', 'als': 'als', 'damit': 'damit', 'indem': 'indem', 'was': 'frage', 'wo': 'frage', 'wann': 'frage'}
SUBJ = r'(ich|wir|du|man|Sie|er|sie|es|er/sie)'


def subjekt(t):
    """Erstes Satzglied (Subjekt) vom Rest trennen; None = unsicher."""
    w = t.split(' ')
    if not w or not w[0]:
        return None
    if w[0] in PRON and not (w[0] in ('alle', 'viele', 'einige', 'manche', 'beide', 'etwas', 'ihr', 'jeder', 'nichts') and len(w) > 1):
        return w[0], ' '.join(w[1:])
    if w[0] in PRON and not (w[1][:1].isupper() or re.search('(e|en|er|es)$', w[1])):
        return w[0], ' '.join(w[1:])
    if w[0] in ('das', 'dies') and len(w) > 1 and w[1][0].islower() and not re.search('(e|en|er|es)$', w[1]):
        return w[0], ' '.join(w[1:])
    if w[0] == 'die' and w[1:2] and w[1] in ('meisten', 'beiden', 'anderen') and not (w[2:3] and w[2][0].isupper()):
        return ' '.join(w[:2]), ' '.join(w[2:])
    for i, x in enumerate(w):
        if i > 4:
            return None
        if x[:1].isupper() and (i > 0 or x not in ('Sie',)):
            j = i + 1
            while j + 1 < len(w) and (w[j] in ('und', 'oder') and (w[j + 1][:1].isupper() or (
                    j + 2 < len(w) and w[j + 1] in ART.split('|') and w[j + 2][:1].isupper()))):
                j += 2 if w[j + 1][:1].isupper() else 3
            if j < len(w) and w[j] in ('der', 'des', 'meiner', 'unserer', 'dieser') and x not in ('Tag',):
                for q in range(j + 1, min(j + 4, len(w))):
                    if w[q][:1].isupper():
                        j = q + 1
                        break
            if x[-1:] in ',;':
                return None
            return ' '.join(w[:j]), ' '.join(w[j:])
    return None


def zerlege(s, struktur):
    """Die Fortsetzung nach dem festen Teil."""
    ctx, s = satz_mit(s)
    seg = segmente(s)
    if seg and seg[-1][0] is False and re.fullmatch(r'[.!?]?', seg[-1][1].strip()):
        seg = seg[:-1] if not seg[-1][1].strip() else seg
    # letzter freier Teil nach einem festen Teil, solange der Satz läuft
    for i in range(len(seg) - 1, 0, -1):
        if seg[i][0] or not re.search(r'\w', seg[i][1]) or re.search(r'[.!?]\s*$', seg[i - 1][1]):
            continue
        break
    else:
        # freier Teil ganz vorn: «… hat Vorteile.»
        if not seg[0][0] and len(seg) > 1:
            return dict(art='vorn', vor='', slot=rein(seg[0][1]).strip(), nach=rein(''.join(x[1] for x in seg[1:])).strip())
        return None
    vor = rein(''.join(x[1] for x in seg[:i])).rstrip()
    raw = seg[i][1].strip()
    nach = rein(''.join(x[1] for x in seg[i + 1:])).strip()
    ende = ''
    if not re.search(r'\w', nach):
        ende = nach
        nach = ''
        m = re.match(r'(.*?)([.!?])(?:\s.*|$)', raw)
        # Folgesatz abschneiden
        m2 = re.search(r'[.!?]["“]?(?=\s+[_~{]?[A-ZÄÖÜ])', raw)
        folge = ''
        if m2 and not re.search(r'\d\.$', raw[:m2.end()]):
            folge = raw[m2.end():]
            raw = raw[:m2.end()]
        m = re.search(r'([.!?])$', raw)
        if m:
            ende, raw = m.group(1), raw[:-1]
        if folge:
            return dict(art='folge', vor=vor, raw=raw, ende=ende)
    m = re.match(r'(dass|wenn|weil|ob|was|wie|warum|wann|wo) ', raw)
    if m and vor.endswith(',') or m and m.group(1) == 'dass':
        vor, raw = vor + ' ' + m.group(1), raw[m.end():]
    r = dict(vor=vor, slot=rein(raw), nach=nach, ende=ende or '.', ctx=ctx)
    lw = re.sub(r'.*\s', '', vor).strip(',')
    vm = list(re.finditer(r'~([^:~]+):([^~]+)~', raw))
    teil = re.search(r'(?:^|\s)(' + '|'.join(KONJ) + r')$', vor)
    pron = re.search(r'(?:^|\s)(' + '|'.join(KONJ) + r'|damit|während) ' + SUBJ + '$', vor)
    if vm:
        v = vm[0]
        V, L = v.group(1), v.group(2)
        a, z = rein(raw[:v.start()]).strip(), rein(raw[v.end():]).strip()
        zu = V.startswith('zu ') or (V != L and V.replace('zu', '', 1) == L)
        r.update(V=V, L=L)
        if zu:
            r.update(art='zu', a=a, suffix=rein(raw[v.end():]))
        elif teil and (not z or re.match(r'\s*(,|als |wie |, )', rein(raw[v.end():]))):
            sr = subjekt(a)
            r.update(art='neben', konj=teil.group(1), a=a, S=sr and sr[0], R=sr and sr[1], suffix=rein(raw[v.end():]))
        elif pron and not z:
            r.update(art='verbende', a=a, suffix='')
        elif not a and V != L or (not a and re.search(SUBJ + '|_|[A-ZÄÖÜ]', raw[v.end():][:12])):
            z2 = z
            m = re.search(r',', z2)
            suf = z2[m.start():] if m else ''
            z2 = z2[:m.start()] if m else z2
            sr = subjekt(z2)
            r.update(art='inv', S=sr and sr[0], R=sr and sr[1], suffix=suf)
        elif not z and V == L and not teil:
            r.update(art='inf', a=a, suffix='')
        elif a:
            m = re.search(r',', z)
            suf = z[m.start():] if m else ''
            z = z[:m.start()] if m else z
            r.update(art='sv', S=a, R=z, suffix=suf)
        else:
            r.update(art='frei')
    else:
        r['art'] = 'np'
    return r


def verbzusatz(L, R):
    p = PRAEFIX.get(L)
    if p and R.split(' ')[-1] == p:
        return p
    return None


def j(*t):
    return re.sub(r' +([,.])', r'\1', ' '.join(x for x in t if x)).strip()


def ans_ende(V, L, R):
    """Verb ans Ende: «fängt … an» ⇒ «… anfängt»."""
    p = verbzusatz(L, R)
    return j(R[:-len(p)].strip(), p + V) if p else j(R, V)


def lose(S, R):
    """Darf der Rest auch VOR dem Subjekt stehen («weil heute der Arzt kommt»)?"""
    w = R.split(' ')[0]
    return S not in PRON and S[:1].isupper() is False and w in (PRAEP - {'zu', 'aus', 'um'}) | {
        'heute', 'morgen', 'gestern', 'jetzt', 'bald', 'damals', 'sich', 'trotzdem', 'hier', 'dort'}


def fortsetzung(r):
    """⇒ (typ, weiter, bau, chunks der Fortsetzung, lockere Reihenfolgen)"""
    a = r['art']
    vor, suf = r['vor'], r.get('suffix') or ''
    if a == 'neben':
        k, S, R, V = r['konj'], r['S'], r['R'], r['V']
        typ = {'als ob': 'alsob'}.get(k, KONJ[k])
        ganz = S is None
        if ganz:  # Satzglieder unsicher: nur das Verb wandert
            t = r['a'].split(' ')
            if len(t) < 2 or ',' in r['a']:
                return typ, None, None, None, []
            S, R = t[0], ' '.join(t[1:])
        v0 = vor[:-len(k)].rstrip()
        if k == 'ob' and v0.endswith('als'):
            typ, k, v0 = 'alsob', 'als ob', v0[:-3].rstrip()
        if R:
            f = [j(k, S, V, R) + suf, j(k, V, S, R) + suf, j(S, R, V) + suf]
        else:
            f = [j(k, V, S) + suf, j(V, k, S) + suf, j(S, V) + suf]
        w = dict(vor=v0, richtig=j(k, S, R, V) + suf, falsch=f)
        if ganz:
            w['falsch'][0] = j(k, r['a'].rsplit(' ', 1)[0], V, r['a'].rsplit(' ', 1)[1]) + suf
            return typ, w, None, [k, r['a'], V + suf], []
        auch = [[k, R, S, V + suf]] if R and lose(S, R) else []
        bau = dict(vor=vor, antwort=j(S, R, V) + suf, stich=[x for x in (S, R, r['L']) if x])
        return typ, w, bau, [k, S, R, V + suf], auch
    if a == 'verbende':
        R, V = r['a'], r['V']
        if not R:
            return 'verbende', None, None, None, []
        k = re.sub(r' \S+$', '', vor).split(' ')[-1]
        w = dict(vor=vor, richtig=j(R, V), falsch=[j(V, R), f'dass {j(R, V)}', j(R, 'zu', r['L'])
                                                    if r['L'] not in PRAEFIX else j(R, V, 'zu')])
        return 'verbende', w, dict(vor=vor, antwort=j(R, V), stich=[R, r['L']]), [R, V], []
    if a == 'inv':
        S, R, V, L = r['S'], r['R'], r['V'], r['L']
        if S is None:
            return 'inv', None, None, None, []
        if not R:
            w = dict(vor=vor, richtig=j(V, S) + suf,
                     falsch=[j(S, V) + suf, j('dass', S, V) + suf, j('dass', V, S) + suf])
            return 'inv', w, None, None, []
        w = dict(vor=vor, richtig=j(V, S, R) + suf,
                 falsch=[j(S, V, R) + suf, j('dass', S, ans_ende(V, L, R)) + suf, j(S, ans_ende(V, L, R)) + suf])
        auch = [[V, R, S + suf]] if lose(S, R) else []
        bau = None if verbzusatz(L, R) else dict(vor=vor, antwort=j(V, S, R) + suf, stich=[S, R, L])
        return 'inv', w, bau, [V, S, R + suf], auch
    if a == 'sv':
        S, R, V, L = r['S'], r['R'], r['V'], r['L']
        if not R:
            if vor.endswith(':') or V[:2] == 'ge':
                return 'offen', None, None, None, []
            return 'haupt', dict(vor=vor, richtig=j(S, V) + suf, falsch=[
                j(V, S) + suf, j('dass', S, V) + suf, j('dass', V, S) + suf]), None, None, []
        klein = lambda t: t if not vor.endswith((':', '“', '.')) or t.split(' ')[0] in ('Ich',) else t
        ks = S[0].lower() + S[1:] if vor.endswith(':') and S.split(' ')[0].lower() in PRON | set(ART.split('|')) | {
            'mein', 'meine', 'unser', 'unsere', 'viele', 'erstens'} else S
        gr = vor.endswith(':') and S[0].isupper()
        V1 = V[0].upper() + V[1:] if gr else V
        w = dict(vor=vor, richtig=j(S, V, R) + suf,
                 falsch=[j(V1, ks, R) + suf, j(S, ans_ende(V, L, R)) + suf,
                         j('Dass' if gr else 'dass', ks, V, R) + suf])
        if r['ende'] == '?':  # «Machen wir das?» wäre als Frage richtig
            w['falsch'][0] = j('Dass' if gr else 'dass', R, V, ks) + suf
        bau = None if verbzusatz(L, R) else dict(vor=vor, antwort=j(S, V, R) + suf, stich=[S, R, L])
        return 'haupt', w, bau, [S, V, R + suf], []
    if a == 'zu':
        R, V, L = r['a'], r['V'], r['L']
        if not R:
            f = [L, 'dass ' + V, 'um ' + V]
            f = [L, f'dass {V}', f'{L} zu']
        else:
            f = [j(R, L), j('zu', R, L), j('dass', R, V)]
        w = dict(vor=vor, richtig=j(R, V) + suf, falsch=[x + suf for x in f])
        return 'zu', w, dict(vor=vor, antwort=j(R, V) + suf, stich=[x for x in (R, L) if x]) if R else None, [R, V + suf], []
    if a == 'inf':
        R, V = r['a'], r['V']
        zu = V if False else (PRAEFIX[V] + 'zu' + V[len(PRAEFIX[V]):] if V in PRAEFIX else 'zu ' + V)
        if not R:
            return 'inf', dict(vor=vor, richtig=V, falsch=[zu, 'dass ' + V, 'ge' + V]), None, None, []
        w = dict(vor=vor, richtig=j(R, V), falsch=[j(R, zu), j(V, R), j('dass', R, V)])
        return 'inf', w, None, [R, V], []
    return None, None, None, None, []


def kasus(struktur):
    m = re.match(r'(?:Artikel und )?Nomen im (Nominativ|Akkusativ|Dativ|Genitiv)( Plural)?(?: \(mit Adjektiv\)| \(oft ohne Artikel\))?$', struktur)
    if m:
        return {'Nominativ': 'nom', 'Akkusativ': 'akk', 'Dativ': 'dat', 'Genitiv': 'gen'}[m.group(1)]
    if struktur.startswith('Name des Themas'):
        return 'titel'
    return 'adj' if struktur == 'Adjektiv ohne Endung' else None


def np_weiter(r, typ):
    """Falsche Artikel vor dem Nomen — nur wenn das Genus sicher ist."""
    t = r['slot']
    m = re.match(rf'({ART}) (.*)$', t, re.I)
    if not m:
        return None
    art, rest = m.groups()
    n = next((x for x in re.findall(WORT, rest) if x[0].isupper()), None)
    g = GENUS.get(n or '')
    if not g or len(g) != 1 or next(iter(g)).endswith('='):
        return None
    g = next(iter(g))
    unb = art.lower().startswith('ein')
    if unb:
        moegl = {'der': ['ein', 'einen', 'einem', 'eine'], 'die': ['eine', 'einer', 'einen', 'ein'],
                 'das': ['ein', 'einem', 'einen', 'eine']}[g]
    else:
        moegl = {'der': ['der', 'den', 'dem', 'das', 'die'], 'die': ['die', 'der', 'dem', 'den'],
                 'das': ['das', 'dem', 'den', 'der', 'die']}[g]
    f = [x for x in moegl if x != art.lower()][:3]
    gr = art[0].isupper()
    return dict(vor=r['vor'], richtig=t, falsch=[(x[0].upper() + x[1:] if gr else x) + ' ' + rest for x in f])


# ---------- Satzkarte markieren ----------
def satz_markieren(satz, muster):
    """Den festen Teil aus den markierten Beispielsätzen im Satz finden."""
    for s in muster:
        fest = [re.sub(r'[.!?:]$', '', rein(t).strip()) for f, t in segmente(s) if f and re.search(r'\w', t)]
        pos, out, ok = 0, '', True
        for t in fest:
            m = re.search(r'(?<!\w)' + re.escape(t) + r'(?!\w)[:]?', satz[pos:])
            if not m:
                ok = False
                break
            out += satz[pos:pos + m.start()] + '{' + m.group(0) + '}'
            pos += m.end()
        if ok and fest:
            return re.sub(r'\}([.!?])$', r'\1}', out + satz[pos:])
    return None


def satz_verb(m):
    """Verb und Artikel im freien Teil der Satzkarte markieren."""
    seg = segmente(m)
    for i in range(len(seg) - 1, 0, -1):
        fest, t = seg[i]
        if fest or not re.search(r'\w', t) or re.search(r'[.!?]\s*$', seg[i - 1][1]):
            continue
        vor = ''.join(x[1] for x in seg[:i]).rstrip()
        kopf = re.match(r'([^,.!?]*)(.*)$', t, re.S)
        a, z = kopf.groups()
        tok = re.split(rf'({WORT})', a)
        W = list(range(1, len(tok), 2))
        if not W:
            return m
        letzt = W[-1]
        neben = re.search(r'(?:^|\s)(' + '|'.join(KONJ) + r'|während)( ' + SUBJ + ')?$', vor) or \
            re.match(r'\s*(dass|wenn|ob|was|wie|warum|wann|wo) ', a)
        satz2 = vor.endswith((':', 'denn', 'aber', 'doch', 'also,'))
        inv = re.match('(Wenn|Als|Nachdem|Wie|Da) ', vor) and vor.endswith(',')

        def setze(k):
            L = lemma(tok[k])
            if not L:
                return False
            tok[k] = f'~{tok[k]}:{L}~'
            return True
        ok = False
        if neben:
            z0 = next((x for x in range(1, len(W)) if tok[W[x]] == 'als' and lemma(tok[W[x - 1]])), None)
            ok = setze(W[z0 - 1] if z0 else letzt)
        elif len(W) > 1 and tok[W[-2]] == 'zu' and tok[letzt] in INFINITIV:
            L = tok[letzt]
            tok[W[-2]], tok[W[-2] + 1], tok[letzt] = '', '', f'~zu {L}:{L}~'
            ok = True
        else:
            mzu = next((x for x in INFINITIV if x in PRAEFIX and tok[letzt] == PRAEFIX[x] + 'zu' + x[len(PRAEFIX[x]):]), None)
            if mzu:
                tok[letzt] = f'~{tok[letzt]}:{mzu}~'
                ok = True
            elif (inv or not satz2 and not vor.endswith(',')) and lemma(tok[W[0]]) and tok[W[0]][0].islower() and tok[W[0]] != tok[W[0]].capitalize():
                ok = setze(W[0]) if len(W) > 1 or tok[W[0]] not in INFINITIV else setze(W[0])
            elif satz2:
                for k in W[1:]:
                    if tok[k][0].islower() and lemma(tok[k]):
                        ok = setze(k)
                        break
            elif tok[letzt] in INFINITIV and tok[letzt][0].islower() and lemma(tok[letzt]) and not lemma(tok[W[0]]):
                ok = setze(letzt)
        # ein Artikel
        for k in W:
            if tok[k] and re.fullmatch('der|die|das|den|dem|ein|eine|einen|einem', tok[k], re.I):
                n = [tok[x] for x in W if x > k and tok[x]][:2]
                if n and (n[0][:1].isupper() or (len(n) > 1 and n[1][:1].isupper() and re.search('(e|en|er|es|em)$', n[0]))):
                    tok[k] = f'_{tok[k]}_'
                    break
        seg[i] = (False, ''.join(tok) + z)
        break
    return ''.join('{' + t + '}' if f else t for f, t in seg)


# ---------- fester Teil: Kern, Fehler, Stücke ----------
def kern_von(s):
    ctx, s = satz_mit(s)
    out, ende = '', ''
    seg = segmente(s)
    for n, (fest, t) in enumerate(seg):
        if fest:
            t = rein(t)
            if re.search(r'[.!?]$', t) and n < len(seg) - 1:
                out += t
                break
            out += t
        elif re.search(r'\w', t) and any(f for f, _ in seg[n + 1:]):
            out = (out.rstrip() + ' … ') if out.strip() else '… '
    out = re.sub(r'… ([,.:;?!])', r'…\1', out).strip()
    out = re.sub(r'\s+', ' ', out)
    m = re.search(r'([?!])$', out)
    if m:
        ende = m.group(1)
    return re.sub(r'\s*[.!?:,]$', '', out), ende


FEM, MAS, NEU = 'dem', 'das', 'der'


def fehler(s, kern, typ, w, saat):
    """Falscher Satz: genau ein Fehler, möglichst im festen Teil."""
    ctx, eig = satz_mit(s)
    ganz = rein(s)
    kand = []
    fest = [t for t in (rein(t) for f, t in segmente(eig) if f)]
    for t in fest:
        # Wortstellung nach vorangestelltem Satzglied
        m = re.search(r'(?<=\w )(\w+) (ich|wir|man|es)(?!\w)', t)
        if m and lemma(m.group(1)) and t[:m.start()].strip() and not re.search(r'[,:]\s*$', t[:m.start()]) and \
                t[:m.start()].split()[0].lower() not in ('ich', 'wir', 'man', 'es', 'und', 'aber', 'denn', 'was', 'wie'):
            kand.append((3, t.replace(m.group(0), f'{m.group(2)} {m.group(1)}', 1), t))
        # Genus: Artikel, der zu diesem Nomen nie passt
        for m in re.finditer(r'(?<!\w)(der|die|das|den|dem|(?:ein|kein|mein|dein|unser)(?:e|en|em|er|es)?) ((?:[a-zäöüß]+ )?)([A-ZÄÖÜ][a-zäöüß]+)(?!\w)', t):
            g = GENUS.get(m.group(3))
            if not g or len(g) != 1 or next(iter(g)).endswith('='):
                continue
            g = next(iter(g))
            a = m.group(1)
            if a in ('der', 'die', 'das', 'den', 'dem'):
                neu = {'die': 'das' if a in ('dem',) else 'den', 'der': 'das', 'das': 'der' if a == 'das' else 'den'}[g]
                neu = {'die': 'dem', 'der': 'das', 'das': 'der'}[g]
            else:
                st = re.match('ein|kein|mein|dein|unser', a).group(0)
                neu = st + {'die': 'em', 'der': 'e', 'das': 'en' if a == st else 'er'}[g]
            if neu != a:
                kand.append((2, t[:m.start(1)] + neu + t[m.end(1):], t))
        for alt, neu in (('mir', 'mich'), ('dir', 'dich'), ('mich', 'mir'), ('dich', 'dir'), ('Ihnen', 'Sie'), ('uns', 'wir')):
            m = re.search(rf'(?<!\w){alt}(?!\w)', t)
            if m:
                kand.append((1 if alt == 'uns' else 4, t[:m.start()] + neu + t[m.end():], t))
    aus = [ganz.replace(alt, neu, 1) for _, neu, alt in sorted(kand, key=lambda x: -x[0])]
    if w:
        z = '' if w.get('nach') else (re.search(r'[.!?]$', ganz) or [''])[0]
        ff = w['falsch'][1:] if typ == 'haupt' and w['vor'].endswith(':') else w['falsch'][:2]
        aus2 = [ganz.replace(w['richtig'], f, 1) for f in ff]
        aus = aus + aus2 if saat % 3 else aus[:1] + aus2 + aus
        if saat % 4 == 0:
            aus = aus2 + aus
    aus = [x for x in aus if x != ganz]
    return aus[0] if aus else None


def stuecke(t, n=5):
    """Festen Text in Stücke teilen (Komma = Grenze)."""
    out = []
    for teil in re.findall(r'[^,:]+[,:]?', t):
        w = teil.split()
        if len(w) <= 3:
            out.append(' '.join(w))
        elif len(w) <= 6:
            h = (len(w) + 1) // 2
            out += [' '.join(w[:h]), ' '.join(w[h:])]
        else:
            h = -(-len(w) // 3)
            out += [' '.join(w[i:i + h]) for i in range(0, len(w), h)]
    return [x for x in out if x]


def ordnen(s, r, teile):
    """Ganzer Satz in Stücken."""
    if not r:
        return None
    if teile is None:
        if r['art'] != 'np' or not r['slot']:
            return None
        teile = [r['slot']]
        nach = r['nach']
    else:
        nach = r.get('nach', '')
    vor = r['vor']
    if r['art'] == 'neben':
        vor = vor[:-len(teile[0])].rstrip()
    if re.search(r'[.!?–]\s', vor + ' '):
        return None
    st = stuecke(vor) + [x for x in teile if x]
    if nach:
        st += [re.sub(r'[.!?]$', '', nach)]
    st = [x for x in st if re.search(r'\w', x)]
    if not 3 <= len(st) <= 8 or len(set(st)) != len(st) or any(x[0] in ',.;:' or re.search(r'[.!?] ', x) for x in st):
        return None
    return st


AUCH = {'Meinung': ['Ansicht', 'Auffassung'], 'Ansicht': ['Meinung', 'Auffassung'], 'dir': ['Ihnen', 'euch'],
        'Ihnen': ['dir', 'euch'], 'Daher': ['Deshalb', 'Deswegen', 'Darum'], 'Deshalb': ['Daher', 'Deswegen', 'Darum'],
        'Deswegen': ['Daher', 'Deshalb', 'Darum'], 'völlig': ['ganz', 'vollkommen'], 'überhaupt': ['gar'],
        'selbstverständlich': ['natürlich'], 'natürlich': ['selbstverständlich'], 'denke': ['glaube'],
        'glaube': ['denke'], 'beginnen': ['anfangen'], 'Referat': ['Vortrag'], 'Vortrag': ['Referat']}
KONFLIKT = {frozenset(x) for x in ('AG', 'AC', 'AB', 'HE', 'HG', 'HC', 'FD', 'BC', 'BG', 'GE', 'CI', 'BI', 'BF')}


# Dasselbe mit einem anderen Redemittel sagen — nur bei sicher gleicher Bedeutung.
GLEICH = {'Ich bin der festen Überzeugung, dass': 'Meiner Meinung nach', 'Ich bin überzeugt, dass': 'Meiner Meinung nach',
          'Es ist mit Sicherheit so, dass': 'Sicher', 'Ich bin sicher, dass': 'Sicher',
          'Es besteht die Möglichkeit, dass': 'Vielleicht', 'Es kann sein, dass': 'Vielleicht',
          'Es ist anzunehmen, dass': 'Wahrscheinlich', 'Ich bin ziemlich sicher, dass': 'Wahrscheinlich',
          'Alles deutet darauf hin, dass': 'Wahrscheinlich', 'Alle Anzeichen sprechen dafür, dass': 'Wahrscheinlich',
          'Es ist logisch, dass': 'Natürlich', 'Es ist ganz natürlich, dass': 'Natürlich', 'Es ist ja klar, dass': 'Natürlich',
          'Vielleicht': 'Es kann sein, dass', 'Bestimmt': 'Es ist sicher, dass',
          'Aller Wahrscheinlichkeit nach': 'Es ist sehr wahrscheinlich, dass',
          'Meiner Einschätzung nach': 'Ich denke, dass'}


TRENNBAR = re.compile('(ab|an(?!tw)|auf|aus|ein|mit|vor|zu|zurück|weg|los|nach|hin|bei|teil|fern|kennen|fest|dar|um|statt)')


def umform(kern, satz, r, tr):
    """denn ⇄ weil/da und Paare aus GLEICH; nur ohne trennbares Verb und Nachsatz."""
    if not r or r.get('ctx') or r.get('suffix') or not r.get('V') or not r.get('S') or not r.get('R') or \
            r['L'] in PRAEFIX or r.get('nach') or TRENNBAR.match(r['L']) or r.get('ende') != '.':
        return None
    S, R, V, vor = r['S'], r['R'], r['V'], r['vor']
    if ',' in R:
        return None
    frei = lose(S, R)
    if r['art'] == 'sv' and vor.endswith(', denn'):
        if S.split(' ')[0] in ('auch', 'hier', 'dort', 'nachts', 'in', 'ohne', 'heute'):
            return None
        ziel, a, auch = vor[:-4] + 'weil', j(S, R, V), [j(R, S, V)] if frei else []
    elif r['art'] == 'neben' and r['konj'] in ('weil', 'da') and vor.endswith((', weil', ', da')):
        ziel, a, auch = re.sub('(weil|da)$', 'denn', vor), j(S, V, R), []
    elif kern in GLEICH and r['art'] == 'neben':
        ziel, a, auch = GLEICH[kern], j(V, S, R), [j(V, R, S)] if frei else []
    elif kern in GLEICH and r['art'] == 'inv':
        ziel, a, auch = GLEICH[kern], j(S, R, V), [j(R, S, V)] if frei else []
    else:
        return None
    return {'aus': rein(satz), 'ziel': ziel, 'antwort': a, **({'auch': auch} if auch else {}), **tr}


def main():
    absch = {}
    for z in open(DATEN + 'uebungen_abschnitte.txt', encoding='utf-8'):
        if z.strip() and z[0] != '#':
            n, g, fa, en, sfa, sen = z.rstrip('\n').split('|')
            absch[int(n)] = dict(g=g, f={'fa': fa, 'en': en}, s={'fa': sfa, 'en': sen})
    fremd = {}
    for f in ('b2', 'c1'):
        fremd.update(lies(f'assets/data/redemittel_oesd_{f}_uebungen.json')['karten'])
    deck = lies('assets/data/redemittel_1010.json')
    buch = next(b for b in lies('assets/buecher/buecher.json')['buecher'] if b['id'] == 'redemittel_1010')['karten']
    folge, sek = [], {}
    for r in deck:
        if r['karte'] in fremd:
            continue
        t = (r['section_title_de'], r['section_title_fa'], r['section_title_en'], r['topic'])
        if t not in folge:
            folge.append(t)
        sek.setdefault(r['karte'], folge.index(t))
    roh = {}
    for p in sorted(glob.glob(DATEN + 'runde_*.txt')):
        nr = None
        for l in open(p, encoding='utf-8'):
            l = l.rstrip('\n')
            if l[:1] == '@':
                nr = int(l[1:].split('|')[0])
            elif ';;' in l and l[0] != '#':
                roh.setdefault(nr, []).append(l.split(';;'))
    zeile = {}
    for r in deck:
        if r['id'] in roh:
            zeile.setdefault(r['karte'], roh[r['id']])
    out, offen = {}, []
    eigene = [i for i in buch if i not in fremd]
    pool = [i for i in eigene if i[0] == 'a']
    for kid in pool:
        h = HAND.get(kid, {})
        k = karte(kid)
        saat = int(hashlib.md5(kid.encode()).hexdigest(), 16)
        struktur = k['details']['struktur_danach']
        saetze = []
        for n, b in enumerate(k['beispiele']):
            m = (h.get('saetze') or {}).get(str(n)) or next((z[0] for z in zeile.get(kid, []) if rein(z[0]) == b['satz']), None)
            if not m or rein(m) != b['satz']:
                offen.append(f'{kid}: Satz {n} ohne Markierung: {b["satz"]}')
                continue
            saetze.append({'satz': markiere(m) if '^' not in m else m, **b['uebersetzung']})
        if len(saetze) != 2:
            continue
        s1, s2 = saetze[0]['satz'], saetze[1]['satz']
        kern, ende = kern_von(s1)
        ist_ganz = struktur.startswith('nichts')
        z = {'typ': 'ganz', 'auch': {}, 'abl': [], 'saetze': saetze, 'nr': 0, 'kern': kern, 'ende': ende,
             'fa': k['uebersetzung']['fa'][0], 'en': k['uebersetzung']['en'][0]}
        r = None if ist_ganz else zerlege(s1, struktur)
        w = None
        if r and r['art'] not in ('folge', 'vorn', 'np', 'frei'):
            typ, w, bau, teile, auch = fortsetzung(r)
            z['typ'] = typ
            if r['ende'] != '.':
                z['satzende'] = r['ende']
            if w and len({w['richtig'], *w['falsch']}) == 4 and not r.get('nach'):
                w['vor'] = r['ctx'] + w['vor'] if False else w['vor']
                z['weiter'] = w
                z['strukt'] = w['vor']
            else:
                w = None
            if w and bau and len(bau['antwort'].split()) <= 7 and not r.get('suffix') and \
                    r['V'] in {v for v, l in FORM.items() if any(q[0] in ('praesens', 'fest') for q in l)} | {r['V'] if r['art'] == 'zu' else ''} \
                    and r['V'] not in ('war', 'waren', 'hatte', 'hatten', 'wurde', 'wurden', 'wäre', 'wären', 'hätte', 'hätten',
                                       'würde', 'würden', 'würdest', 'sei'):
                if auch:
                    bau['auch'] = [j(*[x for x in a[(1 if r['art'] == 'neben' else 0):]]) for a in auch]
                z['bau'] = bau
        elif r and r['art'] in ('np', 'vorn'):
            z['typ'] = kasus(struktur) or 'offen'
            if r['art'] == 'np':
                w = np_weiter(r, z['typ'])
                if w:
                    if r['nach']:
                        w['nach'] = r['nach']
                    elif r['ende'] != '.':
                        z['satzende'] = r['ende']
                    z['weiter'] = w
                if z['typ'] != 'offen' and not r['nach']:
                    z['strukt'] = r['vor']
        elif not ist_ganz:
            z['typ'] = 'offen'
        # Ordnen: Redemittel mit Fortsetzung ⇒ zweiter Satz, sonst der Kern
        if ist_ganz:
            st = stuecke(kern) if not re.search(r'[.!?…]', kern) else []
            if 3 <= len(st) <= 6 and len(set(st)) == len(st):
                z['ordnen'] = st
            elif len(kern.split()) in (3, 4, 5) and '…' not in kern and not re.search(r'[.!?]', kern) and \
                    len(set(kern.split())) == len(kern.split()):
                z['ordnen'] = kern.split()
        else:
            r2 = zerlege(s2, struktur)
            if r2 and r2['art'] not in ('folge', 'vorn', 'frei'):
                teile, auch = None, []
                if r2['art'] != 'np':
                    _, _, _, teile, auch = fortsetzung(r2)
                    if teile is None:
                        r2 = None
                st = ordnen(s2, r2, teile) if r2 else None
                if st and not satz_mit(s2)[0] and j(*st) == re.sub(r'[.!?]$', '', rein(s2)):
                    z['ordnen'], z['ordnen_satz'] = st, 1
                    if r2.get('ende', '.') != '.' and 'satzende' not in z:
                        z['satzende'] = r2['ende']
                    if z.get('satzende', '.') != r2.get('ende', '.') and not r2['nach']:
                        del z['ordnen'], z['ordnen_satz']
                    elif auch:
                        kopf = [x for x in stuecke(r2['vor'][:-len(teile[0])].rstrip() if r2['art'] == 'neben' else r2['vor'])
                                if re.search(r'\w', x)]
                        z['ordnen_auch'] = [j(*kopf, *a) for a in auch]
        z['falsch'] = fehler(s1, kern, z['typ'], z.get('weiter') if not (z.get('weiter') or {}).get('nach') else None, saat)
        u = umform(kern, s1, r, k['beispiele'][0]['uebersetzung'])
        if u:
            z['umform'] = u
        for wort, a in AUCH.items():
            if re.search(rf'(?<!\w){wort}(?!\w)', kern):
                z['auch'][wort] = a
        z.update({a: b for a, b in h.items() if a not in ('saetze', 'satz', 'weg')})
        for a in h.get('weg', []):
            z.pop(a, None)
        out[kid] = z
    # Ablenker: nur Abschnitte, deren Sprechabsicht sicher anders ist.
    for kid in pool:
        if kid not in out:
            continue
        z, a = out[kid], absch[sek[kid]]
        rnd = random.Random(kid)
        moegl = [i for i in pool if i in out and i != kid and absch[sek[i]]['g'] != a['g'] and
                 frozenset((a['g'], absch[sek[i]]['g'])) not in KONFLIKT and
                 (out[i]['typ'] == 'ganz') == (z['typ'] == 'ganz')]
        rnd.shuffle(moegl)
        moegl.sort(key=lambda i: abs(len(out[i]['kern']) - len(z['kern'])) // 12)
        wahl, da = [], {sek[kid]}
        texte = {z['fa'], z['en'], z['kern']} | {z['saetze'][0]['fa'], z['saetze'][0]['en']}
        for i in moegl:
            t = {out[i]['fa'], out[i]['en'], out[i]['kern']}
            if sek[i] in da or t & texte:
                continue
            da.add(sek[i])
            texte |= t
            wahl.append(i)
            if len(wahl) == 3:
                break
        z['abl'] = wahl
        z['funktion'] = [a['f']] + [absch[sek[i]]['f'] for i in wahl]
        z['situation'] = a['s']
    # Satzkarten
    for zid in eigene:
        if zid[0] == 'a':
            continue
        k = karte(zid)
        kid = k['details']['karten'][0]
        if kid not in out:
            offen.append(f'{zid}: Grundkarte ohne Übungen')
            continue
        g, h = out[kid], HAND.get(zid, {})
        satz = k['details']['satz']
        m = h.get('satz')
        if not m:
            m = satz_markieren(satz, [s['satz'] for s in g['saetze']])
            if not m:
                offen.append(f'{zid}: fester Teil nicht gefunden: {satz}  [{g["kern"]}]')
                continue
            m = satz_verb(m)
        if rein(m) != satz:
            offen.append(f'{zid}: Markierung ≠ Satz: {m}')
            continue
        m = markiere(m) if '^' not in m else m
        z = {'typ': g['typ'], 'auch': g['auch'], 'abl': g['abl'],
             'saetze': [{'satz': m, 'fa': k['uebersetzung']['fa'][0], 'en': k['uebersetzung']['en'][0]}], 'nr': 1}
        r = zerlege(m, '')
        if r and r['art'] not in ('folge', 'vorn', 'frei'):
            teile, auch = None, []
            if r['art'] != 'np':
                typ, w, bau, teile, auch = fortsetzung(r)
                if w and len({w['richtig'], *w['falsch']}) == 4 and not r['nach']:
                    if r['ende'] != '.':
                        z['satzende'] = r['ende']
                    z['weiter'] = w
                    if r['ctx']:
                        z['weiter'] = {**w, 'vor': r['ctx'] + w['vor']}
            u = umform(g['kern'], m, r, {'fa': z['saetze'][0]['fa'], 'en': z['saetze'][0]['en']})
            if u:
                z['umform'] = u
            st = ordnen(m, r, teile) if teile or r['art'] == 'np' else None
            if st and not r['ctx'] and j(*st) == re.sub(r'[.!?]$', '', satz):
                z['ordnen'], z['ordnen_satz'] = st, 0
                if satz[-1] in '?!':
                    z['satzende'] = satz[-1]
                if auch:
                    kopf = [x for x in stuecke(r['vor'][:-len(teile[0])].rstrip() if r['art'] == 'neben' else r['vor'])
                            if re.search(r'\w', x)]
                    z['ordnen_auch'] = [j(*kopf, *a) for a in auch]
        z.update({a: b for a, b in h.items() if a not in ('satz', 'weg')})
        for a in h.get('weg', []):
            z.pop(a, None)
        out[zid] = z
    # Steht das gefragte Wort noch einmal offen im Satz, wäre die Antwort zu
    # sehen (Lukas 2026-12-07) ⇒ Markierung weg.
    for z in out.values():
        for s in z['saetze']:
            m = re.search(r'~([^:~]+):[^~]+~', s['satz'])
            if m and len(re.findall(rf'(?<!\w){re.escape(m.group(1))}(?!\w)', rein(s['satz']), re.I)) > 1:
                s['satz'] = s['satz'].replace(m.group(0), m.group(1), 1)
            for w in {x.lower() for x in re.findall(r'\^([^^]+)\^', s['satz'])}:
                if len(re.findall(rf'(?<!\w){w}(?!\w)', rein(s['satz']), re.I)) > len(
                        re.findall(rf'\^{w}\^', s['satz'], re.I)):
                    s['satz'] = re.sub(rf'\^({w})\^', r'\1', s['satz'], flags=re.I)
    ohne = [i for i, z in out.items() if z['nr'] == 0 and not z.get('falsch')]
    if sys.argv[1:] == ['--zeigen']:
        for i, z in out.items():
            print(json.dumps({'id': i, **z}, ensure_ascii=False))
    print(f'Karten: {len(out)} von {len(eigene)} · offen: {len(offen)} · ohne falschen Satz: {len(ohne)}', file=sys.stderr)
    for o in offen + [f'{i}: falsch fehlt: {rein(out[i]["saetze"][0]["satz"])}' for i in ohne]:
        print('  ', o, file=sys.stderr)
    if sys.argv[1:] == ['--zeigen']:
        return
    with open(ZIEL, 'w', encoding='utf-8') as f:
        f.write('{\n "_hinweis": ' + json.dumps(
            'Deck 1010 Redemittel (Lukas 2026-12-23, UEBUNGEN «۴ث»): Übungsdaten je Karte, gleicher Aufbau wie ÖSD B2. '
            'Erzeugt von tool/redemittel_1010_uebungen.py — nie von Hand ändern (Korrekturen: '
            'tool/daten/redemittel_1010/uebungen_hand.json). Mit ÖSD B2/C1 gemeinsame Karten stehen nur dort.',
            ensure_ascii=False) + ',\n "karten": {\n' + ',\n'.join(
            f'  {json.dumps(i)}: {json.dumps(z, ensure_ascii=False)}' for i, z in out.items() if i in out) + '\n }\n}\n')


main()
