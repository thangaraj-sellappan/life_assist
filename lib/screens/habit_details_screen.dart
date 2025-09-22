import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/safe_components.dart' as safe;
import '../utils/habit_utils.dart';
import '../services/notification_service.dart';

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
    box = Hive.box('habits');
  }

  @override
  Widget build(BuildContext context) {
    final String title = habitData['title'] as String? ?? '';
    final int streak = habitData['streak'] as int? ?? 0;
    final int bestStreak = habitData['bestStreak'] as int? ?? 0;
    final List<String> completionLog = List<String>.from(
      habitData['completionLog'] as List? ?? [],
    );
    final DateTime createdAt =
        habitData['createdAt'] as DateTime? ?? DateTime.now();
    final String recurrence = habitData['recurrence'] as String? ?? 'daily';

    // Calculate total repetitions
    final int totalRepetitions = completionLog.length;

    // Calculate completion rate (last 60 days)
    final DateTime now = DateTime.now();
    final DateTime sixtyDaysAgo = now.subtract(const Duration(days: 60));
    final int daysSinceCreation = now.difference(createdAt).inDays;
    final int relevantDays = daysSinceCreation < 60
        ? daysSinceCreation + 1
        : 60;

    final int completedDays = completionLog.where((dateStr) {
      final date = DateTime.parse(dateStr);
      return date.isAfter(sixtyDaysAgo) &&
          date.isBefore(now.add(const Duration(days: 1)));
    }).length;

    final double completionRate = relevantDays > 0
        ? (completedDays / relevantDays) * 100
        : 0;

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
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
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
            // Activity History Card - Made prominent and moved to top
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
                    'Activity History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Enhanced calendar heatmap - made larger and more visible
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 180,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _buildMonthlyGrids(completionLog),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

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
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        safe.SafeText(
                          '$streak ${safe.safeEmoji('🔥', '⭐')}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 60, color: Colors.grey.shade300),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Best Streak',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$bestStreak 🔥',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 60, color: Colors.grey.shade300),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Total Done',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$totalRepetitions',
                          style: const TextStyle(
                            fontSize: 16,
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

            // Details Summary Card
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Frequency',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recurrence.substring(0, 1).toUpperCase() + recurrence.substring(1),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Started On',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(createdAt),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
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

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ],
    );
  }

  Color _getCompletionColor(double completionRate) {
    if (completionRate >= 90) {
      return Colors.green;
    } else if (completionRate >= 70) {
      return Colors.lightGreen;
    } else if (completionRate >= 50) {
      return Colors.orange;
    } else if (completionRate > 0) {
      return Colors.redAccent;
    } else {
      return Colors.red;
    }
  }

  List<Widget> _buildMonthlyGrids(List<String> completionLog) {
    final DateTime now = DateTime.now();
    final List<Widget> monthGrids = [];
    
    // Show last 3 months including current month
    for (int i = 2; i >= 0; i--) {
      final DateTime monthDate = DateTime(now.year, now.month - i, 1);
      monthGrids.add(_buildSingleMonthGrid(monthDate, completionLog));
      // Remove spacing between months for merged view
    }
    
    return monthGrids;
  }
  
  Widget _buildSingleMonthGrid(DateTime month, List<String> completionLog) {
    const monthNames = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final DateTime firstDay = DateTime(month.year, month.month, 1);
    final DateTime lastDay = DateTime(month.year, month.month + 1, 0);
    final DateTime now = DateTime.now();
    
    // Calculate starting position (which weekday the month starts on)
    int startingWeekday = firstDay.weekday; // 1 = Monday, 7 = Sunday
    int daysInMonth = lastDay.day;
    
    List<Widget> dayWidgets = [];
    
    // Add empty spaces for days before the month starts
    for (int i = 1; i < startingWeekday; i++) {
      dayWidgets.add(Container(
        width: 18,
        height: 18,
        margin: const EdgeInsets.all(1),
      ));
    }
    
    // Add days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final DateTime currentDate = DateTime(month.year, month.month, day);
      final String dateStr = 
          '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      final bool isCompleted = completionLog.contains(dateStr);
      final bool isToday = currentDate.year == now.year && 
                         currentDate.month == now.month && 
                         currentDate.day == now.day;
      final bool isFuture = currentDate.isAfter(now);
      
      Color boxColor;
      if (isFuture) {
        boxColor = Colors.grey.shade100;
      } else if (isCompleted) {
        boxColor = Colors.grey.shade700;
      } else {
        boxColor = Colors.grey.shade200;
      }
      
      dayWidgets.add(
        GestureDetector(
          onTap: isFuture ? null : () {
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
            width: 18,
            height: 18,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(3),
              border: isToday 
                  ? Border.all(color: Colors.blue, width: 2)
                  : null,
            ),
          ),
        ),
      );
    }
    
    return Column(
      children: [
        Text(
          '${monthNames[month.month]} ${month.year}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 150,
          child: Wrap(
            children: dayWidgets,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _editHabit() async {
    await editHabitOptions(context, box, widget.habitKey, habitData);
    // Refresh the habit data after editing
    setState(() {
      habitData = Map<String, dynamic>.from(box.get(widget.habitKey) as Map);
    });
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
            onPressed: () async {
              // Cancel notification for this habit
              await NotificationService.cancelHabitReminder(widget.habitKey.hashCode);
              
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

  int _calculateStreak(List<String> completionLog) {
    if (completionLog.isEmpty) return 0;

    final DateTime now = DateTime.now();
    final String today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (!completionLog.contains(today)) return 0;

    int streak = 1;
    DateTime currentDate = now.subtract(const Duration(days: 1));

    while (true) {
      final String dateStr =
          '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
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

    final sortedDates =
        completionLog.map((dateStr) => DateTime.parse(dateStr)).toList()
          ..sort();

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
}