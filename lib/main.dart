import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'alarm.dart';
import 'screens/alarm_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/clock_screen.dart';
import 'screens/ring_screen.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'الساعة والحاسبة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _alarms = AlarmController();
  late final Timer _checker;
  int _tab = 1;
  bool _ringing = false;
  final List<Alarm> _queue = [];

  @override
  void initState() {
    super.initState();
    _alarms.load();
    // Check once a second whether an alarm is due, whatever tab is open.
    _checker = Timer.periodic(const Duration(seconds: 1), (_) {
      _queue.addAll(_alarms.due(DateTime.now()));
      _ringNext();
    });
  }

  Future<void> _ringNext() async {
    if (_ringing || _queue.isEmpty || !mounted) return;
    _ringing = true;
    final alarm = _queue.removeAt(0);
    await Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => RingScreen(
        alarm: alarm,
        onSnooze: () {
          final t = DateTime.now().add(const Duration(minutes: 5));
          final label = alarm.label.isEmpty ? 'غفوة' : '${alarm.label} (غفوة)';
          _alarms.add(t.hour, t.minute, label: label);
        },
      ),
    ));
    _ringing = false;
    _ringNext();
  }

  @override
  void dispose() {
    _checker.cancel();
    _alarms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const CalculatorScreen(),
          const ClockScreen(),
          AlarmScreen(controller: _alarms),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'الحاسبة',
          ),
          NavigationDestination(
            icon: Icon(Icons.access_time),
            selectedIcon: Icon(Icons.access_time_filled),
            label: 'الساعة',
          ),
          NavigationDestination(
            icon: Icon(Icons.alarm_outlined),
            selectedIcon: Icon(Icons.alarm),
            label: 'المنبه',
          ),
        ],
      ),
    );
  }
}
