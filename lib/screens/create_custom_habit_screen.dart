import 'package:flutter/material.dart';

import '../widgets/icon_selector.dart';
import '../utils/emoji_util.dart';

class CreateCustomHabitScreen extends StatefulWidget {
  final String? templateName;
  final String? templateDescription;
  final String? templateIcon;

  const CreateCustomHabitScreen({
    super.key,
    this.templateName,
    this.templateDescription,
    this.templateIcon,
  });

  @override
  State<CreateCustomHabitScreen> createState() =>
      _CreateCustomHabitScreenState();
}

class _CreateCustomHabitScreenState extends State<CreateCustomHabitScreen> {
  final TextEditingController _nameController = TextEditingController();
  String selectedFrequency = 'Daily';
  String selectedIcon = '💪';
  int? selectedWeekday;
  int? selectedDayOfMonth;
  bool reminderEnabled = false;
  TimeOfDay reminderTime = const TimeOfDay(hour: 8, minute: 0);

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
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Workout',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              onChanged: (val) {
                _nameController.text = EmojiUtil.sanitizeText(val);
                _nameController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _nameController.text.length),
                );
              },
            ),

            const SizedBox(height: 32),

            // Icon section
            const Text(
              'Icon',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Container(
                    height: MediaQuery.of(context).size.height * 0.8,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: IconSelector(
                      initialIcon: selectedIcon,
                      onIconSelected: (icon) {
                        setState(() {
                          selectedIcon = icon;
                        });
                      },
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          selectedIcon,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .asMap()
                    .entries
                    .map((entry) {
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
                            color: isSelected
                                ? Colors.grey.shade400
                                : Colors.grey.shade200,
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
                    })
                    .toList(),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                onPressed: _nameController.text.trim().isEmpty
                    ? null
                    : () {
                        final habitData = <String, dynamic>{
                          'title': _nameController.text.trim(),
                          'icon': selectedIcon,
                          'createdAt': DateTime.now(),
                          'recurrence': selectedFrequency.toLowerCase(),
                          'timeMinutes':
                              reminderTime.hour * 60 + reminderTime.minute,
                          'streak': 0,
                          'bestStreak': 0,
                          'lastCompletedPeriod': null,
                          'lastEvaluatedPeriod': null,
                          'completionLog': <String>[],
                          if (selectedWeekday != null)
                            'weekday': selectedWeekday,
                          if (selectedDayOfMonth != null)
                            'dayOfMonth': selectedDayOfMonth,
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}