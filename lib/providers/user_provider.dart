import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class UserProvider extends ChangeNotifier {
  final Box<dynamic> userBox;

  UserProvider({required this.userBox});

  String? get userName => userBox.get('name');

  int launchStage() {
    if (userBox.containsKey('launchStage')) {
      return userBox.get('launchStage');
    }

    userBox.put('launchStage', 0);
    return userBox.get('launchStage');
  }

  void setLaunchStage(int stage) {
    userBox.put('launchStage', stage);
    notifyListeners();
  }

  void updateName(String newName) {
    userBox.put('name', newName.trim());
    notifyListeners();
  }
}
