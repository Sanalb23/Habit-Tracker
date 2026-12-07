import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final userBoxProvider = Provider<Box<dynamic>>((ref) {
  throw UnimplementedError('userBoxProvider must be overridden');
});

class UserState {
  final String? userName;
  final bool hasSeenTutorial;
  final bool hasSeenNameScreen;

  const UserState({
    this.userName,
    this.hasSeenTutorial = false,
    this.hasSeenNameScreen = false,
  });

  UserState copyWith({
    String? userName,
    bool? hasSeenTutorial,
    bool? hasSeenNameScreen,
  }) {
    return UserState(
      userName: userName ?? this.userName,
      hasSeenTutorial: hasSeenTutorial ?? this.hasSeenTutorial,
      hasSeenNameScreen: hasSeenNameScreen ?? this.hasSeenNameScreen,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserState &&
        other.userName == userName &&
        other.hasSeenTutorial == hasSeenTutorial &&
        other.hasSeenNameScreen == hasSeenNameScreen;
  }

  @override
  int get hashCode =>
      Object.hash(userName, hasSeenTutorial, hasSeenNameScreen);
}

class UserNotifier extends Notifier<UserState> {
  Box<dynamic> get _userBox => ref.read(userBoxProvider);

  @override
  UserState build() {
    return UserState(
      userName: _userBox.get('name') as String?,
      hasSeenTutorial: (_userBox.get('hasSeenTutorial') as bool?) ?? false,
      hasSeenNameScreen: (_userBox.get('hasSeenNameScreen') as bool?) ?? false,
    );
  }

  Future<void> finishTutorial() async {
    await _userBox.put('hasSeenTutorial', true);
    state = state.copyWith(hasSeenTutorial: true);
  }

  Future<void> finishNameScreen() async {
    await _userBox.put('hasSeenNameScreen', true);
    state = state.copyWith(hasSeenNameScreen: true);
  }

  Future<void> updateName(String newName) async {
    final trimmed = newName.trim();
    await _userBox.put('name', trimmed);
    state = state.copyWith(userName: trimmed);
  }
}

final userProvider = NotifierProvider<UserNotifier, UserState>(
  UserNotifier.new,
);
