import 'package:flutter/material.dart';

import 'data.dart';
import 'fasts.dart';
import 'l10n.dart';
import 'zikir.dart';

const _flags = {
  'tr': '\u{1F1F9}\u{1F1F7}',
  'en': '\u{1F1EC}\u{1F1E7}',
  'ar': '\u{1F1F8}\u{1F1E6}',
  'de': '\u{1F1E9}\u{1F1EA}',
  'fr': '\u{1F1EB}\u{1F1F7}',
  'es': '\u{1F1EA}\u{1F1F8}',
};

/// Flag + name dropdown at the top right (like dartextools.com).
class LangBar extends StatelessWidget {
  const LangBar({super.key});

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    final ink = th.colorScheme.onSurface;
    return ListenableBuilder(
      listenable: L.i,
      builder: (context, _) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: PopupMenuButton<String>(
          tooltip: '',
          initialValue: L.code,
          onSelected: (c) async {
            await Store.i.setLang(c);
            await Fasts.i.refreshWidget();
            await Zikir.i.refreshWidget();
          },
          itemBuilder: (_) => [
            for (final c in langCodes)
              PopupMenuItem<String>(
                value: c,
                child: Row(children: [
                  Text(_flags[c] ?? '', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 10),
                  Text(langNames[c]!, style: TextStyle(fontWeight: c == L.code ? FontWeight.bold : FontWeight.normal)),
                ]),
              ),
          ],
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: th.cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: th.dividerColor),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_flags[L.code] ?? '', style: TextStyle(fontSize: 18)),
              SizedBox(width: 6),
              Text(langNames[L.code] ?? '', style: TextStyle(fontSize: 14, color: ink)),
              Icon(Icons.arrow_drop_down, size: 20, color: ink),
            ]),
          ),
        ),
      ),
    );
  }
}
