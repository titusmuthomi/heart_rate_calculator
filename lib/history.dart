import 'theme.dart';
import 'zones.dart';

class Calculation {
  const Calculation({
    required this.age,
    required this.resting,
    required this.formula,
    required this.maxHr,
    required this.time,
  });

  final int age;
  final int? resting;
  final MaxHrFormula formula;
  final int maxHr;
  final DateTime time;

  String get title => 'Age $age · max $maxHr bpm';

  String get subtitle {
    final method = resting == null ? '% of max' : 'Karvonen, resting $resting';
    return '${formula.shortName} · $method · ${formatTimestamp(time)}';
  }

  Map<String, dynamic> toJson() => {
        'age': age,
        'resting': resting,
        'formula': formula.name,
        'maxHr': maxHr,
        'time': time.toIso8601String(),
      };

  factory Calculation.fromJson(Map<String, dynamic> j) => Calculation(
        age: j['age'] as int,
        resting: j['resting'] as int?,
        formula: MaxHrFormula.values.firstWhere(
          (f) => f.name == j['formula'],
          orElse: () => MaxHrFormula.classic,
        ),
        maxHr: j['maxHr'] as int,
        time: DateTime.parse(j['time'] as String),
      );
}
