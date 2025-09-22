import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/safe_components.dart' as safe;
import '../tabs/habits_tab.dart';
import '../tabs/reminders_tab.dart';
import '../tabs/lists_tab.dart';
import '../screens/create_habit_screen.dart';
import '../services/notification_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;

  static const List<String> _titles = <String>['Habits', 'Reminders', 'Lists'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: safe.SafeText(_titles[_currentIndex]),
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
        shape: const CircleBorder(),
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
          BottomNavigationBarItem(icon: Icon(Icons.whatshot), label: 'Habits'),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: 'Reminders',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Lists'),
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
      final Box box = Hive.box('habits');
      // Add displayOrder for proper ordering persistence
      result['displayOrder'] = box.length;
      final key = await box.add(result);

      // Schedule notification if reminder is enabled
      final reminderEnabled = result['reminderEnabled'] as bool? ?? false;
      if (reminderEnabled) {
        final timeMinutes = result['timeMinutes'] as int? ?? 480;
        final title = result['title'] as String? ?? 'Habit Reminder';
        final time = TimeOfDay(
          hour: timeMinutes ~/ 60,
          minute: timeMinutes % 60,
        );

        await NotificationService.scheduleHabitReminder(
          id: key.hashCode,
          title: '⏰ Time for your habit!',
          body: title,
          time: time,
        );
      }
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
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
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
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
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
        'displayOrder': box.length,
      });
    }
  }
}
