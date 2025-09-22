import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'score_calendar_view.dart';

class HabitsHeader extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final bool isReordering;
  final VoidCallback? onToggleReordering;
  final bool showReorderButton;
  final String? dailyScore;
  final String Function(DateTime, Box<dynamic>)? calculateDailyScore;
  
  const HabitsHeader({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.isReordering = false,
    this.onToggleReordering,
    this.showReorderButton = false,
    this.dailyScore,
    this.calculateDailyScore,
  });

  @override
  State<HabitsHeader> createState() => _HabitsHeaderState();
}

class _HabitsHeaderState extends State<HabitsHeader> {
  late PageController _pageController;
  late DateTime _currentMonth;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
    _pageController = PageController(
      initialPage: 120, // Start at middle page for infinite scrolling
    );
    _scrollController = ScrollController();
    
    // Auto-scroll to today's date when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _scrollToToday();
        }
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToToday() {
    if (!_scrollController.hasClients) return;
    
    try {
      final double screenWidth = MediaQuery.of(context).size.width;
      final double itemWidth = (screenWidth - 32) / 7 + 4; // width + margin
      
      // Today is at index 30, calculate scroll position to center it
      final double todayOffset = (30 * itemWidth) - (screenWidth / 2) + (itemWidth / 2);
      
      // Animate to the calculated position
      _scrollController.animateTo(
        todayOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      // Fallback: scroll to approximately middle
      if (_scrollController.position.maxScrollExtent > 0) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent * 0.5,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _scrollToCurrentDate() {
    if (_scrollController.hasClients) {
      _scrollToToday();
    }
  }


  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<String> dows = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    String monthName(int m) => <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ][m - 1];

    // Generate a longer date range for scrolling (30 past + today + 30 future = 61 days)
    // This allows users to scroll to any date within ~2 months range
    final DateTime startDate = now.subtract(const Duration(days: 30));
    final List<DateTime> allDays = List<DateTime>.generate(
      61, // 30 past + today + 30 future
      (int i) => startDate.add(Duration(days: i)),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 70,
            width: double.infinity,
            color: Colors.white.withOpacity(0.6),
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: allDays.length,
              itemBuilder: (context, index) {
                final DateTime d = allDays[index];
                final bool isToday =
                    d.year == now.year &&
                    d.month == now.month &&
                    d.day == now.day;
                final bool isSelected =
                    d.year == widget.selectedDate.year &&
                    d.month == widget.selectedDate.month &&
                    d.day == widget.selectedDate.day;
                
                return Container(
                  width: (MediaQuery.of(context).size.width - 32) / 7, // Show exactly 7 days
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () {
                      widget.onDateSelected(d);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.transparent,
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            dows[(d.weekday - 1) % 7],
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isToday ? Colors.black87 : Colors.grey.shade600,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? Colors.black87
                                  : (isSelected ? Colors.blue : Colors.transparent),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${d.day}',
                              style: TextStyle(
                                color: (isToday || isSelected)
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side - Calendar button with score
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (widget.calculateDailyScore != null) {
                            _showScoreCalendar();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '${monthName(widget.selectedDate.month)} ${widget.selectedDate.day}, ${widget.selectedDate.year}',
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: Colors.blue.shade600,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.dailyScore != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getScoreColor(widget.dailyScore!).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getScoreColor(widget.dailyScore!).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            widget.dailyScore!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _getScoreColor(widget.dailyScore!),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Right side - Action buttons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.showReorderButton) ...[
                      GestureDetector(
                        onTap: widget.onToggleReordering,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.isReordering ? Colors.orange : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: widget.isReordering ? Colors.orange.shade300 : Colors.grey.shade300,
                            ),
                          ),
                          child: Icon(
                            widget.isReordering ? Icons.done : Icons.reorder,
                            size: 16,
                            color: widget.isReordering ? Colors.white : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // Today button
                    GestureDetector(
                      onTap: () {
                        final now = DateTime.now();
                        widget.onDateSelected(now);
                        _scrollToCurrentDate();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.today,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _weekdayName(int wd) =>
      <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][wd - 1];

  void _showScoreCalendar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ScoreCalendarView(
        selectedDate: widget.selectedDate,
        onDateSelected: widget.onDateSelected,
        calculateDailyScore: widget.calculateDailyScore!,
      ),
    );
  }

  Color _getScoreColor(String score) {
    if (score == "No habits") {
      return Colors.grey;
    }
    
    // Handle percentage format (e.g., "75%")
    if (score.endsWith('%')) {
      final percentageStr = score.substring(0, score.length - 1);
      final percentage = int.tryParse(percentageStr) ?? 0;
      
      if (percentage == 100) {
        return Colors.green; // 100% completion
      } else if (percentage >= 80) {
        return Colors.lightGreen; // 80-99% completion
      } else if (percentage >= 50) {
        return Colors.orange; // 50-79% completion
      } else if (percentage > 0) {
        return Colors.redAccent; // 1-49% completion
      } else {
        return Colors.red; // 0% completion
      }
    }
    
    // Fallback for old format (shouldn't be needed anymore)
    return Colors.grey;
  }
}