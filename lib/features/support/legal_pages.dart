import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Terms and Privacy. The real text is added before launch (see TODO_FOR_YOU.md).
class LegalPage extends StatelessWidget {
  final bool privacy;
  const LegalPage({super.key, required this.privacy});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(privacy ? l.privacyPolicy : l.terms)),
      body: ListView(padding: const EdgeInsets.all(16), children: [Text(l.legalPending, style: const TextStyle(color: T.mute))]),
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final items = [(l.faqQ1, l.faqA1), (l.faqQ2, l.faqA2), (l.faqQ3, l.faqA3), (l.faqQ4, l.faqA4), (l.faqQ5, l.faqA5), (l.faqQ6, l.faqA6)];
    return Scaffold(
      appBar: AppBar(title: Text(l.faq)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final (q, a) in items)
          AppCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              shape: const Border(),
              title: Text(q, style: const TextStyle(fontWeight: FontWeight.w700)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(a)],
            ),
          ),
      ]),
    );
  }
}
