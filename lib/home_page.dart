import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'calculator_page.dart';
import 'history.dart';
import 'history_page.dart';
import 'store.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.prefs,
    required this.themeMode,
    required this.onCycleTheme,
  });

  final SharedPreferences prefs;
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final ListStore<Calculation> _store = ListStore(
    prefs: widget.prefs,
    key: 'history',
    fromJson: Calculation.fromJson,
    toJson: (e) => e.toJson(),
  );
  late List<Calculation> _history = _store.load();
  int _tab = 0;
  int _seq = 0;
  Calculation? _opened;

  void _add(Calculation c) {
    setState(() => _history = [c, ..._history]);
    _store.save(_history);
  }

  void _delete(int i) {
    setState(() => _history = [..._history]..removeAt(i));
    _store.save(_history);
  }

  void _open(Calculation c) => setState(() {
        _opened = c;
        _seq++;
        _tab = 0;
      });

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved calculations will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-clear'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _history = []);
      await _store.save(_history);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Heart Rate Zones' : 'History'),
        actions: [
          if (_tab == 1 && _history.isNotEmpty)
            IconButton(
              key: const Key('clear'),
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _confirmClear,
            ),
          ThemeToggleButton(
              mode: widget.themeMode, onPressed: widget.onCycleTheme),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          CalculatorPage(
            key: ValueKey(_seq),
            initial: _opened,
            onSave: _add,
          ),
          HistoryPage(entries: _history, onDelete: _delete, onOpen: _open),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            key: Key('nav-calc'),
            icon: Icon(Icons.favorite),
            label: 'Zones',
          ),
          NavigationDestination(
            key: Key('nav-history'),
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
