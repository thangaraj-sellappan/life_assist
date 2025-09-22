import 'package:flutter/material.dart';

class Habit {
  final String name;
  final IconData icon;

  Habit({required this.name, required this.icon});

  Map<String, dynamic> toJson() => {
    'name': name,
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily,
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    name: json['name'],
    icon: IconData(json['iconCodePoint'], fontFamily: json['iconFontFamily']),
  );
}
