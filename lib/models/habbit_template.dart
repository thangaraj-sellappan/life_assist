class HabitTemplate {
  final String name;
  final String description;
  final String category;
  final String icon;

  const HabitTemplate({
    required this.name,
    required this.description,
    required this.category,
    this.icon = '💪',
  });

  factory HabitTemplate.fromJson(Map<String, dynamic> json) {
    return HabitTemplate(
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String? ?? '💪',
    );
  }
}
