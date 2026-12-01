import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'history.dart';
import 'theme.dart';
import 'zones.dart';

const zoneColors = <Color>[
  Color(0xFF90A4AE),
  Color(0xFF66BB6A),
  Color(0xFFFFCA28),
  Color(0xFFFF9800),
  Color(0xFFE53935),
];

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.onSave, this.initial});

  final void Function(Calculation c) onSave;

  /// Optional values to start from (e.g. a saved calculation).
  final Calculation? initial;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final _age =
      TextEditingController(text: '${widget.initial?.age ?? 30}');
  late final _resting =
      TextEditingController(text: '${widget.initial?.resting ?? ''}');
  final _pulse = TextEditingController();
  late MaxHrFormula _formula = widget.initial?.formula ?? MaxHrFormula.classic;

  @override
  void dispose() {
    _age.dispose();
    _resting.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _numberField(
    Key key,
    TextEditingController c,
    String label,
    String? error,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: key,
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: label,
            errorText: error,
            border: kFieldBorder,
          ),
          onChanged: (_) => setState(() {}),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ageError = validateAge(_age.text);
    var restingError = validateResting(_resting.text);
    final pulseError = validatePulse(_pulse.text);
    final age = ageError == null ? int.parse(_age.text.trim()) : null;
    final maxHr = age == null ? null : _formula.maxHr(age);

    int? resting;
    if (restingError == null && _resting.text.trim().isNotEmpty) {
      resting = int.parse(_resting.text.trim());
      if (maxHr != null && resting >= maxHr) {
        restingError = 'Resting HR must be below max HR';
        resting = null;
      }
    }

    final zones = maxHr == null
        ? null
        : (resting != null
            ? karvonenZones(maxHr, resting)
            : percentMaxZones(maxHr));
    final pulse = pulseError == null && _pulse.text.trim().isNotEmpty
        ? int.parse(_pulse.text.trim())
        : null;
    final pulseZone = (pulse != null && zones != null)
        ? zoneForBpm(pulse, zones)
        : null;
    final canSave = maxHr != null && restingError == null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _numberField(const Key('age'), _age, 'Age (years)', ageError),
        _numberField(const Key('resting'), _resting,
            'Resting heart rate (optional, bpm)', restingError),
        SegmentedButton<MaxHrFormula>(
          key: const Key('formula'),
          segments: [
            for (final f in MaxHrFormula.values)
              ButtonSegment(value: f, label: Text(f.shortName)),
          ],
          selected: {_formula},
          onSelectionChanged: (s) => setState(() => _formula = s.first),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Formula: ${_formula.description}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (maxHr == null)
          const Text('Enter a valid age to see your zones')
        else ...[
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Max heart rate: $maxHr bpm',
                    key: const Key('maxHr'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resting != null
                        ? 'Zones use the Karvonen method (resting $resting bpm)'
                        : 'Zones are a percentage of max HR',
                    key: const Key('method'),
                  ),
                  const SizedBox(height: 12),
                  ZoneStrip(zones: zones!),
                ],
              ),
            ),
          ),
          for (final z in zones!)
            ListTile(
              key: Key('zone-${z.index}'),
              leading: CircleAvatar(
                backgroundColor: zoneColors[z.index],
                radius: 10,
              ),
              title: Text(z.name),
              subtitle: Text('${z.lowPct}-${z.highPct}% · ${z.hint}'),
              trailing: Text(
                '${z.low}-${z.high} bpm',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          const Divider(),
          _numberField(const Key('pulse'), _pulse,
              'Check a pulse (optional, bpm)', pulseError),
          if (pulse != null)
            Text(
              pulseZone == null
                  ? '$pulse bpm is below Zone 1'
                  : '$pulse bpm is in ${pulseZone.name}',
              key: const Key('pulse-result'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('save'),
            onPressed: canSave
                ? () {
                    widget.onSave(Calculation(
                      age: age!,
                      resting: resting,
                      formula: _formula,
                      maxHr: maxHr,
                      time: DateTime.now(),
                    ));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                          const SnackBar(content: Text('Saved to history')));
                  }
                : null,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Save to history'),
          ),
          const SizedBox(height: 8),
          Text(
            'Estimates only, not medical advice.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// A horizontal band showing each zone's share of the bpm range.
class ZoneStrip extends StatelessWidget {
  const ZoneStrip({super.key, required this.zones});

  final List<Zone> zones;

  @override
  Widget build(BuildContext context) {
    final label = 'Training zones: ${[
      for (final z in zones) 'zone ${z.index + 1} ${z.low} to ${z.high} bpm',
    ].join(', ')}';
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: ClipRRect(
      key: const Key('zone-strip'),
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 32,
        child: Row(
          children: [
            for (final z in zones)
              Expanded(
                flex: (z.high - z.low) < 1 ? 1 : z.high - z.low,
                child: Container(
                  color: zoneColors[z.index],
                  alignment: Alignment.center,
                  child: Text(
                    'Z${z.index + 1}',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
      ),
    );
  }
}
