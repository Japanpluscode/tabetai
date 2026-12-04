import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';

/// Small building blocks of the restaurant application and its status page.

const kFieldBorder = Color(0xFFF0E3EC);

/// "Free to **join**" -> bold on the marked words.
TextSpan boldSpans(String s, Color base, Color strong, {double? size, TapCallbackFor? link}) {
  final parts = s.split('**');
  return TextSpan(children: [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        TextSpan(
          text: parts[i],
          style: TextStyle(color: i.isOdd ? strong : base, fontWeight: i.isOdd ? FontWeight.w900 : FontWeight.w500, fontSize: size),
        ),
  ]);
}

typedef TapCallbackFor = void Function(int index);

class ACard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final EdgeInsets margin;
  const ACard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Colors.white, this.margin = const EdgeInsets.only(bottom: 12)});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: child,
      );
}

/// Label, optional muted "(optional)" part, then a white bordered field.
class AField extends StatelessWidget {
  final String label, hint;
  final String? note, error, prefix;
  final TextEditingController controller;
  final Key? fieldKey;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool password, enabled;
  final Widget? suffix;
  const AField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.note,
    this.error,
    this.prefix,
    this.fieldKey,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
    this.password = false,
    this.enabled = true,
    this.suffix,
  });
  @override
  Widget build(BuildContext context) {
    final bad = error != null;
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.w800)),
            if (note != null) TextSpan(text: ' $note', style: const TextStyle(fontWeight: FontWeight.w500)),
          ]), style: const TextStyle(fontSize: 12, color: T.rMut)),
        ),
        TextField(
          key: fieldKey,
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          obscureText: password,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: T.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9E959B), fontWeight: FontWeight.w400),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: prefix == null ? null : Padding(padding: const EdgeInsets.only(left: 16, right: 10), child: Text(prefix!, style: const TextStyle(fontSize: 18, color: T.rMut))),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: suffix,
            border: b(kFieldBorder, 1),
            enabledBorder: b(bad ? T.error : kFieldBorder, 1),
            disabledBorder: b(kFieldBorder, 1),
            focusedBorder: b(bad ? T.error : T.pink, 1.5),
          ),
        ),
        if (bad) Padding(padding: const EdgeInsets.only(top: 6), child: Text(error!, style: const TextStyle(color: T.error, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

/// Muted pill that turns pink when selected (cuisine, role, weekday ...).
class APill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Key? pillKey;
  final EdgeInsets padding;
  const APill({super.key, required this.label, required this.selected, required this.onTap, this.pillKey, this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 11)});
  @override
  Widget build(BuildContext context) => InkWell(
        key: pillKey,
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(color: selected ? T.pink : T.bg, borderRadius: BorderRadius.circular(22)),
          child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: selected ? Colors.white : T.rMut)),
        ),
      );
}

/// Square check box used in the application.
class ACheck extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;
  final Key? checkKey;
  const ACheck({super.key, required this.value, required this.onTap, this.checkKey});
  @override
  Widget build(BuildContext context) => GestureDetector(
        key: checkKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(color: value ? T.pink : Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: value ? T.pink : const Color(0xFFC9BFC6), width: 1.5)),
          child: value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
        ),
      );
}

/// Check box with a text next to it.
class ACheckRow extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;
  final Key? checkKey;
  final InlineSpan text;
  const ACheckRow({super.key, required this.value, required this.onTap, required this.text, this.checkKey});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ACheck(value: value, onTap: onTap, checkKey: checkKey),
          const SizedBox(width: 12),
          Expanded(child: Text.rich(text, style: const TextStyle(fontSize: 14, height: 1.4, color: T.ink))),
        ]),
      );
}

class _DashedPainter extends CustomPainter {
  final Color color;
  final double radius;
  _DashedPainter(this.color, this.radius);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter old) => old.color != color;
}

/// Pink dashed box (photo and document upload).
class DashedBox extends StatelessWidget {
  final Widget child;
  final double? width, height;
  final VoidCallback? onTap;
  final Key? boxKey;
  final double radius;
  const DashedBox({super.key, required this.child, this.width, this.height, this.onTap, this.boxKey, this.radius = 18});
  @override
  Widget build(BuildContext context) => InkWell(
        key: boxKey,
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedPainter(T.pinkM, radius),
          child: Container(width: width, height: height, decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(radius)), child: child),
        ),
      );
}

/// A picked photo with a small remove button.
class PhotoTile extends StatelessWidget {
  final File file;
  final double size;
  final VoidCallback onRemove;
  const PhotoTile({super.key, required this.file, required this.size, required this.onRemove});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(fit: StackFit.expand, children: [
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(file, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkL, child: const Icon(Icons.image, color: T.pink)))),
          Positioned(right: 4, top: 4, child: InkWell(onTap: onRemove, child: const CircleAvatar(radius: 11, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)))),
        ]),
      );
}

/// "How customers will see you".
class PagePreview extends StatelessWidget {
  final String name, cuisine, address;
  final int price;
  final List<(int, String)> chips; // percent, day
  final File? hero;
  final String? heroUrl;
  const PagePreview({super.key, required this.name, required this.cuisine, required this.price, required this.chips, required this.address, this.hero, this.heroUrl});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 150,
            child: Stack(fit: StackFit.expand, children: [
              Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)))),
              if (hero != null) Image.file(hero!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
              if (heroUrl != null && heroUrl!.isNotEmpty) Image.network(heroUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x99000000)], stops: [.45, 1]))),
              Positioned(
                left: 14,
                bottom: 12,
                right: 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
                  Text('$cuisine · ${'¥' * price}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 6, children: [
                for (final c in chips)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(10)),
                    child: Text('${c.$1}% ${c.$2}', style: const TextStyle(color: T.pink, fontWeight: FontWeight.w800, fontSize: 11.5)),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(address, style: const TextStyle(color: T.rMut, fontSize: 13)),
            ]),
          ),
        ]),
      );
}


/// The white bottom sheet used all over the restaurant app: a handle, then [builder].
Future<R?> showOwnerSheet<R>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<R>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 20),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: T.rLine, borderRadius: BorderRadius.circular(3)))),
                builder(c),
              ]),
            ),
          ),
        ),
      ),
    );

class SheetTitle extends StatelessWidget {
  final String title;
  final String? sub;
  const SheetTitle(this.title, {super.key, this.sub});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
          if (sub != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(sub!, style: const TextStyle(fontSize: 13.5, color: T.rMut, height: 1.35))),
        ]),
      );
}

/// Cancel (grey, wide) and the main action (pink or red-on-pink, narrow, wraps onto two lines like the mockup).
class SheetButtons extends StatelessWidget {
  final String secondary, primary;
  final VoidCallback? onSecondary, onPrimary;
  final bool danger, busy, secondaryDanger;
  final Key? primaryKey, secondaryKey;
  const SheetButtons({super.key, required this.secondary, required this.primary, this.onSecondary, this.onPrimary, this.danger = false, this.busy = false, this.secondaryDanger = false, this.primaryKey, this.secondaryKey});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: TextButton(
                key: secondaryKey,
                style: TextButton.styleFrom(backgroundColor: secondaryDanger ? const Color(0xFFFDE4E8) : T.bg, foregroundColor: secondaryDanger ? T.error : T.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                onPressed: onSecondary,
                child: Text(secondary, textAlign: TextAlign.center),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 104, minWidth: 56),
            child: SizedBox(
              height: 52,
              child: TextButton(
                key: primaryKey,
                style: TextButton.styleFrom(
                    backgroundColor: danger ? const Color(0xFFFDE4E8) : T.pink,
                    foregroundColor: danger ? T.error : Colors.white,
                    disabledBackgroundColor: danger ? const Color(0xFFFDE4E8) : T.pink.withValues(alpha: .4),
                    disabledForegroundColor: danger ? T.error.withValues(alpha: .5) : Colors.white70,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, height: 1.15)),
                onPressed: busy ? null : onPrimary,
                child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(primary, textAlign: TextAlign.center),
              ),
            ),
          ),
        ]),
      );
}

/// The initial inside a pink circle used for customers and staff.
class InitialDot extends StatelessWidget {
  final String text;
  final double size;
  const InitialDot(this.text, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: T.pinkL, shape: BoxShape.circle),
        child: Text(text.isEmpty ? '?' : Characters(text).first.toUpperCase(), style: TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: size * .38)),
      );
}

/// A small coloured label ("Verified", "Needs review", ...).
class StatusPill extends StatelessWidget {
  final String text;
  final Color fg, bg;
  const StatusPill(this.text, {super.key, required this.fg, required this.bg});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
        child: Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: fg)),
      );
}

/// A restaurant-app page: white bar with a square back button and the title, then [child].
class OwnerPage extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const OwnerPage({super.key, required this.title, required this.child, this.trailing});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: T.bg,
        body: SafeArea(
          child: Column(children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: T.rLine))),
              child: Row(children: [
                InkWell(
                  key: const Key('pageBack'),
                  onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(width: 42, height: 42, decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.chevron_left_rounded, size: 26)),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
                if (trailing != null) trailing!,
              ]),
            ),
            Expanded(child: child),
          ]),
        ),
      );
}
