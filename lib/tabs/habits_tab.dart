import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/safe_components.dart' as safe;
import '../utils/habit_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/hover_scale.dart';
import '../widgets/thumbs_buttons.dart';
import '../widgets/habits_header.dart';
import '../screens/habit_details_screen.dart';

class HabitsTab extends StatefulWidget {
  const HabitsTab({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  State<HabitsTab> createState() => _HabitsTabState();
}

class _HabitsTabState extends State<HabitsTab> with TickerProviderStateMixin {
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;
  late AnimationController _highlightController;
  late Animation<Color?> _highlightAnimation;
  late AnimationController _dayTransitionController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? _celebratingHabitKey;
  String? _highlightedHabitKey;
  DateTime _selectedDate = DateTime.now();
  DateTime _previousDate = DateTime.now();
  bool _showNonApplicableHabits = false;
  bool _isAnimating = false;
  bool _isReordering = false;

  @override
  void initState() {
    super.initState();

    // Celebration animation
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );

    // Highlight animation
    _highlightController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _highlightAnimation =
        ColorTween(begin: Colors.white, end: Colors.green.shade50).animate(
          CurvedAnimation(
            parent: _highlightController,
            curve: Curves.easeInOut,
          ),
        );

    // Day transition animation
    _dayTransitionController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _dayTransitionController,
        curve: Curves.easeInOut,
      ),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.3, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _dayTransitionController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Start initial animation
    _dayTransitionController.forward();
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _highlightController.dispose();
    _dayTransitionController.dispose();
    super.dispose();
  }

  void _celebrateCompletion(String habitKey) {
    setState(() {
      _celebratingHabitKey = habitKey;
      _highlightedHabitKey = habitKey;
    });

    // Start both animations
    _celebrationController.forward().then((_) {
      _celebrationController.reset();
      setState(() {
        _celebratingHabitKey = null;
      });
    });

    _highlightController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _highlightController.reverse().then((_) {
          setState(() {
            _highlightedHabitKey = null;
          });
        });
      });
    });
  }

  void _onDateSelected(DateTime date) async {
    if (_selectedDate.isSameDay(date)) return;

    // Simple state update without animation
    setState(() {
      _previousDate = _selectedDate;
      _selectedDate = date;
      _showNonApplicableHabits = false; // Reset toggle on date change
    });
  }

  bool _isCompletedForDate(Map data, DateTime date) {
    final List<String> completionLog = List<String>.from(
      data['completionLog'] as List? ?? [],
    );
    final String dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return completionLog.contains(dateStr);
  }

  bool _isHabitApplicableForDate(Map data, DateTime date) {
    // First check if habit was created before or on this date
    final DateTime createdAt = data['createdAt'] as DateTime? ?? DateTime.now();
    final DateTime dateOnly = DateTime(date.year, date.month, date.day);
    final DateTime createdOnly = DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
    );

    // If habit was created after this date, it's not applicable
    if (createdOnly.isAfter(dateOnly)) {
      return false;
    }

    final String recurrence = (data['recurrence'] as String?) ?? 'daily';

    switch (recurrence) {
      case 'daily':
        return true;
      case 'weekly':
        final int? targetWeekday = data['weekday'] as int?;
        if (targetWeekday == null) return true;
        // Flutter weekday: 1=Monday, 7=Sunday
        return date.weekday == targetWeekday;
      case 'monthly':
        final int? targetDay = data['dayOfMonth'] as int?;
        if (targetDay == null) return true;
        return date.day == targetDay;
      default:
        return true;
    }
  }

  bool _hasUserInteractedForDate(Map data, DateTime date) {
    final List<String> interactionLog = List<String>.from(
      data['interactionLog'] as List? ?? [],
    );
    final String dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return interactionLog.contains(dateStr);
  }

  String _calculateDailyScore(DateTime date, Box<dynamic> box) {
    int totalApplicableHabits = 0;
    int completedHabits = 0;

    for (int index = 0; index < box.length; index++) {
      final dynamic key = box.keyAt(index);
      final Map data = Map<String, dynamic>.from(box.get(key) as Map);

      // Check if habit is applicable for this date
      if (_isHabitApplicableForDate(data, date)) {
        totalApplicableHabits++;

        // Check if completed for this date
        if (_isCompletedForDate(data, date)) {
          completedHabits++;
        }
      }
    }

    if (totalApplicableHabits == 0) {
      return "No habits";
    }

    final percentage = (completedHabits / totalApplicableHabits * 100).round();
    return "$percentage%";
  }

  @override
  Widget build(BuildContext context) {
    Hive.openBox('habits');
    final Box box = Hive.box('habits');
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (BuildContext context, Box<dynamic> box, Widget? child) {
        // Separate habits into applicable and non-applicable
        final List<MapEntry<dynamic, Map<String, dynamic>>> applicableHabits =
            [];
        final List<MapEntry<dynamic, Map<String, dynamic>>>
        nonApplicableHabits = [];

        // Collect all habits first
        final List<MapEntry<dynamic, Map<String, dynamic>>> allHabits = [];
        for (int index = 0; index < box.length; index++) {
          final dynamic key = box.keyAt(index);
          final Map data = Map<String, dynamic>.from(box.get(key) as Map);

          // Evaluate missed occurrences and update streak if needed
          final Map<String, dynamic>? maybeUpdated = evaluateHabitIfMissed(
            data,
          );
          if (maybeUpdated != null) {
            box.put(key, maybeUpdated);
          }

          final Map<String, dynamic> finalData =
              maybeUpdated ?? Map<String, dynamic>.from(data);
              
          // Add displayOrder if not present (for existing habits)
          if (!finalData.containsKey('displayOrder')) {
            finalData['displayOrder'] = index;
            box.put(key, finalData);
          }

          allHabits.add(MapEntry(key, finalData));
        }

        // Sort by display order
        allHabits.sort((a, b) {
          final int orderA = a.value['displayOrder'] as int? ?? 0;
          final int orderB = b.value['displayOrder'] as int? ?? 0;
          return orderA.compareTo(orderB);
        });

        // Now separate into applicable and non-applicable
        for (final entry in allHabits) {
          if (_isHabitApplicableForDate(entry.value, _selectedDate)) {
            applicableHabits.add(entry);
          } else {
            nonApplicableHabits.add(entry);
          }
        }

        final Widget content = _isReordering
            ? _buildReorderableList(applicableHabits, nonApplicableHabits, box)
            : _buildNormalList(applicableHabits, nonApplicableHabits);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HabitsHeader(
              selectedDate: _selectedDate,
              onDateSelected: _onDateSelected,
              isReordering: _isReordering,
              onToggleReordering: box.isNotEmpty
                  ? () {
                      setState(() {
                        _isReordering = !_isReordering;
                      });
                    }
                  : null,
              showReorderButton: box.isNotEmpty,
              dailyScore: _calculateDailyScore(_selectedDate, box),
              calculateDailyScore: _calculateDailyScore,
            ),
            if (box.isEmpty)
              Expanded(
                child: EmptyState(
                  icon: Icons.whatshot,
                  label: 'No Habits yet',
                  onAdd: widget.onAdd,
                ),
              )
            else
              Expanded(child: content),
          ],
        );
      },
    );
  }

  Widget _buildNormalList(
    List<MapEntry<dynamic, Map<String, dynamic>>> applicableHabits,
    List<MapEntry<dynamic, Map<String, dynamic>>> nonApplicableHabits,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Applicable habits with staggered animation
          ...applicableHabits.asMap().entries.map((mapEntry) {
            final index = mapEntry.key;
            final entry = mapEntry.value;
            return _buildAnimatedHabitTile(entry.key, entry.value, index);
          }),

          // Non-applicable habits section
          if (nonApplicableHabits.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildAnimatedToggleSection(
              nonApplicableHabits.length,
              applicableHabits.length,
            ),
            if (_showNonApplicableHabits) ...[
              const SizedBox(height: 8),
              ...nonApplicableHabits.asMap().entries.map((mapEntry) {
                final index = mapEntry.key;
                final entry = mapEntry.value;
                return _buildAnimatedHabitTile(
                  entry.key,
                  entry.value,
                  applicableHabits.length + index + 1,
                  isNonApplicable: true,
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildReorderableList(
    List<MapEntry<dynamic, Map<String, dynamic>>> applicableHabits,
    List<MapEntry<dynamic, Map<String, dynamic>>> nonApplicableHabits,
    Box box,
  ) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: applicableHabits.length,
      onReorder: (int oldIndex, int newIndex) {
        _reorderHabits(applicableHabits, oldIndex, newIndex, box);
      },
      itemBuilder: (context, index) {
        final entry = applicableHabits[index];
        return _buildReorderableHabitTile(entry.key, entry.value, index);
      },
    );
  }

  void _reorderHabits(
    List<MapEntry<dynamic, Map<String, dynamic>>> habits,
    int oldIndex,
    int newIndex,
    Box box,
  ) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // Simple approach: update the displayOrder for each habit based on their new position
    for (int i = 0; i < habits.length; i++) {
      final key = habits[i].key;
      final data = Map<String, dynamic>.from(box.get(key) as Map);
      
      // Calculate new order
      int updatedOrder;
      if (i == oldIndex) {
        // This is the moved item
        updatedOrder = newIndex;
      } else if (oldIndex < newIndex) {
        // Moving down: items between oldIndex and newIndex move up
        if (i > oldIndex && i <= newIndex) {
          updatedOrder = i - 1;
        } else {
          updatedOrder = i;
        }
      } else {
        // Moving up: items between newIndex and oldIndex move down
        if (i >= newIndex && i < oldIndex) {
          updatedOrder = i + 1;
        } else {
          updatedOrder = i;
        }
      }
      
      data['displayOrder'] = updatedOrder;
      box.put(key, data);
    }

    setState(() {
      // Trigger rebuild to reflect new order
    });
  }

  Widget _buildReorderableHabitTile(
    dynamic key,
    Map<String, dynamic> data,
    int index,
  ) {
    final String title = data['title'] as String? ?? '';
    final String icon = data['icon'] as String? ?? '💪';
    final bool completedForSelected = _isCompletedForDate(data, _selectedDate);
    final int streak = data['streak'] as int? ?? 0;

    return Container(
      key: ValueKey(key),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.drag_handle,
                color: Colors.grey.shade500,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 32)),
              ),
            ),
          ],
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(formatRecurrenceSummary(data)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$streak 🔥',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: completedForSelected
                    ? Colors.green
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                completedForSelected ? Icons.check : Icons.circle_outlined,
                size: 16,
                color: completedForSelected ? Colors.white : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleHabitCompletion(
    Box box,
    dynamic key,
    Map<String, dynamic> data,
    bool completed,
  ) {
    final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
    final String periodKey = currentPeriodKey(updated);
    final List<String> completionLog = List<String>.from(
      updated['completionLog'] as List? ?? [],
    );

    final DateTime now = DateTime.now();
    final String today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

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

  Widget _buildAnimatedHabitTile(
    dynamic key,
    Map<String, dynamic> data,
    int index, {
    bool isNonApplicable = false,
  }) {
    // Limit stagger effect to prevent excessive delays
    final clampedIndex = math.min(index, 5);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (clampedIndex * 80)),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final scaleValue = 0.8 + (0.2 * value);
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Transform.scale(
            scale: scaleValue,
            child: Opacity(
              opacity: value,
              child: _buildHabitTile(
                key,
                data,
                isNonApplicable: isNonApplicable,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedToggleSection(int nonApplicableCount, int baseIndex) {
    final clampedIndex = math.min(baseIndex, 5);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (clampedIndex * 60)),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final scaleValue = 0.9 + (0.1 * value);
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Transform.scale(
            scale: scaleValue,
            child: Opacity(
              opacity: value,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showNonApplicableHabits = !_showNonApplicableHabits;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _showNonApplicableHabits
                          ? Colors.grey.shade200
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _showNonApplicableHabits
                            ? Colors.grey.shade400
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        AnimatedRotation(
                          duration: const Duration(milliseconds: 300),
                          turns: _showNonApplicableHabits ? 0.5 : 0.0,
                          child: Icon(
                            Icons.expand_more,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Other habits ($nonApplicableCount)',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHabitTile(
    dynamic key,
    Map<String, dynamic> data, {
    bool isNonApplicable = false,
  }) {
    final String keyStr = key.toString();
    final String title = data['title'] as String? ?? '';
    final String icon = data['icon'] as String? ?? '💪';
    final bool completedForSelected = _isCompletedForDate(data, _selectedDate);
    final bool hasInteracted = _hasUserInteractedForDate(data, _selectedDate);
    final int streak = data['streak'] as int? ?? 0;

    final bool isCelebrating = _celebratingHabitKey == keyStr;
    final bool isHighlighted = _highlightedHabitKey == keyStr;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Stack(
        children: [
          HoverScale(
            child: AnimatedBuilder(
              animation: _highlightAnimation,
              builder: (context, child) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? _highlightAnimation.value
                        : (completedForSelected
                              ? Colors.grey.shade100
                              : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: isHighlighted
                            ? Colors.green.withOpacity(0.2)
                            : Colors.black.withOpacity(
                                completedForSelected ? 0.02 : 0.04,
                              ),
                        blurRadius: isHighlighted ? 20 : 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: isHighlighted
                        ? Border.all(color: Colors.green.shade300, width: 2)
                        : (isNonApplicable
                              ? Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                )
                              : (completedForSelected
                                    ? Border.all(
                                        color: Colors.grey.shade200,
                                        width: 1,
                                      )
                                    : null)),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        // Habit Icon
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: completedForSelected
                                  ? 0.4
                                  : (isNonApplicable ? 0.5 : 1.0),
                              child: Text(
                                icon,
                                style: TextStyle(
                                  fontSize: 32,
                                  color: completedForSelected
                                      ? Colors.grey.shade600
                                      : (isNonApplicable ? Colors.grey : null),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 300),
                                style:
                                    Theme.of(
                                      context,
                                    ).textTheme.titleMedium?.copyWith(
                                      color: completedForSelected
                                          ? Colors.grey.shade500
                                          : (isNonApplicable
                                                ? Colors.grey.shade600
                                                : null),
                                    ) ??
                                    const TextStyle(),
                                child: Text(title),
                              ),
                              const SizedBox(height: 4),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 300),
                                style:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: completedForSelected
                                          ? Colors.grey.shade400
                                          : (isNonApplicable
                                                ? Colors.grey.shade500
                                                : null),
                                    ) ??
                                    const TextStyle(),
                                child: Text(formatRecurrenceSummary(data)),
                              ),
                              if (isNonApplicable)
                                Text(
                                  'Not applicable for this day',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade400,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity: completedForSelected
                              ? 0.5
                              : (isNonApplicable ? 0.6 : 1.0),
                          child: safe.SafeText(
                            '$streak 🔥',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: completedForSelected
                                      ? Colors.grey.shade500
                                      : (isNonApplicable
                                            ? Colors.grey.shade500
                                            : null),
                                ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (!isNonApplicable)
                          ThumbsButtons(
                            completed: completedForSelected,
                            hasInteracted: hasInteracted,
                            onThumbsUp: () {
                              final bool wasCompleted = completedForSelected;
                              _toggleHabitCompletionForDate(
                                Hive.box('habits'),
                                key,
                                Map<String, dynamic>.from(data),
                                true,
                                _selectedDate,
                              );
                              // Only celebrate if it wasn't already completed
                              if (!wasCompleted) {
                                _celebrateCompletion(keyStr);
                              }
                            },
                            onThumbsDown: () {
                              _toggleHabitCompletionForDate(
                                Hive.box('habits'),
                                key,
                                Map<String, dynamic>.from(data),
                                false,
                                _selectedDate,
                              );
                            },
                          )
                        else
                          Container(
                            width:
                                88, // Same width as ThumbsButtons to maintain alignment
                            height: 40,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Celebration animation overlay
          if (isCelebrating && !isNonApplicable)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _celebrationAnimation,
                builder: (context, child) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        // Confetti effect
                        ...List.generate(8, (i) {
                          final double angle = (i * 45) * 3.14159 / 180;
                          final double distance =
                              _celebrationAnimation.value * 100;
                          return Positioned(
                            left: 200 + (distance * 0.8) * math.cos(angle),
                            top: 50 + (distance * 0.8) * math.sin(angle),
                            child: Transform.scale(
                              scale: _celebrationAnimation.value,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: [
                                    Colors.yellow,
                                    Colors.orange,
                                    Colors.red,
                                    Colors.pink,
                                    Colors.purple,
                                    Colors.blue,
                                    Colors.green,
                                    Colors.amber,
                                  ][i],
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }),

                        // Center celebration text
                        Center(
                          child: Transform.scale(
                            scale: _celebrationAnimation.value,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '🎉 Great job! 🎉',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _toggleHabitCompletionForDate(
    Box box,
    dynamic key,
    Map<String, dynamic> data,
    bool completed,
    DateTime date,
  ) {
    final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
    final List<String> completionLog = List<String>.from(
      updated['completionLog'] as List? ?? [],
    );
    final List<String> interactionLog = List<String>.from(
      updated['interactionLog'] as List? ?? [],
    );

    final String dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    // Track that user interacted with this habit on this date
    if (!interactionLog.contains(dateStr)) {
      interactionLog.add(dateStr);
      updated['interactionLog'] = interactionLog;
    }

    if (completed) {
      // Mark as completed for the selected date
      if (!completionLog.contains(dateStr)) {
        completionLog.add(dateStr);
        updated['completionLog'] = completionLog;

        // Update current period and streak if this is today
        final DateTime now = DateTime.now();
        final String today =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        if (dateStr == today) {
          final String periodKey = currentPeriodKey(updated);
          updated['lastCompletedPeriod'] = periodKey;
          updated['lastEvaluatedPeriod'] = periodKey;
        }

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
      // Mark as not completed for the selected date
      if (completionLog.contains(dateStr)) {
        completionLog.remove(dateStr);
        updated['completionLog'] = completionLog;

        // Update current period and streak if this is today
        final DateTime now = DateTime.now();
        final String today =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        if (dateStr == today) {
          final String periodKey = currentPeriodKey(updated);
          updated['lastCompletedPeriod'] = null;
          updated['lastEvaluatedPeriod'] = periodKey;
        }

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
}
