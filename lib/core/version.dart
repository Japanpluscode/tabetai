/// True when [current] is older than [minimum]. Versions look like 1.2.3 (build suffix ignored).
bool isOlderVersion(String current, String minimum) {
  List<int> parse(String v) => v.split('+').first.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  final a = parse(current), b = parse(minimum);
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}
