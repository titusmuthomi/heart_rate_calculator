import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heart_rate_calculator/main.dart';
import 'package:heart_rate_calculator/zones.dart';

void main() {
  test('max HR and Karvonen', () {
    expect(maxHeartRate(30), 190);
    final z = karvonenZones(190, 60);
    expect(z.first.low, 125); // 130*0.5+60
    expect(z.last.high, 190);
  });

  testWidgets('shows max heart rate for default age', (tester) async {
    await tester.pumpWidget(const HeartRateApp());
    expect(find.text('Max heart rate: 190 bpm'), findsOneWidget);
    expect(find.byKey(const Key('maxHr')), findsOneWidget);
  });
}
