import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/services/export_service.dart';

void main() {
  test('export file is readable JSON with the original data', () {
    final text = encodeExport({'profile': {'name': 'ハナ'}, 'visits': [{'id': 'v1', 'billTotal': 2000}]});
    expect(text, contains('\n  '), reason: 'indented for people');
    final back = jsonDecode(text) as Map;
    expect((back['profile'] as Map)['name'], 'ハナ');
    expect(((back['visits'] as List).single as Map)['billTotal'], 2000);
  });
}
