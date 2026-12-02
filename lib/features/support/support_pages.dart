import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';

/// No "Help center" and no "Contact us" entries.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.support)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(onTap: () => context.push('/report'), child: Row(children: [const Icon(Icons.flag_outlined, color: T.orange), const SizedBox(width: 12), Expanded(child: Text(l.reportProblem, style: const TextStyle(fontWeight: FontWeight.w700))), const Icon(Icons.chevron_right)])),
        AppCard(onTap: () => context.push('/faq'), child: Row(children: [const Icon(Icons.help_outline, color: T.orange), const SizedBox(width: 12), Expanded(child: Text(l.faq, style: const TextStyle(fontWeight: FontWeight.w700))), const Icon(Icons.chevron_right)])),
        AppCard(onTap: () => context.push('/terms'), child: Row(children: [Expanded(child: Text(l.terms)), const Icon(Icons.chevron_right)])),
        AppCard(onTap: () => context.push('/privacy'), child: Row(children: [Expanded(child: Text(l.privacyPolicy)), const Icon(Icons.chevron_right)])),
      ]),
    );
  }
}

class ReportPage extends ConsumerStatefulWidget {
  final String? visitId;
  const ReportPage({super.key, this.visitId});
  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  String _cat = 'wrong_amount';
  final _text = TextEditingController();
  bool _busy = false;

  Future<void> _send() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final ref0 = await ref.read(scanServiceProvider).submitReport(widget.visitId, _cat, _text.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reportSent(ref0))));
      context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.reportProblem)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _cat,
          decoration: InputDecoration(labelText: l.reportCategory, border: const OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: 'wrong_amount', child: Text(l.reportWrongAmount)),
            DropdownMenuItem(value: 'refused', child: Text(l.reportRefused)),
            DropdownMenuItem(value: 'bill', child: Text(l.reportBill)),
            DropdownMenuItem(value: 'other', child: Text(l.reportOther)),
          ],
          onChanged: (v) => setState(() => _cat = v!),
        ),
        const SizedBox(height: 12),
        TextField(controller: _text, maxLength: 500, maxLines: 6, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.reportText, border: const OutlineInputBorder())),
        ElevatedButton(onPressed: _busy || _text.text.trim().isEmpty ? null : _send, child: Text(l.submit)),
      ]),
    );
  }
}
