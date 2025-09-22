import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'my_app.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Hive.initFlutter();
    // Open boxes for each feature area
    await Hive.openBox('habits');
    await Hive.openBox('reminders');
    await Hive.openBox('lists');
    
    // Initialize notification service (don't let this block app startup)
    NotificationService.initialize().catchError((error) {
      debugPrint('Warning: Failed to initialize notifications: $error');
    });
  } catch (e) {
    debugPrint('Error during app initialization: $e');
  }
  
  runApp(const MyApp());
}





