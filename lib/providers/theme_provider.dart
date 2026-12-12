import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Bonus: light / dark mode, remembered after a restart.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final StorageService _storage;
  bool _isDark = false;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> init() async {
    _isDark = await _storage.loadDarkMode();
    notifyListeners();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    notifyListeners();
    await _storage.saveDarkMode(_isDark);
  }
}
