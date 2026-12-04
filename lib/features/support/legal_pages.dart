import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Terms of use and Privacy policy. Draft text: the final legal text is added before launch (see TODO_FOR_YOU.md).
class LegalPage extends StatelessWidget {
  final bool privacy;
  const LegalPage({super.key, required this.privacy});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final items = privacy
        ? [(l.pp1h, l.pp1b), (l.pp2h, l.pp2b), (l.pp3h, l.pp3b), (l.pp4h, l.pp4b), (l.pp5h, l.pp5b)]
        : [(l.tu1h, l.tu1b), (l.tu2h, l.tu2b), (l.tu3h, l.tu3b), (l.tu4h, l.tu4b), (l.tu5h, l.tu5b), (l.tu6h, l.tu6b)];
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              key: const Key('legalBack'),
              onTap: () => context.canPop() ? context.pop() : context.go('/welcome'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.arrow_back_rounded, size: 20, color: T.muted),
                  const SizedBox(width: 8),
                  Text(l.back, style: const TextStyle(color: T.muted, fontSize: 15)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(privacy ? l.legalPrivacyTitle : l.legalTermsTitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8)),
          const SizedBox(height: 18),
          Text(l.legalUpdated, style: const TextStyle(fontSize: 12.5, color: T.muted)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final (h, b) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                    const SizedBox(height: 3),
                    Text(b, style: const TextStyle(color: T.muted, fontSize: 14, height: 1.45)),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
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
    final items = [(l.faqQ1, l.faqA1), (l.faqQ2, l.faqA2), (l.faqQ3, l.faqA3), (l.faqQ4, l.faqA4), (l.faqQ5, l.faqA5), (l.faqQ6, l.faqA6), (l.faqQ7, l.faqA7)];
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
