import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'my_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  // Open boxes for each feature area
  await Hive.openBox('habbits');
  await Hive.openBox('reminders');
  await Hive.openBox('lists');
  runApp(const MyApp());
}





