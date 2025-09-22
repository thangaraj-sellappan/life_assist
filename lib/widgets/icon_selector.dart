import 'package:flutter/material.dart';
import '../utils/icon_categories.dart';

class IconSelector extends StatefulWidget {
  final String? initialIcon;
  final Function(String) onIconSelected;

  const IconSelector({
    super.key,
    this.initialIcon,
    required this.onIconSelected,
  });

  @override
  State<IconSelector> createState() => _IconSelectorState();
}

class _IconSelectorState extends State<IconSelector> with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  String selectedIcon = '💪';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    selectedIcon = widget.initialIcon ?? '💪';
    _textController.text = selectedIcon;
    _tabController = TabController(length: iconCategories.length, vsync: this);
  }

  @override
  void dispose() {
    _textController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Choose an Icon',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                selectedIcon,
                style: const TextStyle(fontSize: 32),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Text input for custom emoji/icon
          TextField(
            controller: _textController,
            decoration: InputDecoration(
              labelText: 'Type emoji or icon',
              hintText: '💪 or enter any emoji',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                setState(() {
                  selectedIcon = value.characters.first;
                  widget.onIconSelected(selectedIcon);
                });
              }
            },
            maxLength: 2,
          ),
          
          const SizedBox(height: 16),
          
          // Category tabs
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: iconCategories.keys.map((category) => Tab(text: category)).toList(),
          ),
          
          const SizedBox(height: 16),
          
          // Icon grid with tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: iconCategories.values.map((icons) {
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: icons.length,
                  itemBuilder: (context, index) {
                    final icon = icons[index];
                    final isSelected = icon == selectedIcon;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIcon = icon;
                          _textController.text = icon;
                          widget.onIconSelected(selectedIcon);
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue.shade100 : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: isSelected 
                            ? Border.all(color: Colors.blue, width: 2)
                            : Border.all(color: Colors.grey.shade200),
                        ),
                        child: Center(
                          child: Text(
                            icon,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

