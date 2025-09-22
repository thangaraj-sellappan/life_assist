import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/icon_selector.dart';
import '../utils/emoji_util.dart';
import '../services/notification_service.dart';

// Date Extension
extension DateExtension on DateTime {
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}

String formatTimeMinutes(int timeMinutes) {
  final int h = (timeMinutes ~/ 60) % 24;
  final int m = timeMinutes % 60;
  final String mm = m.toString().padLeft(2, '0');
  final int hh12 = h % 12 == 0 ? 12 : h % 12;
  final String ampm = h >= 12 ? 'PM' : 'AM';
  return '$hh12:$mm $ampm';
}

String formatRecurrenceSummary(Map data) {
  final String r = (data['recurrence'] as String?) ?? 'daily';
  final int? weekday = data['weekday'] as int?;
  final int? day = data['dayOfMonth'] as int?;
  final int minutes = (data['timeMinutes'] as int?) ?? 8 * 60;
  final String timeText = formatTimeMinutes(minutes);
  switch (r) {
    case 'weekly':
      const List<String> names = <String>[
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];
      final String d = (weekday != null)
          ? names[(weekday - 1).clamp(0, 6)]
          : 'Day';
      return 'Every $d at $timeText';
    case 'monthly':
      final String d = (day != null) ? day.toString() : 'day';
      return 'Every month on $d at $timeText';
    default:
      return 'Every day at $timeText';
  }
}

String currentPeriodKey(Map data, {DateTime? now}) {
  now ??= DateTime.now();
  final String r = (data['recurrence'] as String?) ?? 'daily';
  if (r == 'daily') {
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  } else if (r == 'weekly') {
    // Use Monday as start of week. Compute the Monday date.
    final int weekday = now.weekday; // 1=Mon
    final DateTime monday = now.subtract(Duration(days: weekday - 1));
    return 'W${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
  } else {
    return 'M${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}

String previousPeriodKey(Map data, {DateTime? now}) {
  now ??= DateTime.now();
  final String r = (data['recurrence'] as String?) ?? 'daily';
  if (r == 'daily') {
    return currentPeriodKey(data, now: now.subtract(const Duration(days: 1)));
  } else if (r == 'weekly') {
    return currentPeriodKey(data, now: now.subtract(const Duration(days: 7)));
  } else {
    final DateTime prevMonth = DateTime(now.year, now.month - 1, 1);
    return currentPeriodKey(data, now: prevMonth);
  }
}

bool isCompletedForCurrentPeriod(Map data) {
  final String periodKey = currentPeriodKey(data);
  return data['lastCompletedPeriod'] == periodKey;
}

Map<String, dynamic>? evaluateHabitIfMissed(Map data) {
  // Called when building list; if we entered a new period and previous one wasn't completed, reset streak
  final String current = currentPeriodKey(data);
  final String previous = previousPeriodKey(data);
  final String? lastEval = data['lastEvaluatedPeriod'] as String?;
  if (lastEval == current) {
    return null; // already evaluated for current period
  }
  final String? lastCompleted = data['lastCompletedPeriod'] as String?;
  final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
  if (lastCompleted != previous && lastCompleted != current) {
    updated['streak'] = 0;
  }
  updated['lastEvaluatedPeriod'] = current;
  return updated;
}

Future<String?> editTextDialog(
  BuildContext context,
  String title,
  String initial,
) async {
  final TextEditingController controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter text'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

Future<void> editHabitOptions(
  BuildContext context,
  Box box,
  dynamic key,
  Map data,
) async {
  final String currentTitle = data['title'] as String? ?? '';
  final String currentIcon = data['icon'] as String? ?? '💪';
  final bool currentReminderEnabled = data['reminderEnabled'] as bool? ?? false;
  final int currentTimeMinutes = data['timeMinutes'] as int? ?? 480; // 8:00 AM default
  String newTitle = currentTitle;
  String newIcon = currentIcon;
  bool newReminderEnabled = currentReminderEnabled;
  TimeOfDay newReminderTime = TimeOfDay(hour: currentTimeMinutes ~/ 60, minute: currentTimeMinutes % 60);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext modalContext) => Container(
      height: MediaQuery.of(modalContext).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: StatefulBuilder(
        builder: (BuildContext builderContext, StateSetter setState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Edit Habit',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Title Section
              const Text(
                'Name',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: TextEditingController(text: newTitle),
                decoration: InputDecoration(
                  hintText: 'Enter habit name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (val) {
                  newTitle = EmojiUtil.sanitizeText(val);
                },
              ),

              const SizedBox(height: 24),

              // Icon Section
              const Text(
                'Icon',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: () async {
                  await showModalBottomSheet(
                    context: builderContext,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (iconContext) => Container(
                      height: MediaQuery.of(iconContext).size.height * 0.8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: IconSelector(
                        initialIcon: newIcon,
                        onIconSelected: (icon) {
                          setState(() {
                            newIcon = icon;
                          });
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Tap to choose icon',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Reminder Section
              const Text(
                'Reminder',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Enable reminder'),
                subtitle: newReminderEnabled
                    ? Text(newReminderTime.format(builderContext))
                    : const Text('No reminder set'),
                value: newReminderEnabled,
                onChanged: (bool value) {
                  setState(() {
                    newReminderEnabled = value;
                  });
                },
              ),
              if (newReminderEnabled) ...[
                const SizedBox(height: 8),
                ListTile(
                  title: const Text('Reminder time'),
                  subtitle: Text(newReminderTime.format(builderContext)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: builderContext,
                      initialTime: newReminderTime,
                    );
                    if (picked != null) {
                      setState(() {
                        newReminderTime = picked;
                      });
                    }
                  },
                ),
              ],

              const Spacer(),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(modalContext),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final updated = Map<String, dynamic>.from(data);
                        updated['title'] = EmojiUtil.sanitizeText(newTitle);
                        updated['icon'] = newIcon;
                        updated['reminderEnabled'] = newReminderEnabled;
                        updated['timeMinutes'] = newReminderTime.hour * 60 + newReminderTime.minute;
                        box.put(key, updated);
                        
                        // Handle notification scheduling
                        final habitId = key.hashCode;
                        if (newReminderEnabled) {
                          await NotificationService.scheduleHabitReminder(
                            id: habitId,
                            title: '⏰ Time for your habit!',
                            body: EmojiUtil.sanitizeText(newTitle),
                            time: newReminderTime,
                          );
                        } else {
                          await NotificationService.cancelHabitReminder(habitId);
                        }
                        
                        Navigator.pop(modalContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
            ],
          ),
        ),
      ),
    ),
  );
}