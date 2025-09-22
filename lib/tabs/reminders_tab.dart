import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/empty_state.dart';
import '../widgets/hover_scale.dart';
import '../utils/habit_utils.dart';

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
          return EmptyState(
            icon: Icons.access_time,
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
              child: HoverScale(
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
                      final String? newTitle = await editTextDialog(
                        context,
                        'Edit Reminder',
                        title,
                      );
                      if (newTitle != null && newTitle.trim().isNotEmpty) {
                        final Map<String, dynamic> updated =
                            Map<String, dynamic>.from(data);
                        updated['title'] = newTitle.trim();
                        box.put(key, updated);
                      }
                    },
                    child: ListTile(
                      leading: const Icon(Icons.alarm),
                      title: Text(title),
                      subtitle: dueAt != null
                          ? Text('${dueAt.toLocal()}')
                          : null,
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