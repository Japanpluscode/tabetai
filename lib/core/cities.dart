import 'dart:math' as math;

/// Cities the app knows (name, latitude, longitude). Used to turn a GPS fix into a city, offline.
const cityCoords = <String, (double, double)>{
  'Tokyo': (35.68, 139.76),
  'Osaka': (34.69, 135.50),
  'Kyoto': (35.01, 135.77),
  'Yokohama': (35.44, 139.64),
  'Nagoya': (35.18, 136.91),
  'Sapporo': (43.06, 141.35),
  'Fukuoka': (33.59, 130.40),
  'Kobe': (34.69, 135.20),
  'Sendai': (38.27, 140.87),
  'Akita': (39.72, 140.10),
  'Hiroshima': (34.39, 132.46),
  'Naha': (26.21, 127.68),
  'Saitama': (35.86, 139.65),
  'Chiba': (35.61, 140.12),
  'Kawasaki': (35.53, 139.70),
  'Nara': (34.69, 135.80),
  'Kanazawa': (36.56, 136.66),
  'Niigata': (37.92, 139.04),
  'Shizuoka': (34.98, 138.38),
  'Okayama': (34.66, 133.93),
  'Kumamoto': (32.80, 130.71),
  'Kagoshima': (31.60, 130.56),
  'Matsuyama': (33.84, 132.77),
  'Nagano': (36.65, 138.18),
  'Takamatsu': (34.34, 134.05),
};

final cityOptions = cityCoords.keys.toList();

double _km(double la1, double lo1, double la2, double lo2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLa = rad(la2 - la1), dLo = rad(lo2 - lo1);
  final a = math.pow(math.sin(dLa / 2), 2) + math.cos(rad(la1)) * math.cos(rad(la2)) * math.pow(math.sin(dLo / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// The known city closest to a position.
String nearestCity(double lat, double lng) {
  String best = cityCoords.keys.first;
  var bestKm = double.infinity;
  cityCoords.forEach((name, c) {
    final d = _km(lat, lng, c.$1, c.$2);
    if (d < bestKm) {
      bestKm = d;
      best = name;
    }
  });
  return best;
}

/// Prefecture of each known city (shown under the city name when choosing one).
const cityPrefecture = <String, String>{
  'Tokyo': 'Tokyo', 'Osaka': 'Osaka', 'Kyoto': 'Kyoto', 'Yokohama': 'Kanagawa', 'Nagoya': 'Aichi',
  'Sapporo': 'Hokkaido', 'Fukuoka': 'Fukuoka', 'Kobe': 'Hyogo', 'Sendai': 'Miyagi', 'Akita': 'Akita',
  'Hiroshima': 'Hiroshima', 'Naha': 'Okinawa', 'Saitama': 'Saitama', 'Chiba': 'Chiba', 'Kawasaki': 'Kanagawa',
  'Nara': 'Nara', 'Kanazawa': 'Ishikawa', 'Niigata': 'Niigata', 'Shizuoka': 'Shizuoka', 'Okayama': 'Okayama',
  'Kumamoto': 'Kumamoto', 'Kagoshima': 'Kagoshima', 'Matsuyama': 'Ehime', 'Nagano': 'Nagano', 'Takamatsu': 'Kagawa',
};
