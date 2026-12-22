import 'package:flutter/material.dart';

import 'data.dart';
import 'fasts.dart';
import 'l10n.dart';

/// Language chips; shown on the login page and on the home page so everybody sees them.
class LangBar extends StatelessWidget {
  const LangBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: L.i,
      builder: (context, _) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 0,
        children: [
          for (final c in langCodes)
            ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(langNames[c]!),
              selected: L.code == c,
              onSelected: (_) async {
                await Store.i.setLang(c);
                await Fasts.i.refreshWidget();
              },
            ),
        ],
      ),
    );
  }
}
