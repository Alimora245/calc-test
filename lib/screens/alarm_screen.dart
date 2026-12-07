import 'package:flutter/material.dart';

import '../alarm.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key, required this.controller});

  final AlarmController controller;

  Future<void> _pickTime(BuildContext context, [Alarm? alarm]) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: alarm == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: alarm.hour, minute: alarm.minute),
      helpText: alarm == null ? 'منبه جديد' : 'تعديل المنبه',
    );
    if (picked == null) return;
    final Alarm target;
    if (alarm == null) {
      target = controller.add(picked.hour, picked.minute);
    } else {
      alarm
        ..hour = picked.hour
        ..minute = picked.minute
        ..enabled = true;
      controller.update(alarm);
      target = alarm;
    }
    if (context.mounted) _showTimeLeft(context, target);
  }

  void _showTimeLeft(BuildContext context, Alarm alarm) {
    final now = DateTime.now();
    final left = alarm.nextTrigger(now).difference(now);
    final total = (left.inSeconds + 59) ~/ 60;
    final h = total ~/ 60;
    final m = total % 60;
    final text = h > 0 ? '$h ساعة و $m دقيقة' : '$m دقيقة';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('سيرن المنبه بعد $text')));
  }

  Future<void> _editLabel(BuildContext context, Alarm alarm) async {
    final textController = TextEditingController(text: alarm.label);
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اسم المنبه'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'مثال: الاستيقاظ'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, textController.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (label != null) {
      alarm.label = label;
      controller.update(alarm);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المنبه')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _pickTime(context),
        tooltip: 'إضافة منبه',
        child: const Icon(Icons.add_alarm),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.alarms.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد منبهات\nاضغط + لإضافة منبه',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.white54),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: controller.alarms.length,
            itemBuilder: (context, i) {
              final alarm = controller.alarms[i];
              final faded = alarm.enabled ? Colors.white : Colors.white38;
              return Dismissible(
                key: ValueKey(alarm.id),
                background: Container(
                  color: Colors.red,
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => controller.remove(alarm),
                child: ListTile(
                  onTap: () => _pickTime(context, alarm),
                  onLongPress: () => _editLabel(context, alarm),
                  title: Text(
                    alarm.timeText,
                    style: TextStyle(fontSize: 36, color: faded),
                  ),
                  subtitle: Row(
                    children: [
                      if (alarm.label.isNotEmpty) Text('${alarm.label} · '),
                      InkWell(
                        onTap: () {
                          alarm.repeatDaily = !alarm.repeatDaily;
                          controller.update(alarm);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                alarm.repeatDaily ? Icons.repeat : Icons.looks_one,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(alarm.repeatDaily ? 'يومياً' : 'مرة واحدة'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: Switch(
                    value: alarm.enabled,
                    onChanged: (v) {
                      alarm.enabled = v;
                      controller.update(alarm);
                      if (v) _showTimeLeft(context, alarm);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
