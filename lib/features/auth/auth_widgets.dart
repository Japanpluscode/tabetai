import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// White rounded "back" chip used at the top of the sign-up and login screens.
class BackChip extends StatelessWidget {
  final VoidCallback? onTap;
  const BackChip({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const Key('authBack'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: const SizedBox(width: 40, height: 40, child: Icon(Icons.chevron_left_rounded, size: 26, color: T.ink)),
        ),
      );
}

/// Segmented progress bar of the sign-up steps.
class StepBar extends StatelessWidget {
  final int step, total;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;
  const StepBar({super.key, required this.step, required this.total, this.trailing, this.onBack, this.showBack = true});
  @override
  Widget build(BuildContext context) => Row(children: [
        showBack ? BackChip(onTap: onBack) : const SizedBox(width: 40, height: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Row(children: [
            for (var i = 0; i < total; i++)
              Expanded(child: Container(height: 4, margin: EdgeInsets.only(right: i < total - 1 ? 4 : 0), decoration: BoxDecoration(color: i < step ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(2)))),
          ]),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!] else const SizedBox(width: 0),
      ]);
}

/// "STEP 2 OF 5 · TASTES"
class StepLabel extends StatelessWidget {
  final String text;
  const StepLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w900, letterSpacing: 1.2));
}

/// Label above a white rounded field, red border and message when [error] is set; "Show" toggle for passwords.
class AuthField extends StatefulWidget {
  final String label, hint;
  final TextEditingController controller;
  final String? error;
  final bool password;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final Key? fieldKey;
  final bool enabled;
  const AuthField({super.key, required this.label, required this.hint, required this.controller, this.error, this.password = false, this.keyboardType, this.onChanged, this.autofillHints, this.fieldKey, this.enabled = true});
  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hide = true;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bad = widget.error != null;
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(widget.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: T.muted))),
      TextField(
        key: widget.fieldKey,
        controller: widget.controller,
        enabled: widget.enabled,
        obscureText: widget.password && _hide,
        keyboardType: widget.keyboardType,
        onChanged: widget.onChanged,
        autofillHints: widget.autofillHints,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: T.ink),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Color(0xFF9E959B), fontWeight: FontWeight.w400),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: b(Colors.transparent, 0),
          enabledBorder: b(bad ? T.error : Colors.transparent, 1),
          disabledBorder: b(Colors.transparent, 0),
          focusedBorder: b(bad ? T.error : T.pink, 1.5),
          suffixIcon: widget.password
              ? InkWell(
                  key: const Key('pwToggle'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _hide = !_hide),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Center(widthFactor: 1, child: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, semanticLabel: _hide ? l.pwShow : l.pwHide, color: T.muted, size: 22))),
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        ),
      ),
      if (bad) Padding(padding: const EdgeInsets.only(top: 6), child: Text(widget.error!, style: const TextStyle(color: T.error, fontSize: 12, fontWeight: FontWeight.w600))),
    ]);
  }
}

/// Sticky bottom bar: pink button and an optional line of text under it.
class AuthBottom extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Key? buttonKey;
  final bool busy;
  final Widget? below;
  const AuthBottom({super.key, required this.label, required this.onTap, this.buttonKey, this.busy = false, this.below});
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 10),
        decoration: const BoxDecoration(color: T.bg, border: Border(top: BorderSide(color: T.border))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: buttonKey,
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), elevation: 6, shadowColor: const Color(0x66E8197A), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              onPressed: busy ? null : onTap,
              child: busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(label),
            ),
          ),
          if (below != null) Padding(padding: const EdgeInsets.only(top: 6), child: below),
        ]),
      );
}

/// "Already have an account? **Log in**"
class AuthSwitchLine extends StatelessWidget {
  final String text, link;
  final VoidCallback onTap;
  final Key? linkKey;
  const AuthSwitchLine({super.key, required this.text, required this.link, required this.onTap, this.linkKey});
  @override
  Widget build(BuildContext context) => InkWell(
        key: linkKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: '$text ', style: const TextStyle(color: T.muted)),
            TextSpan(text: link, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900)),
          ]), style: const TextStyle(fontSize: 13.5)),
        ),
      );
}
