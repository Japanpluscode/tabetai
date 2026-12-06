import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'theme.dart';

/// Built-in avatars. The stored value is the key (users/{uid}.avatar).
const avatarKeys = ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8'];
const _emoji = {'a1': '🍣', 'a2': '🍜', 'a3': '🍙', 'a4': '🍱', 'a5': '🍛', 'a6': '🍡', 'a7': '🥟', 'a8': '🍵'};

/// Emoji for [key], or null when none is chosen (the UI then shows the name initial).
String? avatarEmoji(String key) => _emoji[key];

/// Round profile picture with the pink ring: uploaded photo, built-in emoji, or the default silhouette.
final _decoded = <String, Uint8List>{};

class UserAvatar extends StatelessWidget {
  final String avatar;
  final double radius;
  const UserAvatar({super.key, required this.avatar, this.radius = 24});
  @override
  Widget build(BuildContext context) {
    final inner = radius - 3;
    final emoji = avatarEmoji(avatar);
    final Widget face;
    if (avatar.startsWith('data:image')) {
      final bytes = _decoded.putIfAbsent(avatar, () => base64Decode(avatar.substring(avatar.indexOf(',') + 1)));
      face = ClipOval(child: Image.memory(bytes, width: inner * 2, height: inner * 2, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => _silhouette(inner)));
    } else if (avatar.startsWith('http')) {
      face = ClipOval(
        child: Image.network(avatar, width: inner * 2, height: inner * 2, fit: BoxFit.cover,
            loadingBuilder: (c, child, p) => p == null ? child : SizedBox(width: inner * 2, height: inner * 2, child: Center(child: SizedBox(width: inner * .8, height: inner * .8, child: const CircularProgressIndicator(strokeWidth: 2, color: T.pink)))),
            errorBuilder: (_, __, ___) => _silhouette(inner)),
      );
    } else if (emoji != null) {
      face = CircleAvatar(radius: inner, backgroundColor: const Color(0xFFF2DDEA), child: Text(emoji, style: TextStyle(fontSize: inner * .9)));
    } else {
      face = _silhouette(inner);
    }
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: T.pink),
      child: face,
    );
  }

  Widget _silhouette(double r) => CircleAvatar(radius: r, backgroundColor: const Color(0xFF4A4A4A), child: Icon(Icons.person, size: r * 1.2, color: const Color(0xFFBDBDBD)));
}

/// Crops the middle square of any picked photo, shrinks it to 256 px and returns a PNG data URL
/// (about 100 KB, small enough to live inside the profile document whatever the original size or format).
Future<String> avatarDataUrl(Uint8List original) async {
  final codec = await ui.instantiateImageCodec(original, targetWidth: 256);
  final img = (await codec.getNextFrame()).image;
  final side = img.width < img.height ? img.width : img.height;
  final src = ui.Rect.fromLTWH((img.width - side) / 2, (img.height - side) / 2, side.toDouble(), side.toDouble());
  final rec = ui.PictureRecorder();
  ui.Canvas(rec).drawImageRect(img, src, const ui.Rect.fromLTWH(0, 0, 256, 256), ui.Paint()..filterQuality = ui.FilterQuality.high);
  final square = await rec.endRecording().toImage(256, 256);
  final png = await square.toByteData(format: ui.ImageByteFormat.png);
  if (png == null) throw StateError('could not read the photo');
  return 'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}';
}
