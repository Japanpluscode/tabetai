/// All product rules use Japan time (blueprint: Asia/Tokyo). Display helpers only; the server decides.
DateTime toJst(DateTime t) => t.toUtc().add(const Duration(hours: 9));
DateTime jstNow() => toJst(DateTime.now());
