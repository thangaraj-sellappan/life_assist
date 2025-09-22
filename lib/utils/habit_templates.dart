import '../models/habbit_template.dart';

// Pre-defined habit templates
final List<HabitTemplate> habitTemplates = [
  // Popular
  HabitTemplate(
    name: 'Gym Workout',
    description: 'Crush a gym session',
    category: 'Popular',
    icon: '🏋️',
  ),
  HabitTemplate(
    name: '7h Sleep',
    description: 'Rest and recharge fully',
    category: 'Popular',
    icon: '💤',
  ),
  HabitTemplate(
    name: '10k Steps',
    description: 'Walk your way to wellness',
    category: 'Popular',
    icon: '🚶',
  ),
  HabitTemplate(
    name: 'Make Bed',
    description: 'Start your day with order',
    category: 'Popular',
    icon: '🛏️',
  ),
  HabitTemplate(
    name: 'Book Progress',
    description: 'Read a few pages daily',
    category: 'Popular',
    icon: '📚',
  ),
  HabitTemplate(
    name: 'Gratitude Journal',
    description: 'Reflect on what matters',
    category: 'Popular',
    icon: '📝',
  ),

  // Lifestyle
  HabitTemplate(
    name: 'Make Bed',
    description: 'Start your day with order',
    category: 'Lifestyle',
    icon: '🛏️',
  ),
  HabitTemplate(
    name: 'Cold Shower',
    description: 'Start your day with energy!',
    category: 'Lifestyle',
    icon: '🚿',
  ),
  HabitTemplate(
    name: 'Digital Sunset',
    description: 'Unplug before bedtime',
    category: 'Lifestyle',
    icon: '📵',
  ),
  HabitTemplate(
    name: 'Daily Tidy',
    description: 'Keep your space serene',
    category: 'Lifestyle',
    icon: '🧹',
  ),
  HabitTemplate(
    name: 'Gratitude Journal',
    description: 'Reflect on what matters',
    category: 'Lifestyle',
    icon: '📝',
  ),
  HabitTemplate(
    name: 'Meal Prep',
    description: 'Plan ahead, eat well',
    category: 'Lifestyle',
    icon: '🍱',
  ),
  HabitTemplate(
    name: 'Social Disconnect',
    description: 'Reclaim your time',
    category: 'Lifestyle',
    icon: '📴',
  ),

  // Sports
  HabitTemplate(
    name: 'Gym Workout',
    description: 'Crush a gym session',
    category: 'Sports',
    icon: '🏋️',
  ),
  HabitTemplate(
    name: '10k Steps',
    description: 'Walk your way to wellness',
    category: 'Sports',
    icon: '🚶',
  ),
  HabitTemplate(
    name: 'Yoga',
    description: 'Stretch and find your calm',
    category: 'Sports',
    icon: '🧘',
  ),
  HabitTemplate(
    name: 'Stretching',
    description: 'Loosen up, feel flexible',
    category: 'Sports',
    icon: '🤸',
  ),
  HabitTemplate(
    name: 'Lunch Walk',
    description: 'Step outside, clear your mind',
    category: 'Sports',
    icon: '🚶',
  ),
  HabitTemplate(
    name: 'Hike',
    description: 'Explore nature, recharge',
    category: 'Sports',
    icon: '🥾',
  ),

  // Health
  HabitTemplate(
    name: 'Take Vitamins',
    description: 'Fuel your body with essentials',
    category: 'Health',
    icon: '💊',
  ),
  HabitTemplate(
    name: 'Floss Teeth',
    description: 'Keep your smile shining',
    category: 'Health',
    icon: '🦷',
  ),
  HabitTemplate(
    name: '7h Sleep',
    description: 'Rest and recharge fully',
    category: 'Health',
    icon: '💤',
  ),
  HabitTemplate(
    name: 'Morning Water',
    description: 'Hydrate to kickstart your day',
    category: 'Health',
    icon: '💧',
  ),
  HabitTemplate(
    name: 'Balanced Meals',
    description: 'Nourish your body mindfully',
    category: 'Health',
    icon: '🥗',
  ),
  HabitTemplate(
    name: 'Skin Care',
    description: 'Glow inside and out',
    category: 'Health',
    icon: '🧴',
  ),

  // Break bad habits
  HabitTemplate(
    name: 'No Smoking',
    description: 'Breathe freely, live fully',
    category: 'Break bad habits',
    icon: '🚭',
  ),
  HabitTemplate(
    name: 'Alcohol Free',
    description: 'Stay clear and focused',
    category: 'Break bad habits',
    icon: '🚫',
  ),
  HabitTemplate(
    name: 'Sugar Resist',
    description: 'Choose health over cravings',
    category: 'Break bad habits',
    icon: '🍭',
  ),
  HabitTemplate(
    name: 'Social Media Limit',
    description: 'Reclaim your time and focus',
    category: 'Break bad habits',
    icon: '📱',
  ),
  HabitTemplate(
    name: 'No Snooze',
    description: 'Rise with purpose',
    category: 'Break bad habits',
    icon: '⏰',
  ),
  HabitTemplate(
    name: 'Skip Processed Food',
    description: 'Choose whole, feel whole',
    category: 'Break bad habits',
    icon: '🥬',
  ),
];

final List<String> categories = [
  'Popular',
  'Lifestyle',
  'Sports',
  'Health',
  'Break bad habits',
];