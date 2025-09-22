import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ScoreCalendarView extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final String Function(DateTime, Box<dynamic>) calculateDailyScore;

  const ScoreCalendarView({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.calculateDailyScore,
  });

  @override
  State<ScoreCalendarView> createState() => _ScoreCalendarViewState();
}

class _ScoreCalendarViewState extends State<ScoreCalendarView> {
  late DateTime _currentMonth;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(widget.selectedDate.year, widget.selectedDate.month);
    _pageController = PageController(initialPage: 1000); // Start at middle page for infinite scrolling
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Habit Scores Calendar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + (page - 1000));
                });
              },
              itemBuilder: (context, page) {
                final monthOffset = page - 1000;
                final month = DateTime(_currentMonth.year, _currentMonth.month + monthOffset);
                return _buildMonthView(month);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthView(DateTime month) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                _getMonthYearString(month),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Weekday headers
          Row(
            children: _buildWeekdayHeaders(),
          ),
          
          const SizedBox(height: 8),
          
          // Calendar grid
          Expanded(
            child: _buildCalendarGrid(month),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildWeekdayHeaders() {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays.map((day) {
      return Expanded(
        child: Center(
          child: Text(
            day,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildCalendarGrid(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startingWeekday = firstDay.weekday; // 1 = Monday
    final daysInMonth = lastDay.day;
    
    final List<Widget> dayWidgets = [];
    
    // Add empty cells for days before the month starts
    for (int i = 1; i < startingWeekday; i++) {
      dayWidgets.add(const SizedBox());
    }
    
    // Add day cells
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      dayWidgets.add(_buildDayCell(date));
    }
    
    return GridView.count(
      crossAxisCount: 7,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: dayWidgets,
    );
  }

  Widget _buildDayCell(DateTime date) {
    final isSelected = widget.selectedDate.year == date.year &&
        widget.selectedDate.month == date.month &&
        widget.selectedDate.day == date.day;
    final isToday = DateTime.now().year == date.year &&
        DateTime.now().month == date.month &&
        DateTime.now().day == date.day;
    final isFuture = date.isAfter(DateTime.now());
    
    final Box<dynamic> box = Hive.box('habits');
    final score = widget.calculateDailyScore(date, box);
    final scoreColor = _getScoreColor(score);
    
    // Determine background color based on priority: selected > today > score
    Color backgroundColor;
    Color textColor;
    Color borderColor;
    
    if (isSelected) {
      backgroundColor = Colors.blue.shade600;
      textColor = Colors.white;
      borderColor = Colors.blue.shade600;
    } else if (isToday) {
      backgroundColor = Colors.grey.shade800;
      textColor = Colors.white;
      borderColor = Colors.grey.shade800;
    } else if (!isFuture && score != "No habits") {
      backgroundColor = scoreColor.withOpacity(0.8);
      textColor = Colors.white;
      borderColor = scoreColor;
    } else {
      backgroundColor = Colors.grey.shade50;
      textColor = isFuture ? Colors.grey.shade400 : Colors.grey.shade700;
      borderColor = Colors.grey.shade200;
    }
    
    return GestureDetector(
      onTap: () {
        widget.onDateSelected(date);
        Navigator.of(context).pop();
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (!isFuture && score != "No habits") ...[
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  score,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: scoreColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getMonthYearString(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Color _getScoreColor(String score) {
    if (score == "No habits") {
      return Colors.grey;
    }
    
    if (score.endsWith('%')) {
      final percentageStr = score.substring(0, score.length - 1);
      final percentage = int.tryParse(percentageStr) ?? 0;
      
      if (percentage == 100) {
        return Colors.green;
      } else if (percentage >= 80) {
        return Colors.lightGreen;
      } else if (percentage >= 50) {
        return Colors.orange;
      } else if (percentage > 0) {
        return Colors.redAccent;
      } else {
        return Colors.red;
      }
    }
    
    return Colors.grey;
  }
}