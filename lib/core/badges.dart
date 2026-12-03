import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme.dart';

class BadgeDef {
  final String name, jp, desc;
  final int threshold;
  final Color ink;
  const BadgeDef(this.name, this.jp, this.threshold, this.ink, this.desc);
}

const badgeDefs = <BadgeDef>[
  BadgeDef('Sakura Saver', 'さくらセーバー', 0, Color(0xFFE91E8C), 'Your journey begins, like spring blossoms'),
  BadgeDef('Lucky Dango', 'ラッキーだんご', 500, Color(0xFFF57C00), 'Sweet first ¥500 saved'),
  BadgeDef('Sushi Smart', 'すしスマート', 1500, Color(0xFFD32F2F), 'You know all the best spots'),
  BadgeDef('Neko Master', 'ねこマスター', 3000, Color(0xFF7B1FA2), 'Clever like a Japanese cat'),
  BadgeDef('Usagi Saver', 'うさぎセーバー', 5000, Color(0xFF1E88E5), 'Hopping toward big savings'),
  BadgeDef('Kitsune Hunter', 'きつねハンター', 10000, Color(0xFF6D4C41), 'Crafty fox of coupons'),
  BadgeDef('Panda Champion', 'パンダチャンプ', 20000, Color(0xFF2E7D32), 'Calm and powerful saver'),
  BadgeDef('Hoshi Magnet', 'ほしマグネット', 35000, Color(0xFFC99700), 'Stars align in your favor'),
  BadgeDef('Tsuki Foodie', 'つきグルメ', 60000, Color(0xFF00838F), 'A legend rising under the moon'),
  BadgeDef('Fuji Master', 'ふじマスター', 100000, Color(0xFF37474F), 'Standing at the summit of every deal'),
];

int currentBadgeIndex(int saved) {
  var i = 0;
  for (var k = 0; k < badgeDefs.length; k++) {
    if (saved >= badgeDefs[k].threshold) i = k;
  }
  return i;
}

const _paper = '#FFFFFF';

String _hex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return '#${v.toRadixString(16).padLeft(6, '0')}';
}

String _cap(num x, num y, num s, String ink) =>
    '<g transform="translate($x,$y) scale($s)">'
    '<path d="M-13 9 V22 Q0 29 13 22 V9 L0 15 Z" fill="$ink" stroke="$_paper" stroke-width="2" stroke-linejoin="round"/>'
    '<path d="M-26 6 L0 -6 L26 6 L0 18 Z" fill="$ink" stroke="$_paper" stroke-width="2" stroke-linejoin="round"/>'
    '<path d="M0 6 L17 9 L19 22" fill="none" stroke="$_paper" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M0 6 L17 9 L19 22" fill="none" stroke="$ink" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="19" cy="24" r="3" fill="$ink" stroke="$_paper" stroke-width="1.2"/></g>';

String _face(num x, num y, {String c = _paper, num gap = 11}) =>
    '<circle cx="${x - gap}" cy="$y" r="2.8" fill="$c"/>'
    '<path d="M${x + gap - 4} $y Q${x + gap} ${y - 4} ${x + gap + 4} $y" fill="none" stroke="$c" stroke-width="2.2" stroke-linecap="round"/>'
    '<path d="M${x - 5} ${y + 6} Q$x ${y + 11} ${x + 5} ${y + 6}" fill="none" stroke="$c" stroke-width="2.2" stroke-linecap="round"/>';

String _sakura(num x, num y, num s, String ink) {
  final b = StringBuffer('<g transform="translate($x,$y) scale($s)">');
  for (final a in [0, 72, 144, 216, 288]) {
    b.write('<ellipse cx="0" cy="-7" rx="5.5" ry="7.5" fill="$ink" transform="rotate($a)"/>');
  }
  b.write('<circle r="2.6" fill="$_paper"/></g>');
  return b.toString();
}

String _ginkgo(num x, num y, num rot, num s, String ink) =>
    '<g transform="translate($x,$y) rotate($rot) scale($s)">'
    '<path d="M0 12 L-13 -6 A15 15 0 0 1 13 -6 Z" fill="none" stroke="$ink" stroke-width="2.4" stroke-linejoin="round"/>'
    '<path d="M0 12 V-4" stroke="$ink" stroke-width="2"/></g>';

String _mascot(int id, String ink) {
  const p = _paper;
  switch (id) {
    case 1:
      final b = StringBuffer('<g>');
      for (final a in [0, 72, 144, 216, 288]) {
        b.write('<ellipse cx="100" cy="66" rx="16" ry="22" fill="$ink" transform="rotate($a 100 92)"/>');
      }
      b.write('<circle cx="100" cy="92" r="20" fill="$p" stroke="$ink" stroke-width="3"/>');
      b.write(_face(100, 90, c: ink, gap: 8));
      b.write(_cap(100, 52, 0.95, ink));
      b.write('</g>');
      return b.toString();
    case 2:
      final b = StringBuffer('<g><line x1="100" y1="40" x2="100" y2="142" stroke="$ink" stroke-width="4" stroke-linecap="round"/>');
      for (final y in [58, 90, 122]) {
        b.write('<circle cx="100" cy="$y" r="19" fill="$ink" stroke="$p" stroke-width="2.5"/>');
      }
      for (final y in [58, 90, 122]) {
        b.write('<path d="M88 ${y - 8} Q92 ${y - 14} 98 ${y - 14}" fill="none" stroke="$p" stroke-width="2.4" stroke-linecap="round" opacity="0.8"/>');
      }
      b.write(_face(100, 92, gap: 8));
      b.write(_cap(100, 36, 0.7, ink));
      b.write('</g>');
      return b.toString();
    case 3:
      return '<g><rect x="66" y="92" width="68" height="36" rx="17" fill="$p" stroke="$ink" stroke-width="4"/>'
          '<path d="M60 96 Q100 56 140 96 Q100 106 60 96 Z" fill="$ink" stroke="$p" stroke-width="2" stroke-linejoin="round"/>'
          '<path d="M84 78 Q86 90 84 98 M100 74 Q102 88 100 100 M116 78 Q114 90 116 98" fill="none" stroke="$p" stroke-width="3" stroke-linecap="round"/>'
          '${_face(100, 112, c: ink, gap: 9)}${_cap(100, 60, 0.85, ink)}</g>';
    case 4:
      return '<g><polygon points="68,76 70,46 94,64" fill="$ink"/><polygon points="132,76 130,46 106,64" fill="$ink"/>'
          '<circle cx="100" cy="96" r="34" fill="$ink"/>'
          '<polygon points="74,70 75,56 86,65" fill="$p" opacity="0.55"/><polygon points="126,70 125,56 114,65" fill="$p" opacity="0.55"/>'
          '${_face(100, 96, gap: 12)}<path d="M97 104 L103 104 L100 108Z" fill="$p"/>'
          '<path d="M66 100 L82 103 M66 108 L82 107 M134 100 L118 103 M134 108 L118 107" stroke="$p" stroke-width="1.8" stroke-linecap="round"/>'
          '${_cap(100, 62, 0.95, ink)}</g>';
    case 5:
      return '<g><ellipse cx="86" cy="52" rx="9" ry="26" fill="$ink" transform="rotate(-8 86 52)"/>'
          '<ellipse cx="114" cy="52" rx="9" ry="26" fill="$ink" transform="rotate(8 114 52)"/>'
          '<ellipse cx="86" cy="54" rx="4" ry="18" fill="$p" opacity="0.55" transform="rotate(-8 86 52)"/>'
          '<ellipse cx="114" cy="54" rx="4" ry="18" fill="$p" opacity="0.55" transform="rotate(8 114 52)"/>'
          '<circle cx="100" cy="100" r="32" fill="$ink"/>${_face(100, 100, gap: 12)}${_cap(100, 72, 0.9, ink)}</g>';
    case 6:
      return '<g><path d="M100 128 L64 98 L66 56 L90 76 Q100 73 110 76 L134 56 L136 98 Z" fill="$ink" stroke-linejoin="round"/>'
          '<path d="M100 126 L72 100 Q100 114 128 100 Z" fill="$p"/><circle cx="100" cy="109" r="3.2" fill="$ink"/>'
          '<circle cx="86" cy="94" r="2.8" fill="$p"/>'
          '<path d="M110 94 Q114 90 118 94" fill="none" stroke="$p" stroke-width="2.2" stroke-linecap="round"/>'
          '${_cap(100, 68, 0.9, ink)}</g>';
    case 7:
      return '<g><circle cx="72" cy="64" r="12" fill="$ink"/><circle cx="128" cy="64" r="12" fill="$ink"/>'
          '<circle cx="100" cy="96" r="35" fill="$p" stroke="$ink" stroke-width="4"/>'
          '<ellipse cx="85" cy="96" rx="8.5" ry="11" fill="$ink" transform="rotate(20 85 96)"/>'
          '<ellipse cx="115" cy="96" rx="8.5" ry="11" fill="$ink" transform="rotate(-20 115 96)"/>'
          '<circle cx="86" cy="95" r="2.6" fill="$p"/>'
          '<path d="M110 95 Q115 90 120 95" fill="none" stroke="$p" stroke-width="2.2" stroke-linecap="round"/>'
          '<ellipse cx="100" cy="108" rx="5" ry="3.6" fill="$ink"/>'
          '<path d="M94 115 Q100 120 106 115" fill="none" stroke="$ink" stroke-width="2.2" stroke-linecap="round"/>'
          '${_cap(100, 62, 0.95, ink)}</g>';
    case 8:
      final pts = List.generate(10, (k) {
        final a = (-90 + k * 36) * math.pi / 180;
        final r = k.isOdd ? 22 : 46;
        return '${(100 + r * math.cos(a)).toStringAsFixed(1)},${(98 + r * math.sin(a)).toStringAsFixed(1)}';
      }).join(' ');
      return '<g><polygon points="$pts" fill="$ink" stroke="$ink" stroke-width="8" stroke-linejoin="round"/>'
          '${_face(100, 102, gap: 9)}${_cap(100, 52, 0.8, ink)}'
          '<circle cx="60" cy="52" r="2.5" fill="$ink"/><circle cx="142" cy="126" r="2.5" fill="$ink"/></g>';
    case 9:
      return '<g><circle cx="100" cy="94" r="36" fill="$ink"/>'
          '<circle cx="120" cy="112" r="6" fill="$p" opacity="0.25"/><circle cx="116" cy="76" r="4" fill="$p" opacity="0.25"/><circle cx="78" cy="112" r="3.5" fill="$p" opacity="0.25"/>'
          '${_face(100, 96, gap: 11)}${_cap(100, 60, 0.95, ink)}'
          '<circle cx="56" cy="70" r="2.5" fill="$ink"/><circle cx="148" cy="62" r="2.5" fill="$ink"/></g>';
    default:
      return '<g><circle cx="144" cy="54" r="11" fill="$ink"/>'
          '<path d="M42 130 L86 62 Q100 52 114 62 L158 130 Z" fill="$ink" stroke-linejoin="round"/>'
          '<path d="M86 62 Q100 52 114 62 L123 77 L112 72 L100 82 L88 72 L77 77 Z" fill="$p"/>'
          '${_face(100, 108, gap: 11)}${_cap(100, 50, 0.8, ink)}</g>';
  }
}

/// Stamp artwork (no text) as an SVG string, 200x200.
String badgeSvg(int id, Color color, {bool locked = false}) {
  final ink = locked ? '#B9AEB4' : _hex(color);
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">'
      '<circle cx="100" cy="100" r="95" fill="$_paper" stroke="$ink" stroke-width="4.5"/>'
      '<circle cx="100" cy="100" r="86" fill="none" stroke="$ink" stroke-width="1.6"/>'
      '${_sakura(52, 58, 1.15, ink)}${_sakura(148, 58, 1.15, ink)}'
      '${_ginkgo(46, 112, -18, 0.95, ink)}${_ginkgo(154, 112, 18, 0.95, ink)}'
      '${locked ? '<circle cx="100" cy="92" r="40" fill="$ink" opacity="0.35"/>' : _mascot(id, ink)}'
      '<circle cx="46" cy="160" r="17" fill="$_paper" stroke="$ink" stroke-width="2.4"/>'
      '</svg>';
}

/// Stamp-style badge medal (mockup artwork).
class BadgeMedal extends StatelessWidget {
  final BadgeDef badge;
  final double size;
  final bool locked;
  const BadgeMedal(this.badge, {super.key, this.size = 56, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final id = badgeDefs.indexOf(badge) + 1;
    final ink = locked ? const Color(0xFFB9AEB4) : badge.ink;
    final u = size / 200;
    final small = size < 60;
    return Opacity(
      opacity: locked ? .75 : 1,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(children: [
          SvgPicture.string(badgeSvg(id, badge.ink, locked: locked), width: size, height: size),
          if (locked)
            Positioned(
              left: 0, right: 0, top: 62 * u,
              child: Icon(Icons.lock_rounded, size: 40 * u, color: Colors.white),
            ),
          if (!small)
            Positioned(
              left: 44 * u, right: 44 * u, top: 138 * u,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(badge.jp,
                    maxLines: 1,
                    style: logoStyle(size: 19 * u, color: ink).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0)),
              ),
            ),
          if (!small)
            Positioned(
              left: 29 * u, top: 143 * u, width: 34 * u, height: 34 * u,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('LV', style: TextStyle(fontSize: 8 * u, fontWeight: FontWeight.w900, color: ink, height: 1)),
                Text('$id', style: TextStyle(fontSize: 15 * u, fontWeight: FontWeight.w900, color: ink, height: 1)),
              ]),
            ),
        ]),
      ),
    );
  }
}
