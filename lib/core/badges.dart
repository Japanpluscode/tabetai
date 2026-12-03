import 'package:flutter/material.dart';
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

/// Round stamp-style medal (simplified from the mockup artwork).
class BadgeMedal extends StatelessWidget {
  final BadgeDef badge;
  final double size;
  final bool locked;
  const BadgeMedal(this.badge, {super.key, this.size = 56, this.locked = false});
  @override
  Widget build(BuildContext context) {
    final c = locked ? const Color(0xFFD9CBD3) : badge.ink;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: c, width: size * .045),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * .82,
        height: size * .82,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.withValues(alpha: .5), width: 1)),
        alignment: Alignment.center,
        child: Padding(
          padding: EdgeInsets.all(size * .08),
          child: Text(locked ? '🔒' : badge.jp,
              textAlign: TextAlign.center,
              style: logoStyle(size: locked ? size * .3 : size * .15, color: c).copyWith(letterSpacing: 0, height: 1.1)),
        ),
      ),
    );
  }
}
