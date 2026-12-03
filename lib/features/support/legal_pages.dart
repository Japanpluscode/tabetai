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
    return PageScaffold(
      title: privacy ? l.privacyPolicy : l.terms,
      child: ListView(padding: const EdgeInsets.all(16), children: [Text(l.legalPending, style: const TextStyle(color: T.mute))]),
    );
  }
}

/// What a restaurant agrees to when it applies. Draft text (final legal text before launch).
class PartnerAgreementPage extends StatelessWidget {
  const PartnerAgreementPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PageScaffold(
      title: l.partnerTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.partnerDraftNote, style: const TextStyle(color: T.mute, fontSize: 12)),
        const SizedBox(height: 12),
        Text(l.partnerBody, key: const Key('partnerBody'), style: const TextStyle(height: 1.5)),
      ]),
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final items = [(l.faqQ1, l.faqA1), (l.faqQ2, l.faqA2), (l.faqQ3, l.faqA3), (l.faqQ4, l.faqA4), (l.faqQ5, l.faqA5), (l.faqQ6, l.faqA6)];
    return PageScaffold(
      title: l.faq,
      child: ListView(padding: const EdgeInsets.all(16), children: [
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
