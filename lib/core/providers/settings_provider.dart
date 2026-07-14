import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/hive_service.dart';

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _load();
  }

  void _load() {
    final box = HiveService.settingsBox;
    final themeIndex = box.get('themeMode', defaultValue: 0) as int;
    final onboarded = box.get('onboarded', defaultValue: false) as bool;
    state = state.copyWith(
      themeMode: ThemeMode.values[themeIndex],
      onboarded: onboarded,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await HiveService.settingsBox.put('themeMode', mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setOnboarded() async {
    await HiveService.settingsBox.put('onboarded', true);
    state = state.copyWith(onboarded: true);
  }
}

class SettingsState {
  final ThemeMode themeMode;
  final bool onboarded;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.onboarded = false,
  });

  SettingsState copyWith({ThemeMode? themeMode, bool? onboarded}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      onboarded: onboarded ?? this.onboarded,
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
