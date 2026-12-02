import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(HeartRateApp(prefs: prefs));
}

class HeartRateApp extends StatefulWidget {
  const HeartRateApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<HeartRateApp> createState() => _HeartRateAppState();
}

class _HeartRateAppState extends State<HeartRateApp> {
  late ThemeMode _mode = themeModeFromName(widget.prefs.getString(kThemeKey));

  void _cycleTheme() {
    final next = nextThemeMode(_mode);
    setState(() => _mode = next);
    widget.prefs.setString(kThemeKey, next.name);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heart Rate Zones',
      theme: buildTheme(Colors.red, Brightness.light),
      darkTheme: buildTheme(Colors.red, Brightness.dark),
      themeMode: _mode,
      home: HomeShell(
        prefs: widget.prefs,
        themeMode: _mode,
        onCycleTheme: _cycleTheme,
      ),
    );
  }
}
