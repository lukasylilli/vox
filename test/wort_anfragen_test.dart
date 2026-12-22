// FILE: test/wort_anfragen_test.dart
// PURPOSE: «Wort hinzufügen» (Lukas 2026-12-22): Text + Knopf zu Telegram,
//          je Sprache der richtige Link; der Link selbst ist nicht zu sehen
//          und niemand kann hier mehr selbst ein Wort eintragen.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/wortschatz/screens/add_word_screen.dart';

void main() {
  for (final (sprache, link, text) in const [
    ('fa', 'https://t.me/LukasAlmani',
        'کلمه ای که میخوای درخواست بدی که به اپ وارد بشه رو در گروه تلگرام زیر برامون ارسال کن و در اسرع وقت رسیدگی میکنیم'),
    ('en', 'https://t.me/+EjtzGELuSc4zNjlk', null),
  ]) {
    testWidgets('Text, Knopf und Link ($sprache)', (tester) async {
      final geoeffnet = <String>[];
      await tester.pumpWidget(MaterialApp(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AddWordScreen(oeffnen: geoeffnet.add),
      ));
      if (text != null) expect(find.text(text), findsOneWidget);
      expect(find.textContaining('wort_anfragen'), findsNothing);
      expect(find.textContaining('t.me'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byKey(const ValueKey('wort_anfragen')));
      expect(geoeffnet, [link]);
    });
  }
}
