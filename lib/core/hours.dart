import 'package:flutter/material.dart';

/// One weekday in the opening-hours editor (0 = Sunday ... 6 = Saturday).
class DayHours {
  bool open;
  TimeOfDay from, to;
  DayHours({this.open = true, this.from = const TimeOfDay(hour: 11, minute: 0), this.to = const TimeOfDay(hour: 22, minute: 0)});
}

String fmtTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseTime(String s) {
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

List<DayHours> defaultHours() => List.generate(7, (_) => DayHours());

/// Server format: {"0": [{"open": "11:00", "close": "22:00"}], ...}. A closed day is left out.
/// An EMPTY map means "always open" on the server, so the form refuses all-closed (see [hasOpenDay]).
Map<String, dynamic> hoursToMap(List<DayHours> days) => {
      for (var i = 0; i < 7; i++)
        if (days[i].open) '$i': [{'open': fmtTime(days[i].from), 'close': fmtTime(days[i].to)}],
    };

bool hasOpenDay(List<DayHours> days) => days.any((d) => d.open);

/// Reads the server format back. Only the first range of a day is editable.
List<DayHours> hoursFromMap(Map<String, dynamic> m) {
  if (m.isEmpty) return defaultHours();
  return List.generate(7, (i) {
    final r = (m['$i'] as List?)?.cast<Map>();
    if (r == null || r.isEmpty) return DayHours(open: false);
    return DayHours(from: parseTime(r.first['open'] as String), to: parseTime(r.first['close'] as String));
  });
}
