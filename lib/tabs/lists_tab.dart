import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/empty_state.dart';
import '../widgets/hover_scale.dart';
import '../utils/habit_utils.dart';

class ListsTab extends StatefulWidget {
  const ListsTab({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  State<ListsTab> createState() => _ListsTabState();
}

class _ListsTabState extends State<ListsTab> {
  bool _isReordering = false;
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final Box box = Hive.box('lists');
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (BuildContext context, Box<dynamic> box, Widget? child) {
        if (box.isEmpty) {
          return EmptyState(
            icon: Icons.list_alt,
            label: 'No List items yet',
            onAdd: widget.onAdd,
          );
        }

        // Collect all items first and sort by displayOrder
        final List<MapEntry<dynamic, Map<String, dynamic>>> allItems = [];
        for (int index = 0; index < box.length; index++) {
          final dynamic key = box.keyAt(index);
          final Map<String, dynamic> data = Map<String, dynamic>.from(box.get(key) as Map);
          
          // Add displayOrder if not present (for existing items)
          if (!data.containsKey('displayOrder')) {
            data['displayOrder'] = index;
            box.put(key, data);
          }
          
          allItems.add(MapEntry(key, data));
        }

        // Sort by display order
        allItems.sort((a, b) {
          final int orderA = a.value['displayOrder'] as int? ?? 0;
          final int orderB = b.value['displayOrder'] as int? ?? 0;
          return orderA.compareTo(orderB);
        });

        // Separate sorted items into pending and completed
        final List<MapEntry<dynamic, Map<String, dynamic>>> pendingItems = [];
        final List<MapEntry<dynamic, Map<String, dynamic>>> completedItems = [];

        for (final entry in allItems) {
          final bool completed = entry.value['completed'] as bool? ?? false;
          if (completed) {
            completedItems.add(entry);
          } else {
            pendingItems.add(entry);
          }
        }

        return Column(
          children: [
            // Header with reorder button
            if (box.isNotEmpty)
              _buildHeader(),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pending items section
                    if (pendingItems.isNotEmpty)
                      _buildPendingSection(pendingItems, box),
                    
                    // Completed items section
                    if (completedItems.isNotEmpty)
                      _buildCompletedSection(completedItems, box),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isReordering = !_isReordering;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isReordering ? Colors.orange : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isReordering ? Colors.orange.shade300 : Colors.grey.shade300,
                ),
              ),
              child: Icon(
                _isReordering ? Icons.done : Icons.reorder,
                size: 16,
                color: _isReordering ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingSection(List<MapEntry<dynamic, Map<String, dynamic>>> items, Box box) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Pending (${items.length})',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        _isReordering ? _buildReorderableList(items, box, false) : _buildNormalList(items, box, false),
      ],
    );
  }

  Widget _buildCompletedSection(List<MapEntry<dynamic, Map<String, dynamic>>> items, Box box) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _showCompleted = !_showCompleted;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                AnimatedRotation(
                  duration: const Duration(milliseconds: 300),
                  turns: _showCompleted ? 0.5 : 0.0,
                  child: Icon(
                    Icons.expand_more,
                    color: Colors.grey.shade600,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Completed (${items.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showCompleted)
          _buildNormalList(items, box, true),
      ],
    );
  }

  Widget _buildNormalList(List<MapEntry<dynamic, Map<String, dynamic>>> items, Box box, bool isCompleted) {
    return Column(
      children: items.map((entry) => _buildListItem(entry.key, entry.value, box, isCompleted)).toList(),
    );
  }

  Widget _buildReorderableList(List<MapEntry<dynamic, Map<String, dynamic>>> items, Box box, bool isCompleted) {
    if (isCompleted) {
      return _buildNormalList(items, box, isCompleted);
    }
    
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      onReorder: (int oldIndex, int newIndex) {
        _reorderListItems(items, oldIndex, newIndex, box);
      },
      itemBuilder: (context, index) {
        final entry = items[index];
        return _buildReorderableListItem(entry.key, entry.value, box, index);
      },
    );
  }

  void _reorderListItems(List<MapEntry<dynamic, Map<String, dynamic>>> items, int oldIndex, int newIndex, Box box) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // Update the displayOrder for each item based on their new position
    for (int i = 0; i < items.length; i++) {
      final key = items[i].key;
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

    setState(() {});
  }

  Widget _buildListItem(dynamic key, Map<String, dynamic> data, Box box, bool isCompleted) {
    final String title = data['title'] as String? ?? '';
    final bool completed = data['completed'] as bool? ?? false;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: HoverScale(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: completed ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(completed ? 0.02 : 0.04),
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
                'Edit Item',
                title,
              );
              if (newTitle != null && newTitle.trim().isNotEmpty) {
                final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                updated['title'] = newTitle.trim();
                box.put(key, updated);
              }
            },
            child: CheckboxListTile(
              value: completed,
              title: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  color: completed ? Colors.grey.shade500 : Colors.black87,
                ),
                child: Text(title),
              ),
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
  }

  Widget _buildReorderableListItem(dynamic key, Map<String, dynamic> data, Box box, int index) {
    final String title = data['title'] as String? ?? '';
    final bool completed = data['completed'] as bool? ?? false;
    
    return Container(
      key: ValueKey(key),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
      child: ListTile(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.drag_handle,
              color: Colors.grey.shade400,
              size: 20,
            ),
            const SizedBox(width: 8),
            Checkbox(
              value: completed,
              onChanged: (bool? value) {
                final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
                updated['completed'] = value ?? false;
                box.put(key, updated);
              },
            ),
          ],
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: () async {
          final String? newTitle = await editTextDialog(
            context,
            'Edit Item',
            title,
          );
          if (newTitle != null && newTitle.trim().isNotEmpty) {
            final Map<String, dynamic> updated = Map<String, dynamic>.from(data);
            updated['title'] = newTitle.trim();
            box.put(key, updated);
          }
        },
      ),
    );
  }
}