import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heart_rate_calculator/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(HeartRateApp(prefs: prefs));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('shows max heart rate and five zones for default age',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('Max heart rate: 190 bpm'), findsOneWidget);
    expect(find.text('Zones are a percentage of max HR'), findsOneWidget);
    expect(find.byKey(const Key('zone-strip')), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      expect(find.byKey(Key('zone-$i')), findsOneWidget);
    }
    expect(find.text('95-114 bpm'), findsOneWidget);
  });

  testWidgets('resting HR switches to Karvonen zones', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('resting')), '60');
    await tester.pump();
    expect(find.textContaining('Karvonen'), findsOneWidget);
    expect(find.text('125-138 bpm'), findsOneWidget);
  });

  testWidgets('invalid inputs show errors', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('age')), '5');
    await tester.pump();
    expect(find.text('Age must be between 10 and 100'), findsOneWidget);
    expect(find.text('Enter a valid age to see your zones'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('age')), '30');
    await tester.enterText(find.byKey(const Key('resting')), '20');
    await tester.pump();
    expect(find.text('Resting HR must be between 30 and 120'), findsOneWidget);
    final save = tester.widget<ButtonStyleButton>(find.byKey(const Key('save')));
    expect(save.onPressed, isNull);

    await tester.enterText(find.byKey(const Key('resting')), '119');
    await tester.enterText(find.byKey(const Key('age')), '90'); // max 130
    await tester.pump();
    expect(find.text('Max heart rate: 130 bpm'), findsOneWidget);
    expect(find.text('Resting HR must be below max HR'), findsNothing);
  });

  testWidgets('formula selection changes max HR', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Tanaka'));
    await tester.pump();
    expect(find.text('Max heart rate: 187 bpm'), findsOneWidget);
  });

  testWidgets('pulse check reports the zone', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('pulse')), '150');
    await tester.pump();
    expect(find.text('150 bpm is in Zone 3 - Moderate'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pulse')), '60');
    await tester.pump();
    expect(find.text('60 bpm is below Zone 1'), findsOneWidget);
  });

  testWidgets('save, persist, reopen and delete from history', (tester) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('save')));
    await tester.pump();
    expect(prefs.getString('history'), contains('"maxHr":190'));

    await tester.tap(find.byKey(const Key('nav-history')));
    await tester.pumpAndSettle();
    expect(find.text('Age 30 · max 190 bpm'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history-0')));
    await tester.pumpAndSettle();
    expect(find.text('Max heart rate: 190 bpm'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-history')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-0')));
    await tester.pumpAndSettle();
    expect(find.text('No saved calculations yet'), findsOneWidget);
  });

  testWidgets('theme toggle persists', (tester) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('theme')));
    await tester.pump();
    expect(prefs.getString('theme_mode'), 'light');
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets('zone strip has a semantic description', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.bySemanticsLabel(RegExp('Training zones: zone 1 95 to 114')),
        findsOneWidget);
    handle.dispose();
  });
}
