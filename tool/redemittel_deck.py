"""Welches Redemittel-Deck die Werkzeuge redemittel_1010_*.py bauen.

Alle vier Decks sind gleich aufgebaut; die drei Werkzeuge (bauen, saetze,
uebungen) sind für 1010 entstanden und bauen mit `--fuer goethe_b2` auch das
Deck Goethe B2 (Lukas 2026-12-24: «اینجا هم همون کار رو کن»). Ohne Angabe: 1010.
"""
import sys

DECKS = {
    '1010': dict(schluessel='redemittel_1010', name='1010 Redemittel', kurz='1010', einzug=2,
                 fremd=['oesd_b2', 'oesd_c1'], tabellen=['redemittel_1010'],
                 hinweis='Deck 1010 Redemittel (Lukas 2026-12-23, UEBUNGEN «۴ث»): Übungsdaten je Karte, gleicher Aufbau '
                         'wie ÖSD B2. Erzeugt von tool/redemittel_1010_uebungen.py — nie von Hand ändern (Korrekturen: '
                         'tool/daten/redemittel_1010/uebungen_hand.json). Mit ÖSD B2/C1 gemeinsame Karten stehen nur dort.'),
    'goethe_b2': dict(schluessel='redemittel_goethe_b2', name='Goethe B2 Redemittel', kurz='goethe_b2', einzug=1,
                      fremd=['oesd_b2', 'oesd_c1', '1010'], tabellen=['redemittel_1010', 'redemittel_goethe_b2'],
                      hinweis='Deck Goethe B2 Redemittel (Lukas 2026-12-24, UEBUNGEN «۴خ»): Übungsdaten je Karte, gleicher '
                              'Aufbau wie ÖSD B2. Erzeugt von tool/redemittel_1010_uebungen.py --fuer goethe_b2 — nie von '
                              'Hand ändern (Korrekturen: tool/daten/redemittel_goethe_b2/uebungen_hand.json). Mit ÖSD B2, '
                              'ÖSD C1 oder 1010 gemeinsame Karten stehen nur dort.'),
}


def deck_waehlen():
    """Liest und entfernt `--fuer <deck>` aus sys.argv."""
    name = '1010'
    if '--fuer' in sys.argv:
        i = sys.argv.index('--fuer')
        name = sys.argv[i + 1]
        del sys.argv[i:i + 2]
    if name not in DECKS:
        sys.exit(f'Unbekanntes Deck {name}: {", ".join(DECKS)}')
    return DECKS[name]
