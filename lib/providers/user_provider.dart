import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class UserProvider extends ChangeNotifier {
  final Box<dynamic> userBox;

  UserProvider({required this.userBox});

  String? get userName => userBox.get('name');

  bool hasSeenTutorial() => userBox.get("hasSeenTutorial") ?? false;

  void finishTutorial() => userBox.put("hasSeenTutorial", true);

  bool hasSeenNameScreen() => userBox.get("hasSeenNameScreen") ?? false;

  void finishNameScreen() => userBox.put("hasSeenNameScreen", true);

  void updateName(String newName) {
    userBox.put('name', newName.trim());
    notifyListeners();
  }
}
