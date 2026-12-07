import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calc_test/alarm.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('formats times in 12-hour Arabic style', () {
    expect(formatTime(0, 5), '12:05 ص');
    expect(formatTime(7, 30), '7:30 ص');
    expect(formatTime(12, 0), '12:00 م');
    expect(formatTime(23, 59), '11:59 م');
  });

  test('nextTrigger is today if still ahead, otherwise tomorrow', () {
    final a = Alarm(id: 1, hour: 8, minute: 0);
    expect(a.nextTrigger(DateTime(2026, 1, 1, 7, 0)), DateTime(2026, 1, 1, 8));
    expect(a.nextTrigger(DateTime(2026, 1, 1, 8, 0)), DateTime(2026, 1, 2, 8));
  });

  test('json round trip', () {
    final a = Alarm(id: 3, hour: 6, minute: 45, label: 'عمل', repeatDaily: true);
    final b = Alarm.fromJson(a.toJson());
    expect([b.id, b.hour, b.minute, b.label, b.enabled, b.repeatDaily],
        [3, 6, 45, 'عمل', true, true]);
  });

  test('one-time alarm rings once and switches off', () {
    final c = AlarmController();
    final a = c.add(9, 15);
    expect(c.due(DateTime(2026, 1, 1, 9, 14, 59)), isEmpty);
    expect(c.due(DateTime(2026, 1, 1, 9, 15, 0)), [a]);
    expect(c.due(DateTime(2026, 1, 1, 9, 15, 1)), isEmpty);
    expect(a.enabled, isFalse);
  });

  test('daily alarm stays on and rings again the next day', () {
    final c = AlarmController();
    final a = c.add(9, 15)..repeatDaily = true;
    expect(c.due(DateTime(2026, 1, 1, 9, 15)), [a]);
    expect(c.due(DateTime(2026, 1, 1, 9, 15, 30)), isEmpty);
    expect(c.due(DateTime(2026, 1, 2, 9, 15)), [a]);
    expect(a.enabled, isTrue);
  });
}
