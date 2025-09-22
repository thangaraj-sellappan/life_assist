import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitList extends StatelessWidget {
  final List<Habit> habits;

  const HabitList({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        return ListTile(
          leading: Icon(
            habit.icon,
            size: 32,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(habit.name),
        );
      },
    );
  }
}