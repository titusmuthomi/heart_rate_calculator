/// Formulas for estimating maximum heart rate.
enum MaxHrFormula {
  classic('Classic', '220 - age'),
  tanaka('Tanaka', '208 - 0.7 x age'),
  gulati('Gulati', '206 - 0.88 x age (women)');

  const MaxHrFormula(this.shortName, this.description);

  final String shortName;
  final String description;

  int maxHr(int age) => switch (this) {
        MaxHrFormula.classic => 220 - age,
        MaxHrFormula.tanaka => (208 - 0.7 * age).round(),
        MaxHrFormula.gulati => (206 - 0.88 * age).round(),
      };
}

/// A heart rate training zone, in beats per minute.
class Zone {
  const Zone(this.index, this.name, this.hint, this.lowPct, this.highPct,
      this.low, this.high);

  /// 0-based position (zone 1 has index 0).
  final int index;
  final String name;
  final String hint;
  final int lowPct;
  final int highPct;
  final int low;
  final int high;
}

const _zoneDefs = <(String, String, int, int)>[
  ('Zone 1 - Very light', 'Warm-up and recovery', 50, 60),
  ('Zone 2 - Light', 'Fat burning, easy endurance', 60, 70),
  ('Zone 3 - Moderate', 'Aerobic fitness', 70, 80),
  ('Zone 4 - Hard', 'Threshold, race pace', 80, 90),
  ('Zone 5 - Maximum', 'Short all-out efforts', 90, 100),
];

/// Max HR using the common 220 - age formula.
int maxHeartRate(int age) => MaxHrFormula.classic.maxHr(age);

/// Zones as a percentage of max heart rate.
List<Zone> percentMaxZones(int maxHr) => [
      for (var i = 0; i < _zoneDefs.length; i++)
        Zone(
          i,
          _zoneDefs[i].$1,
          _zoneDefs[i].$2,
          _zoneDefs[i].$3,
          _zoneDefs[i].$4,
          (maxHr * _zoneDefs[i].$3 / 100).round(),
          (maxHr * _zoneDefs[i].$4 / 100).round(),
        ),
    ];

/// Karvonen: target = (max - resting) * intensity + resting.
List<Zone> karvonenZones(int maxHr, int restingHr) {
  final reserve = maxHr - restingHr;
  int at(int pct) => (reserve * pct / 100 + restingHr).round();
  return [
    for (var i = 0; i < _zoneDefs.length; i++)
      Zone(i, _zoneDefs[i].$1, _zoneDefs[i].$2, _zoneDefs[i].$3,
          _zoneDefs[i].$4, at(_zoneDefs[i].$3), at(_zoneDefs[i].$4)),
  ];
}

/// The zone containing [bpm]; null if below zone 1. Above the top zone
/// returns the top zone.
Zone? zoneForBpm(int bpm, List<Zone> zones) {
  if (bpm < zones.first.low) return null;
  for (final z in zones) {
    if (bpm <= z.high) return z;
  }
  return zones.last;
}

/// Error for the age field, or null if valid.
String? validateAge(String text) {
  final t = text.trim();
  if (t.isEmpty) return 'Enter your age';
  final v = int.tryParse(t);
  if (v == null) return 'Whole numbers only';
  if (v < 10 || v > 100) return 'Age must be between 10 and 100';
  return null;
}

/// Error for the optional resting HR field, or null if empty/valid.
String? validateResting(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = int.tryParse(t);
  if (v == null) return 'Whole numbers only';
  if (v < 30 || v > 120) return 'Resting HR must be between 30 and 120';
  return null;
}

/// Error for the optional current pulse field, or null if empty/valid.
String? validatePulse(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = int.tryParse(t);
  if (v == null) return 'Whole numbers only';
  if (v < 30 || v > 250) return 'Pulse must be between 30 and 250';
  return null;
}
