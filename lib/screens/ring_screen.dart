import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../alarm.dart';

/// Full-screen page shown while an alarm is ringing.
class RingScreen extends StatefulWidget {
  const RingScreen({super.key, required this.alarm, required this.onSnooze});

  final Alarm alarm;
  final VoidCallback onSnooze;

  @override
  State<RingScreen> createState() => _RingScreenState();
}

class _RingScreenState extends State<RingScreen> {
  final _player = AudioPlayer();
  Timer? _vibration;

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.loop);
    _player.play(AssetSource('alarm.wav'));
    _vibration = Timer.periodic(
      const Duration(milliseconds: 800),
      (_) => HapticFeedback.vibrate(),
    );
  }

  @override
  void dispose() {
    _vibration?.cancel();
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Spacer(),
                Icon(Icons.alarm, size: 96, color: scheme.primary),
                const SizedBox(height: 24),
                Text(
                  widget.alarm.timeText,
                  style: const TextStyle(fontSize: 64, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.alarm.label.isEmpty ? 'المنبه' : widget.alarm.label,
                  style: const TextStyle(fontSize: 24, color: Colors.white70),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: OutlinedButton(
                    onPressed: () {
                      widget.onSnooze();
                      Navigator.pop(context);
                    },
                    child: const Text('غفوة ٥ دقائق',
                        style: TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إيقاف', style: TextStyle(fontSize: 22)),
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
