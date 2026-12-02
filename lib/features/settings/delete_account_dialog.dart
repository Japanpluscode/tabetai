import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import '../auth/auth_pages.dart';

/// Account deletion (blueprint 13): warning -> fresh SMS code -> server anonymizes -> sign out.
/// Returns true when the account was deleted.
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final r = await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => const DeleteAccountDialog());
  return r == true;
}

enum _Step { warn, code }

class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});
  @override
  ConsumerState<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  /// No verified phone = nothing to re-check by SMS: one confirmation is enough.
  late final bool _noPhone = ref.read(authServiceProvider).currentPhone == null;
  _Step _step = _Step.warn;
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final auth = ref.read(authServiceProvider);
    final phone = auth.currentPhone;
    if (phone == null) return setState(() => _error = 'GENERIC');
    setState(() {
      _busy = true;
      _error = null;
    });
    await auth.sendCode(
      phone,
      onSent: () {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _step = _Step.code;
        });
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = e.code;
        });
      },
    );
  }

  Future<void> _delete() async {
    final code = _noPhone ? '' : _code.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!_noPhone) await ref.read(authServiceProvider).reauthenticate(code);
      await ref.read(scanServiceProvider).deleteAccount(code);
      await ref.read(authServiceProvider).signOut();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is AppError ? e.code : 'GENERIC';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l.deleteAccount),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (_step == _Step.warn) ...[
            Text(l.deleteWarn),
            const SizedBox(height: 8),
            Text(l.deleteSubNote, style: const TextStyle(color: T.mute, fontSize: 12)),
          ] else ...[
            Text(l.deleteEnterCode),
            const SizedBox(height: 8),
            TextField(
              key: const Key('deleteCode'),
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.codeLabel, border: const OutlineInputBorder()),
            ),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(errorText(context, AppError(_error!)), style: const TextStyle(color: T.red))),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(l.cancel)),
        if (_noPhone)
          TextButton(key: const Key('deleteNow'), onPressed: _busy ? null : _delete, child: Text(l.deleteConfirmBtn, style: const TextStyle(color: T.red)))
        else if (_step == _Step.warn)
          TextButton(key: const Key('deleteSend'), onPressed: _busy ? null : _sendCode, child: Text(l.deleteSendCode, style: const TextStyle(color: T.red)))
        else
          TextButton(
            key: const Key('deleteConfirm'),
            onPressed: _busy || _code.text.trim().length != 6 ? null : _delete,
            child: Text(l.deleteConfirmBtn, style: const TextStyle(color: T.red)),
          ),
      ],
    );
  }
}
