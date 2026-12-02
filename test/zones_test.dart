import 'package:flutter_test/flutter_test.dart';
import 'package:heart_rate_calculator/history.dart';
import 'package:heart_rate_calculator/store.dart';
import 'package:heart_rate_calculator/zones.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('max HR formulas', () {
    expect(maxHeartRate(30), 190);
    expect(MaxHrFormula.classic.maxHr(40), 180);
    expect(MaxHrFormula.tanaka.maxHr(40), 180); // 208 - 28
    expect(MaxHrFormula.gulati.maxHr(50), 162); // 206 - 44
  });

  test('percent-of-max zones', () {
    final z = percentMaxZones(200);
    expect(z, hasLength(5));
    expect(z.first.low, 100);
    expect(z.first.high, 120);
    expect(z.last.low, 180);
    expect(z.last.high, 200);
  });

  test('Karvonen zones', () {
    final z = karvonenZones(190, 60); // reserve 130
    expect(z.first.low, 125);
    expect(z[2].low, 151); // 91 + 60
    expect(z[2].high, 164); // 104 + 60
    expect(z.last.high, 190);
  });

  test('zoneForBpm', () {
    final z = percentMaxZones(200);
    expect(zoneForBpm(90, z), isNull);
    expect(zoneForBpm(100, z)!.index, 0);
    expect(zoneForBpm(121, z)!.index, 1);
    expect(zoneForBpm(199, z)!.index, 4);
    expect(zoneForBpm(230, z)!.index, 4);
  });

  test('validators', () {
    expect(validateAge(''), isNotNull);
    expect(validateAge('abc'), 'Whole numbers only');
    expect(validateAge('5'), isNotNull);
    expect(validateAge('101'), isNotNull);
    expect(validateAge('30'), isNull);
    expect(validateResting(''), isNull);
    expect(validateResting('20'), isNotNull);
    expect(validateResting('60'), isNull);
    expect(validatePulse(''), isNull);
    expect(validatePulse('300'), isNotNull);
    expect(validatePulse('140'), isNull);
  });

  test('calculations persist and corrupt data is ignored', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ListStore<Calculation>(
      prefs: prefs,
      key: 'h',
      fromJson: Calculation.fromJson,
      toJson: (c) => c.toJson(),
    );
    final c = Calculation(
      age: 30,
      resting: 60,
      formula: MaxHrFormula.tanaka,
      maxHr: 187,
      time: DateTime(2026, 1, 2, 3, 4),
    );
    await store.save([c]);
    final back = store.load().single;
    expect(back.resting, 60);
    expect(back.formula, MaxHrFormula.tanaka);
    expect(back.title, 'Age 30 · max 187 bpm');
    expect(back.subtitle, contains('Karvonen, resting 60'));

    await prefs.setString('h', 'garbage');
    expect(store.load(), isEmpty);
  });
}
