import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Habit template data structure
class HabitTemplate {
  final String name;
  final String description;
  final String icon;
  final String category;

  const HabitTemplate({
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
  });
}

// Pre-defined habit templates
final List<HabitTemplate> habitTemplates = [
  // Popular
  HabitTemplate(name: 'Gym Workout', description: 'Crush a gym session', icon: '💪', category: 'Popular'),
  HabitTemplate(name: '7h Sleep', description: 'Rest and recharge fully', icon: '😴', category: 'Popular'),
  HabitTemplate(name: '10k Steps', description: 'Walk your way to wellness', icon: '👣', category: 'Popular'),
  HabitTemplate(name: 'Make Bed', description: 'Start your day with order', icon: '🛏️', category: 'Popular'),
  HabitTemplate(name: 'Book Progress', description: 'Read a few pages daily', icon: '📖', category: 'Popular'),
  HabitTemplate(name: 'Gratitude Journal', description: 'Reflect on what matters', icon: '📔', category: 'Popular'),
  
  // Lifestyle
  HabitTemplate(name: 'Make Bed', description: 'Start your day with order', icon: '🛏️', category: 'Lifestyle'),
  HabitTemplate(name: 'Cold Shower', description: 'Start your day with energy!', icon: '🚿', category: 'Lifestyle'),
  HabitTemplate(name: 'Digital Sunset', description: 'Unplug before bedtime', icon: '📱', category: 'Lifestyle'),
  HabitTemplate(name: 'Daily Tidy', description: 'Keep your space serene', icon: '🧹', category: 'Lifestyle'),
  HabitTemplate(name: 'Gratitude Journal', description: 'Reflect on what matters', icon: '📔', category: 'Lifestyle'),
  HabitTemplate(name: 'Meal Prep', description: 'Plan ahead, eat well', icon: '🍱', category: 'Lifestyle'),
  HabitTemplate(name: 'Social Disconnect', description: 'Reclaim your time', icon: '🏺', category: 'Lifestyle'),
  
  // Sports
  HabitTemplate(name: 'Gym Workout', description: 'Crush a gym session', icon: '💪', category: 'Sports'),
  HabitTemplate(name: '10k Steps', description: 'Walk your way to wellness', icon: '👣', category: 'Sports'),
  HabitTemplate(name: 'Yoga', description: 'Stretch and find your calm', icon: '🧘‍♀️', category: 'Sports'),
  HabitTemplate(name: 'Stretching', description: 'Loosen up, feel flexible', icon: '🤸‍♂️', category: 'Sports'),
  HabitTemplate(name: 'Lunch Walk', description: 'Step outside, clear your mind', icon: '🚶‍♂️', category: 'Sports'),
  HabitTemplate(name: 'Hike', description: 'Explore nature, recharge', icon: '🥾', category: 'Sports'),
  
  // Health
  HabitTemplate(name: 'Take Vitamins', description: 'Fuel your body with essentials', icon: '💊', category: 'Health'),
  HabitTemplate(name: 'Floss Teeth', description: 'Keep your smile shining', icon: '🦷', category: 'Health'),
  HabitTemplate(name: '7h Sleep', description: 'Rest and recharge fully', icon: '😴', category: 'Health'),
  HabitTemplate(name: 'Morning Water', description: 'Hydrate to kickstart your day', icon: '🚰', category: 'Health'),
  HabitTemplate(name: 'Balanced Meals', description: 'Nourish your body mindfully', icon: '🥗', category: 'Health'),
  HabitTemplate(name: 'Skin Care', description: 'Glow inside and out', icon: '✨', category: 'Health'),
  
  // Break bad habits
  HabitTemplate(name: 'No Smoking', description: 'Breathe freely, live fully', icon: '🚭', category: 'Break bad habits'),
  HabitTemplate(name: 'Alcohol Free', description: 'Stay clear and focused', icon: '🍷', category: 'Break bad habits'),
  HabitTemplate(name: 'Sugar Resist', description: 'Choose health over cravings', icon: '🍬', category: 'Break bad habits'),
  HabitTemplate(name: 'Social Media Limit', description: 'Reclaim your time and focus', icon: '📱', category: 'Break bad habits'),
  HabitTemplate(name: 'No Snooze', description: 'Rise with purpose', icon: '⏰', category: 'Break bad habits'),
  HabitTemplate(name: 'Skip Processed Food', description: 'Choose whole, feel whole', icon: '🍔', category: 'Break bad habits'),
];

final List<String> categories = ['Popular', 'Lifestyle', 'Sports', 'Health', 'Break bad habits'];

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;

  static const List<String> _titles = <String>[
    '🔥Habbits',
    '🔔Reminders',
    '📝Lists',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(_titles[_currentIndex]),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          HabitsTab(onAdd: _addHabit),
          RemindersTab(onAdd: _addReminder),
          ListsTab(onAdd: _addListItem),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_currentIndex == 0) {
            _addHabit();
          } else if (_currentIndex == 1) {
            _addReminder();
          } else {
            _addListItem();
          }
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) {
    setState(() {
            _currentIndex = index;
          });
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.whatshot),
            label: 'Habbits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.alarm),
            label: 'Reminders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Lists',
          ),
        ],
      ),
    );
  }

  Future<void> _addHabit() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute<Map<String, dynamic>>(
        builder: (BuildContext context) => const CreateHabitScreen(),
      ),
    );
    
    if (result != null) {
      final Box box = Hive.box('habbits');
      await box.add(result);
    }
  }

  Future<void> _addReminder() async {
    final TextEditingController controller = TextEditingController();
    String? title;
    DateTime? due;

    title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Reminder'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Reminder title'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Next'),
            ),
          ],
        );
      },
    );
    if (title == null || title.isEmpty) return;

    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null) return;
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) return;
    due = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final Box box = Hive.box('reminders');
    await box.add(<String, dynamic>{
      'title': title,
      'dueAt': due,
      'createdAt': DateTime.now(),
    });
  }

  Future<void> _addListItem() async {
    final TextEditingController controller = TextEditingController();
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add List Item'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Item title'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
    if (title != null && title.isNotEmpty) {
      final Box box = Hive.box('lists');
      await box.add(<String, dynamic>{
        'title': title,
        'completed': false,
        'createdAt': DateTime.now(),
      });
    }
  }
}

Future<int?> _pickIcon(BuildContext context) async {
  // Curated list of emojis for habits
  final List<String> habitEmojis = [
    '🔥', '💪', '🧘‍♀️', '🏃‍♂️', '🚴‍♂️', '🏋️‍♂️', '🧠', '💡', '📚', '✏️',
    '🎯', '⭐', '🌟', '💎', '🌱', '🌿', '🌸', '🌺', '🌻', '🌹',
    '🍎', '🥗', '💧', '☀️', '🌙', '⭐', '🌈', '🎨', '🎵', '🎸',
    '🏠', '💼', '💰', '🎁', '🎉', '🎊', '🏆', '🥇', '🥈', '🥉',
    '❤️', '💚', '💙', '💛', '💜', '🖤', '🤍', '🤎', '💖', '💝',
    '⚡', '🔋', '💯', '✅', '🎪', '🎭', '🎬', '📺', '🎮', '🎲',
    '🏖️', '🏔️', '🌊', '🌅', '🌄', '🌍', '🌎', '🌏', '🌐', '🌍',
    '🐱', '🐶', '🦁', '🐯', '🐸', '🐙', '🦋', '🦅', '🦉', '🦒',
  ];

  return showDialog<int>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Choose Icon'),
        content: SizedBox(
          width: 400,
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: habitEmojis.length,
            itemBuilder: (BuildContext context, int index) {
              final String emoji = habitEmojis[index];
              return InkWell(
                onTap: () => Navigator.of(context).pop(emoji.codeUnitAt(0)),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              );
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Skip'),
          ),
        ],
      );
    },
  );
}


Future<Map<String, dynamic>?> _pickRecurrence(BuildContext context) async {
  String recurrence = 'daily';
  int? weekday; // 1=Mon ... 7=Sun
  int? dayOfMonth; // 1..31
  int timeMinutes = 8 * 60; // default 8:00

  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, void Function(void Function()) setState) {
          return AlertDialog(
            title: const Text('Recurrence'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  RadioListTile<String>(
                    value: 'daily',
                    groupValue: recurrence,
                    title: const Text('Daily'),
                    onChanged: (String? v) {
                      setState(() {
                        recurrence = 'daily';
                        weekday = null;
                        dayOfMonth = null;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: 'weekly',
                    groupValue: recurrence,
                    title: const Text('Weekly'),
                    onChanged: (String? v) {
                      setState(() {
                        recurrence = 'weekly';
                        dayOfMonth = null;
                      });
                    },
                  ),
                  if (recurrence == 'weekly')
                    Wrap(
                      spacing: 6,
                      children: List<Widget>.generate(7, (int i) {
                        final int wd = i + 1;
                        const List<String> names = <String>['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
                        return ChoiceChip(
                          label: Text(names[i]),
                          selected: weekday == wd,
                          onSelected: (bool s) {
                            setState(() { weekday = wd; });
                          },
                        );
                      }),
                    ),
                  RadioListTile<String>(
                    value: 'monthly',
                    groupValue: recurrence,
                    title: const Text('Monthly'),
                    onChanged: (String? v) {
                      setState(() {
                        recurrence = 'monthly';
                        weekday = null;
                      });
                    },
                  ),
                  if (recurrence == 'monthly')
                    Row(
                      children: <Widget>[
                        const Text('Day of month:'),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: dayOfMonth ?? 1,
                          items: List<DropdownMenuItem<int>>.generate(
                            31,
                            (int i) => DropdownMenuItem<int>(value: i+1, child: Text('${i+1}')),
                          ),
                          onChanged: (int? v) { setState(() { dayOfMonth = v; }); },
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      const Text('Time:'),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () async {
                          final TimeOfDay initial = TimeOfDay(hour: timeMinutes ~/ 60, minute: timeMinutes % 60);
                          final TimeOfDay? t = await showTimePicker(context: context, initialTime: initial);
                          if (t != null) {
                            setState(() { timeMinutes = t.hour * 60 + t.minute; });
                          }
                        },
                        child: Text(_formatTimeMinutes(timeMinutes)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(<String, dynamic>{
                    'recurrence': recurrence,
                    'weekday': weekday,
                    'dayOfMonth': dayOfMonth,
                    'timeMinutes': timeMinutes,
                  });
                },
                child: const Text('Done'),
              ),
            ],
          );
        },
      );
    },
  );
}

String _formatTimeMinutes(int timeMinutes) {
  final int h = (timeMinutes ~/ 60) % 24;
  final int m = timeMinutes % 60;
  final String mm = m.toString().padLeft(2, '0');
  final int hh12 = h % 12 == 0 ? 12 : h % 12;
  final String ampm = h >= 12 ? 'PM' : 'AM';
  return '$hh12:$mm $ampm';
}

String _formatRecurrenceSummary(Map data) {
  final String r = (data['recurrence'] as String?) ?? 'daily';
  final int? weekday = data['weekday'] as int?;
  final int? day = data['dayOfMonth'] as int?;
  final int minutes = (data['timeMinutes'] as int?) ?? 8 * 60;
  final String timeText = _formatTimeMinutes(minutes);
  switch (r) {
    case 'weekly':
      const List<String> names = <String>['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
      final String d = (weekday != null) ? names[(weekday - 1).clamp(0, 6)] : 'Day';
      return 'Every $d at $timeText';
    case 'monthly':
      final String d = (day != null) ? day.toString() : 'day';
      return 'Every month on $d at $timeText';
    default:
      return 'Every day at $timeText';
  }
}

String _currentPeriodKey(Map data, {DateTime? now}) {
  now ??= DateTime.now();
  final String r = (data['recurrence'] as String?) ?? 'daily';
  if (r == 'daily') {
    return '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  } else if (r == 'weekly') {
    // Use Monday as start of week. Compute the Monday date.
    final int weekday = now.weekday; // 1=Mon
    final DateTime monday = now.subtract(Duration(days: weekday - 1));
    return 'W${monday.year}-${monday.month.toString().padLeft(2,'0')}-${monday.day.toString().padLeft(2,'0')}';
  } else {
    return 'M${now.year}-${now.month.toString().padLeft(2,'0')}';
  }
}

String _previousPeriodKey(Map data, {DateTime? now}) {
  now ??= DateTime.now();
  final String r = (data['recurrence'] as String?) ?? 'daily';
  if (r == 'daily') {
    return _currentPeriodKey(data, now: now.subtract(const Duration(days: 1)));
  } else if (r == 'weekly') {
    return _currentPeriodKey(data, now: now.subtract(const Duration(days: 7)));
  } else {
    final DateTime prevMonth = DateTime(now.year, now.month - 1, 1);
    return _currentPeriodKey(data, now: prevMonth);
  }
}

bool _isCompletedForCurrentPeriod(Map data) {
  final String periodKey = _currentPeriodKey(data);
  return data['lastCompletedPeriod'] == periodKey;
}

Map<String, dynamic>? _evaluateHabitIfMissed(Map data) {
  // Called when building list; if we entered a new period and previous one wasn't completed, reset streak
  final String current = _currentPeriodKey(data);
  final String previous = _previousPeriodKey(data);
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



Future<String?> _editTextDialog(BuildContext context, String title, String initial) async {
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

Future<void> _editHabitOptions(BuildContext context, Box box, dynamic key, Map data) async {
  final String currentTitle = data['title'] as String? ?? '';
  final int? currentIconCode = data['icon'] as int?;

  String? newTitle = currentTitle;
  int? newIconCode = currentIconCode;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Edit Habbit', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: TextEditingController(text: newTitle),
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (String v) => newTitle = v,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text('Icon:', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () async {
                    final int? code = await _pickIcon(context);
                    if (code != null) {
                      newIconCode = code;
                    }
                  },
                  icon: Text(
                    newIconCode != null ? String.fromCharCode(newIconCode!) : '🔥',
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                    if (newTitle != null && newTitle!.trim().isNotEmpty) {
                      updated['title'] = newTitle!.trim();
                    }
                    if (newIconCode != null) {
                      updated['icon'] = newIconCode;
                    }
                    await box.put(key, updated);
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class HabitsTab extends StatelessWidget {
  const HabitsTab({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    Hive.openBox('habbits');
    final Box box = Hive.box('habbits');
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (BuildContext context, Box<dynamic> box, Widget? child) {
        final Widget listView = ListView.builder(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: box.length,
          itemBuilder: (BuildContext context, int index) {
            final dynamic key = box.keyAt(index);
            final Map data = Map<String, dynamic>.from(box.get(key) as Map);

            // Evaluate missed occurrences and update streak if needed
            final Map<String, dynamic>? maybeUpdated = _evaluateHabitIfMissed(data);
            if (maybeUpdated != null) {
              box.put(key, maybeUpdated);
            }

            final String title = data['title'] as String? ?? '';
            final bool completedForCurrent = _isCompletedForCurrentPeriod(data);
            final int streak = data['streak'] as int? ?? 0;
            final int? iconCode = data['icon'] as int?;
            final String habitIcon = iconCode != null
                ? String.fromCharCode(iconCode)
                : '🔥';
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: _HoverScale(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) => HabitDetailsScreen(
                            habitKey: key,
                            habitData: Map<String, dynamic>.from(data),
                          ),
                        ),
                      );
                    },
                    onDoubleTap: () async {
                      await _editHabitOptions(context, box, key, data);
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          child: Text(habitIcon, style: const TextStyle(fontSize: 32)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(title, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(_formatRecurrenceSummary(data), style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('$streak 🔥', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(width: 12),
                        _ThumbsButtons(
                          completed: completedForCurrent,
                          onThumbsUp: () {
                            _toggleHabitCompletion(box, key, Map<String, dynamic>.from(data), true);
                          },
                          onThumbsDown: () {
                            _toggleHabitCompletion(box, key, Map<String, dynamic>.from(data), false);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _HabitsHeader(),
            if (box.isEmpty)
              Expanded(
                child: _EmptyState(
                  icon: Icons.whatshot,
                  label: 'No Habbits yet',
                  onAdd: onAdd,
                ),
              )
            else
              Expanded(child: listView),
          ],
        );
      },
    );
  }

  void _toggleHabitCompletion(Box box, dynamic key, Map<String, dynamic> data, bool completed) {
    final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
    final String periodKey = _currentPeriodKey(updated);
    final List<String> completionLog = List<String>.from(updated['completionLog'] as List? ?? []);
    
    final DateTime now = DateTime.now();
    final String today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    if (completed) {
      // Mark as completed
      if (!completionLog.contains(today)) {
        completionLog.add(today);
        updated['completionLog'] = completionLog;
        updated['lastCompletedPeriod'] = periodKey;
        updated['lastEvaluatedPeriod'] = periodKey;
        
        // Update streak
        final int currentStreak = _calculateStreak(completionLog);
        updated['streak'] = currentStreak;
        
        // Update best streak
        final int currentBestStreak = updated['bestStreak'] as int? ?? 0;
        if (currentStreak > currentBestStreak) {
          updated['bestStreak'] = currentStreak;
        }
      }
    } else {
      // Mark as not completed
      if (completionLog.contains(today)) {
        completionLog.remove(today);
        updated['completionLog'] = completionLog;
        updated['lastCompletedPeriod'] = null;
        updated['lastEvaluatedPeriod'] = periodKey;
        
        // Update streak
        final int currentStreak = _calculateStreak(completionLog);
        updated['streak'] = currentStreak;
      }
    }
    
    box.put(key, updated);
  }

  int _calculateStreak(List<String> completionLog) {
    if (completionLog.isEmpty) return 0;
    
    final DateTime now = DateTime.now();
    final String today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    if (!completionLog.contains(today)) return 0;
    
    int streak = 1;
    DateTime currentDate = now.subtract(const Duration(days: 1));
    
    while (true) {
      final String dateStr = '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      if (completionLog.contains(dateStr)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    
    return streak;
  }
}

class RemindersTab extends StatelessWidget {
  const RemindersTab({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final Box box = Hive.box('reminders');
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (BuildContext context, Box<dynamic> box, Widget? child) {
        if (box.isEmpty) {
          return _EmptyState(
            icon: Icons.alarm,
            label: 'No Reminders yet',
            onAdd: onAdd,
          );
        }
        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (BuildContext context, int index) {
            final dynamic key = box.keyAt(index);
            final Map data = Map<String, dynamic>.from(box.get(key) as Map);
            final String title = data['title'] as String? ?? '';
            final DateTime? dueAt = data['dueAt'] as DateTime?;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: _HoverScale(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onDoubleTap: () async {
                      final String? newTitle = await _editTextDialog(context, 'Edit Reminder', title);
                      if (newTitle != null && newTitle.trim().isNotEmpty) {
                        final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                        updated['title'] = newTitle.trim();
                        box.put(key, updated);
                      }
                    },
                    child: ListTile(
                      leading: const Icon(Icons.alarm),
                      title: Text(title),
                      subtitle: dueAt != null ? Text('${dueAt.toLocal()}') : null,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ListsTab extends StatelessWidget {
  const ListsTab({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final Box box = Hive.box('lists');
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (BuildContext context, Box<dynamic> box, Widget? child) {
        if (box.isEmpty) {
          return _EmptyState(
            icon: Icons.list_alt,
            label: 'No List items yet',
            onAdd: onAdd,
          );
        }
        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (BuildContext context, int index) {
            final dynamic key = box.keyAt(index);
            final Map data = Map<String, dynamic>.from(box.get(key) as Map);
            final String title = data['title'] as String? ?? '';
            final bool completed = data['completed'] as bool? ?? false;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: _HoverScale(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onDoubleTap: () async {
                      final String? newTitle = await _editTextDialog(context, 'Edit Item', title);
                      if (newTitle != null && newTitle.trim().isNotEmpty) {
                        final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                        updated['title'] = newTitle.trim();
                        box.put(key, updated);
                      }
                    },
                    child: CheckboxListTile(
                      value: completed,
                      title: Text(title),
                      onChanged: (bool? value) {
                        final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                        updated['completed'] = value ?? false;
                        box.put(key, updated);
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.label,
    required this.onAdd,
  });

  final IconData icon;
  final String label;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = Theme.of(context).colorScheme.onSurface.withOpacity(0.15);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 96, color: iconColor),
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _HoverScale extends StatefulWidget {
  const _HoverScale({required this.child});

  final Widget child;

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: _hovering ? 1.02 : 1.0,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _ThumbsButtons extends StatelessWidget {
  const _ThumbsButtons({required this.completed, required this.onThumbsUp, required this.onThumbsDown});

  final bool completed;
  final VoidCallback onThumbsUp;
  final VoidCallback onThumbsDown;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InkWell(
          onTap: onThumbsDown,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
            ),
            child: Icon(
              Icons.thumb_down,
              color: !completed ? Colors.red : Colors.black38,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onThumbsUp,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
            ),
            child: Icon(
              Icons.thumb_up,
              color: completed ? Colors.green : Colors.black38,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitsHeader extends StatefulWidget {
  const _HabitsHeader();

  @override
  State<_HabitsHeader> createState() => _HabitsHeaderState();
}

class _HabitsHeaderState extends State<_HabitsHeader> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<String> dows = <String>['M','T','W','T','F','S','S'];
    final DateTime start = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
    final List<DateTime> days = List<DateTime>.generate(7, (int i) => start.add(Duration(days: i)));
    String monthName(int m) => <String>['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Habit Streak', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List<Widget>.generate(7, (int i) {
                final DateTime d = days[i];
                final bool isToday = d.year == now.year && d.month == now.month && d.day == now.day;
                final bool isSelected = d.year == selectedDate.year && d.month == selectedDate.month && d.day == selectedDate.day;
                return InkWell(
                  onTap: () {
                    setState(() {
                      selectedDate = d;
                    });
                  },
                  borderRadius: BorderRadius.circular(17),
                  child: Column(
                    children: <Widget>[
                      Text(dows[i], style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 6),
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isToday ? Colors.black87 : (isSelected ? Colors.blue : Colors.transparent),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Text('${d.day}', style: TextStyle(color: (isToday || isSelected) ? Colors.white : Colors.black87)),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Text('${_weekdayName(selectedDate.weekday)} - ${monthName(selectedDate.month)} ${selectedDate.day}, ${selectedDate.year}',
              style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  String _weekdayName(int wd) => <String>['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][wd-1];
}

// Create Habit Screen
class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  String selectedCategory = 'Popular';
  String? selectedTemplateName;
  String? selectedTemplateIcon;
  String? selectedTemplateDescription;

  @override
  Widget build(BuildContext context) {
    final filteredTemplates = habitTemplates.where((template) => template.category == selectedCategory).toList();
    
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'New Habit',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Category chips
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                        selectedTemplateName = null;
                        selectedTemplateIcon = null;
                        selectedTemplateDescription = null;
                      });
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Text(
                          _getCategoryIcon(category),
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Category title and description
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedCategory,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getCategoryDescription(selectedCategory),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Templates list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredTemplates.length,
              itemBuilder: (context, index) {
                final template = filteredTemplates[index];
                final isSelected = selectedTemplateName == template.name;
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTemplateName = template.name;
                      selectedTemplateIcon = template.icon;
                      selectedTemplateDescription = template.description;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(
                          template.icon,
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                template.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Create custom habit button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  final result = await Navigator.of(context).push<Map<String, dynamic>>(
                    MaterialPageRoute<Map<String, dynamic>>(
                      builder: (BuildContext context) => CreateCustomHabitScreen(
                        templateName: selectedTemplateName,
                        templateIcon: selectedTemplateIcon,
                        templateDescription: selectedTemplateDescription,
                      ),
                    ),
                  );
                  if (result != null) {
                    Navigator.of(context).pop(result);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Create a custom habit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'Popular': return '⭐';
      case 'Lifestyle': return '🌿';
      case 'Sports': return '🏃‍♂️';
      case 'Health': return '🧠';
      case 'Break bad habits': return '🚭';
      default: return '⭐';
    }
  }

  String _getCategoryDescription(String category) {
    switch (category) {
      case 'Popular': return 'Start with proven habits that have helped thousands succeed.';
      case 'Lifestyle': return 'Improve your quality of life with these habits.';
      case 'Sports': return 'Stay active and healthy with these sports-related habits.';
      case 'Health': return 'Take care of your body with these core habits.';
      case 'Break bad habits': return 'Replace negative habits with positive ones.';
      default: return '';
    }
  }
}

// Create Custom Habit Screen
class CreateCustomHabitScreen extends StatefulWidget {
  final String? templateName;
  final String? templateIcon;
  final String? templateDescription;

  const CreateCustomHabitScreen({
    super.key,
    this.templateName,
    this.templateIcon,
    this.templateDescription,
  });

  @override
  State<CreateCustomHabitScreen> createState() => _CreateCustomHabitScreenState();
}

class _CreateCustomHabitScreenState extends State<CreateCustomHabitScreen> {
  final TextEditingController _nameController = TextEditingController();
  String selectedFrequency = 'Daily';
  int? selectedWeekday;
  int? selectedDayOfMonth;
  bool reminderEnabled = false;
  TimeOfDay reminderTime = const TimeOfDay(hour: 8, minute: 0);
  String? selectedIcon;

  @override
  void initState() {
    super.initState();
    if (widget.templateName != null) {
      _nameController.text = widget.templateName!;
    }
    if (widget.templateIcon != null) {
      selectedIcon = widget.templateIcon!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Create a new habit',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name section
            const Text(
              'Name',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Workout',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: IconButton(
                    onPressed: () async {
                      final icon = await _pickIcon(context);
                      if (icon != null) {
                        setState(() {
                          selectedIcon = String.fromCharCode(icon);
                        });
                      }
                    },
                    icon: Text(
                      selectedIcon ?? '🔥',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Frequency section
            const Text(
              'Frequency',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            
            // Frequency tabs
            Row(
              children: ['Daily', 'Weekly', 'Monthly'].map((frequency) {
                final isSelected = selectedFrequency == frequency;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFrequency = frequency;
                        selectedWeekday = null;
                        selectedDayOfMonth = null;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Text(
                          frequency,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            
            if (selectedFrequency == 'Weekly') ...[
              const SizedBox(height: 16),
              const Text(
                'Choose at least 1 day',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].asMap().entries.map((entry) {
                  final index = entry.key;
                  final day = entry.value;
                  final isSelected = selectedWeekday == index + 1;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedWeekday = isSelected ? null : index + 1;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.grey.shade400 : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            
            if (selectedFrequency == 'Monthly') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Day of month: '),
                  DropdownButton<int>(
                    value: selectedDayOfMonth ?? 1,
                    items: List.generate(31, (index) => index + 1).map((day) {
                      return DropdownMenuItem<int>(
                        value: day,
                        child: Text('$day'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDayOfMonth = value;
                      });
                    },
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 32),
            
            // Reminder section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reminder',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Switch(
                  value: reminderEnabled,
                  onChanged: (value) {
                    setState(() {
                      reminderEnabled = value;
                    });
                  },
                ),
              ],
            ),
            
            if (reminderEnabled) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: reminderTime,
                  );
                  if (time != null) {
                    setState(() {
                      reminderTime = time;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${reminderTime.hour.toString().padLeft(2, '0')}:${reminderTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.access_time),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            
            // Create habit button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _nameController.text.trim().isEmpty ? null : () {
                  final habitData = <String, dynamic>{
                    'title': _nameController.text.trim(),
                    'createdAt': DateTime.now(),
                    'recurrence': selectedFrequency.toLowerCase(),
                    'timeMinutes': reminderTime.hour * 60 + reminderTime.minute,
                    'streak': 0,
                    'bestStreak': 0,
                    'lastCompletedPeriod': null,
                    'lastEvaluatedPeriod': null,
                    'completionLog': <String>[],
                    if (selectedIcon != null) 'icon': selectedIcon!.codeUnitAt(0),
                    if (selectedWeekday != null) 'weekday': selectedWeekday,
                    if (selectedDayOfMonth != null) 'dayOfMonth': selectedDayOfMonth,
                    'reminderEnabled': reminderEnabled,
                  };
                  Navigator.of(context).pop(habitData);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Create habit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Habit Details Screen
class HabitDetailsScreen extends StatefulWidget {
  final dynamic habitKey;
  final Map<String, dynamic> habitData;

  const HabitDetailsScreen({
    super.key,
    required this.habitKey,
    required this.habitData,
  });

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  late Map<String, dynamic> habitData;
  late Box box;

  @override
  void initState() {
    super.initState();
    habitData = Map<String, dynamic>.from(widget.habitData);
    box = Hive.box('habbits');
  }

  @override
  Widget build(BuildContext context) {
    final String title = habitData['title'] as String? ?? '';
    final int? iconCode = habitData['icon'] as int?;
    final String habitIcon = iconCode != null ? String.fromCharCode(iconCode) : '🔥';
    final int streak = habitData['streak'] as int? ?? 0;
    final int bestStreak = habitData['bestStreak'] as int? ?? 0;
    final List<String> completionLog = List<String>.from(habitData['completionLog'] as List? ?? []);
    final DateTime createdAt = habitData['createdAt'] as DateTime? ?? DateTime.now();
    final String recurrence = habitData['recurrence'] as String? ?? 'daily';
    
    // Calculate total repetitions
    final int totalRepetitions = completionLog.length;
    
    // Calculate completion rate (last 60 days)
    final DateTime now = DateTime.now();
    final DateTime sixtyDaysAgo = now.subtract(const Duration(days: 60));
    final int daysSinceCreation = now.difference(createdAt).inDays;
    final int relevantDays = daysSinceCreation < 60 ? daysSinceCreation + 1 : 60;
    
    final int completedDays = completionLog.where((dateStr) {
      final date = DateTime.parse(dateStr);
      return date.isAfter(sixtyDaysAgo) && date.isBefore(now.add(const Duration(days: 1)));
    }).length;
    
    final double completionRate = relevantDays > 0 ? (completedDays / relevantDays) * 100 : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Text(habitIcon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _editHabit();
              } else if (value == 'delete') {
                _deleteHabit();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Streak Overview Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Current Streak',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$streak 🔥',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 60,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Best Streak',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$bestStreak 🔥',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Total Repetitions & Calendar Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total repetitions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Since ${_formatDate(createdAt)} (${daysSinceCreation} days)',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$totalRepetitions',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Calendar heatmap
                  _buildCalendarHeatmap(completionLog),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Completion Rate Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Completion Rate',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${completionRate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Frequency Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequency',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recurrence.substring(0, 1).toUpperCase() + recurrence.substring(1),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Habit Created On Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Habit created on',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(createdAt),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarHeatmap(List<String> completionLog) {
    final DateTime now = DateTime.now();
    final DateTime startDate = now.subtract(const Duration(days: 59));
    final List<DateTime> dates = [];
    
    for (int i = 0; i < 60; i++) {
      dates.add(startDate.add(Duration(days: i)));
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Last 60 days',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 1,
          ),
          itemCount: 60,
          itemBuilder: (context, index) {
            final date = dates[index];
            final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
            final isCompleted = completionLog.contains(dateStr);
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isCompleted) {
                    completionLog.remove(dateStr);
                  } else {
                    completionLog.add(dateStr);
                  }
                  habitData['completionLog'] = completionLog;
                  habitData['streak'] = _calculateStreak(completionLog);
                  habitData['bestStreak'] = _calculateBestStreak(completionLog);
                  box.put(widget.habitKey, habitData);
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isCompleted ? Colors.green : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  int _calculateStreak(List<String> completionLog) {
    if (completionLog.isEmpty) return 0;
    
    final DateTime now = DateTime.now();
    final String today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    if (!completionLog.contains(today)) return 0;
    
    int streak = 1;
    DateTime currentDate = now.subtract(const Duration(days: 1));
    
    while (true) {
      final String dateStr = '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      if (completionLog.contains(dateStr)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    
    return streak;
  }

  int _calculateBestStreak(List<String> completionLog) {
    if (completionLog.isEmpty) return 0;
    
    final sortedDates = completionLog.map((dateStr) => DateTime.parse(dateStr)).toList()..sort();
    
    int currentStreak = 1;
    int bestStreak = 1;
    
    for (int i = 1; i < sortedDates.length; i++) {
      final difference = sortedDates[i].difference(sortedDates[i - 1]).inDays;
      if (difference == 1) {
        currentStreak++;
        bestStreak = bestStreak < currentStreak ? currentStreak : bestStreak;
      } else {
        currentStreak = 1;
      }
    }
    
    return bestStreak;
  }

  String _formatDate(DateTime date) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
                   'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _editHabit() {
    // TODO: Implement edit functionality
  }

  void _deleteHabit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: const Text('Are you sure you want to delete this habit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              box.delete(widget.habitKey);
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}