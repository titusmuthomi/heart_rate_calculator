/// A heart rate training zone, in beats per minute.
class Zone {
  const Zone(this.name, this.lowPct, this.highPct, this.low, this.high);

  final String name;
  final int lowPct;
  final int highPct;
  final int low;
  final int high;
}

const _zoneDefs = <(String, int, int)>[
  ('Zone 1 - Very light', 50, 60),
  ('Zone 2 - Light', 60, 70),
  ('Zone 3 - Moderate', 70, 80),
  ('Zone 4 - Hard', 80, 90),
  ('Zone 5 - Maximum', 90, 100),
];

/// Max HR using the common 220 - age formula.
int maxHeartRate(int age) => 220 - age;

/// Zones as a percentage of max heart rate.
List<Zone> percentMaxZones(int maxHr) => [
      for (final (name, lo, hi) in _zoneDefs)
        Zone(name, lo, hi, (maxHr * lo / 100).round(), (maxHr * hi / 100).round()),
    ];

/// Karvonen: target = (max - resting) * intensity + resting.
List<Zone> karvonenZones(int maxHr, int restingHr) {
  final reserve = maxHr - restingHr;
  int at(int pct) => (reserve * pct / 100 + restingHr).round();
  return [
    for (final (name, lo, hi) in _zoneDefs) Zone(name, lo, hi, at(lo), at(hi)),
  ];
}
