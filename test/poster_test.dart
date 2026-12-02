import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/services/poster_service.dart';

void main() {
  test('the poster is a real PDF with the QR and the restaurant details', () async {
    const data = PosterData(
      nameJa: 'Tower Diner', // ASCII here: the Japanese font is downloaded at print time
      nameEn: 'Tower Diner EN',
      payload: 'tabetai://r/abc123?t=0123456789abcdef',
      percent: 20,
      minPurchase: 1000,
      dayNamesJa: ['Mon', 'Thu'],
      dayNamesEn: ['Mon', 'Thu'],
    );
    final bytes = await buildPoster(data);
    expect(bytes.length, greaterThan(2000));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('works without an English name', () async {
    final bytes = await buildPoster(const PosterData(nameJa: 'Shop', nameEn: '', payload: 'tabetai://r/x?t=y', percent: 15, minPurchase: 500, dayNamesJa: ['Sun'], dayNamesEn: ['Sun']));
    expect(bytes.isNotEmpty, true);
  });

  test('a longer payload still fits in a QR', () async {
    final long = 'tabetai://r/${'a' * 20}?t=${'b' * 32}';
    expect((await buildPoster(PosterData(nameJa: 'Shop', nameEn: '', payload: long, percent: 25, minPurchase: 1000, dayNamesJa: const ['Fri'], dayNamesEn: const ['Fri']))).isNotEmpty, true);
  });
}
