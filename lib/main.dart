import 'package:flutter/material.dart';

import 'zones.dart';

void main() => runApp(const HeartRateApp());

class HeartRateApp extends StatelessWidget {
  const HeartRateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart Rate Zones',
      theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _age = TextEditingController(text: '30');
  final _resting = TextEditingController();

  @override
  void dispose() {
    _age.dispose();
    _resting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final age = int.tryParse(_age.text);
    final resting = int.tryParse(_resting.text);
    final validAge = age != null && age > 0 && age < 120;
    final maxHr = validAge ? maxHeartRate(age) : null;
    final useKarvonen =
        maxHr != null && resting != null && resting > 0 && resting < maxHr;

    return Scaffold(
      appBar: AppBar(title: const Text('Heart Rate Zones')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _age,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Age (years)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _resting,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Resting heart rate (optional, bpm)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          if (maxHr == null)
            const Text('Enter a valid age')
          else ...[
            Text(
              'Max heart rate: $maxHr bpm',
              key: const Key('maxHr'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(useKarvonen
                ? 'Zones (Karvonen, using resting HR)'
                : 'Zones (% of max HR)'),
            for (final z in useKarvonen
                ? karvonenZones(maxHr, resting)
                : percentMaxZones(maxHr))
              ListTile(
                title: Text(z.name),
                subtitle: Text('${z.lowPct}-${z.highPct}%'),
                trailing: Text('${z.low}-${z.high} bpm'),
              ),
          ],
        ],
      ),
    );
  }
}
