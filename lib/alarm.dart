import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Formats a time as 12-hour Arabic text, e.g. "7:05 ص".
String formatTime(int hour, int minute) {
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  final mm = minute.toString().padLeft(2, '0');
  return '$h12:$mm ${hour < 12 ? 'ص' : 'م'}';
}

class Alarm {
  Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    this.enabled = true,
    this.repeatDaily = false,
  });

  final int id;
  int hour;
  int minute;
  String label;
  bool enabled;
  bool repeatDaily;

  String get timeText => formatTime(hour, minute);

  bool matches(DateTime t) => enabled && t.hour == hour && t.minute == minute;

  /// The next moment this alarm will ring, strictly after [now].
  DateTime nextTrigger(DateTime now) {
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'enabled': enabled,
        'repeatDaily': repeatDaily,
      };

  factory Alarm.fromJson(Map<String, dynamic> j) => Alarm(
        id: j['id'] as int,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        label: (j['label'] as String?) ?? '',
        enabled: (j['enabled'] as bool?) ?? true,
        repeatDaily: (j['repeatDaily'] as bool?) ?? false,
      );
}

/// Holds the alarm list, saves it on the device, and reports alarms that are due.
class AlarmController extends ChangeNotifier {
  static const _prefsKey = 'alarms';

  final List<Alarm> alarms = [];
  final Map<int, String> _lastFired = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      alarms
        ..clear()
        ..addAll((jsonDecode(raw) as List)
            .map((e) => Alarm.fromJson(e as Map<String, dynamic>)));
      _sort();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _prefsKey, jsonEncode(alarms.map((a) => a.toJson()).toList()));
  }

  void _sort() => alarms.sort(
      (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

  void _changed() {
    _sort();
    notifyListeners();
    _save();
  }

  Alarm add(int hour, int minute, {String label = ''}) {
    final alarm = Alarm(
      id: DateTime.now().microsecondsSinceEpoch,
      hour: hour,
      minute: minute,
      label: label,
    );
    alarms.add(alarm);
    _changed();
    return alarm;
  }

  void update(Alarm alarm) => _changed();

  void remove(Alarm alarm) {
    alarms.remove(alarm);
    _changed();
  }

  /// Returns the alarms that should start ringing at [now]. Each alarm rings
  /// at most once per minute; one-time alarms switch themselves off.
  List<Alarm> due(DateTime now) {
    final key = '${now.year}-${now.month}-${now.day} ${now.hour}:${now.minute}';
    final result = <Alarm>[];
    for (final a in alarms) {
      if (a.matches(now) && _lastFired[a.id] != key) {
        _lastFired[a.id] = key;
        if (!a.repeatDaily) a.enabled = false;
        result.add(a);
      }
    }
    if (result.isNotEmpty) _changed();
    return result;
  }
}
