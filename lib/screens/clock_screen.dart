import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alarm.dart';

const _days = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String formatDate(DateTime d) =>
    '${_days[d.weekday - 1]}، ${d.day} ${_months[d.month - 1]} ${d.year}';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  DateTime _now = DateTime.now();
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final seconds = _now.second.toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 280,
                  child: CustomPaint(
                    painter: _AnalogClockPainter(_now, scheme.primary),
                  ),
                ),
                const SizedBox(height: 32),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatTime(_now.hour, _now.minute).split(' ').first,
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        ':$seconds',
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _now.hour < 12 ? 'ص' : 'م',
                        style: TextStyle(fontSize: 28, color: scheme.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatDate(_now),
                  style: const TextStyle(fontSize: 20, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  _AnalogClockPainter(this.time, this.accent);

  final DateTime time;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;

    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF1C1C1E));

    // Hour and minute ticks.
    for (var i = 0; i < 60; i++) {
      final isHour = i % 5 == 0;
      final angle = i * 2 * math.pi / 60;
      final outer = radius * 0.94;
      final inner = radius * (isHour ? 0.82 : 0.89);
      canvas.drawLine(
        center + Offset(math.sin(angle), -math.cos(angle)) * inner,
        center + Offset(math.sin(angle), -math.cos(angle)) * outer,
        Paint()
          ..color = isHour ? Colors.white : Colors.white38
          ..strokeWidth = isHour ? 3 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    void hand(double fraction, double length, double width, Color color) {
      final angle = fraction * 2 * math.pi;
      canvas.drawLine(
        center,
        center + Offset(math.sin(angle), -math.cos(angle)) * radius * length,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final s = time.second;
    final m = time.minute + s / 60;
    final h = time.hour % 12 + m / 60;
    hand(h / 12, 0.5, 7, Colors.white);
    hand(m / 60, 0.72, 5, Colors.white);
    hand(s / 60, 0.8, 2, accent);
    canvas.drawCircle(center, 6, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_AnalogClockPainter old) => old.time != time;
}
