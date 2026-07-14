import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String memoriesBoxName = 'memories_v1';
  static const String settingsBoxName = 'settings_v1';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(memoriesBoxName);
    await Hive.openBox<dynamic>(settingsBoxName);
  }

  static Box<String> get memoriesBox => Hive.box<String>(memoriesBoxName);
  static Box<dynamic> get settingsBox => Hive.box<dynamic>(settingsBoxName);
}
