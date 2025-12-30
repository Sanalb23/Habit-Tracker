import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class UserProvider extends ChangeNotifier {
  final Box<dynamic> userBox;

  UserProvider({required this.userBox});

  String? get userName => userBox.get('name');

  bool isFirstLaunch() {
    if (userBox.containsKey('isFirstLaunch')) {
      return userBox.get('isFirstLaunch');
    }

    userBox.put('isFirstLaunch', true);
    return userBox.get('isFirstLaunch');
  }

  void updateName(String newName) {
    userBox.put('name', newName);
    notifyListeners();
  }

  void finishFirstLaunch() {
    userBox.put('isFirstLaunch', false);
  }
}
