import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';

class SettingsProvider with ChangeNotifier {
  final SharedPreferences _prefs;
  final LocalAuthentication _localAuth = LocalAuthentication();

  SettingsProvider(this._prefs) {
    _loadSettings();
  }

  // Currency
  String _currency = 'ج.م';
  String get currency => _currency;

  // Theme Mode
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  // Security & Lock
  bool _isPinEnabled = false;
  bool get isPinEnabled => _isPinEnabled;

  String _pinCode = '';
  String get pinCode => _pinCode;

  bool _isBiometricsEnabled = false;
  bool get isBiometricsEnabled => _isBiometricsEnabled;

  bool _isAppUnlocked = false;
  bool get isAppUnlocked => _isAppUnlocked;

  void _loadSettings() {
    _currency = _prefs.getString('currency') ?? 'ج.م';
    final themeIndex = _prefs.getInt('theme_mode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    _isPinEnabled = _prefs.getBool('is_pin_enabled') ?? false;
    _pinCode = _prefs.getString('pin_code') ?? '';
    _isBiometricsEnabled = _prefs.getBool('is_biometrics_enabled') ?? false;

    // If no pin is set, the app is unlocked by default
    if (!_isPinEnabled) {
      _isAppUnlocked = true;
    }
  }

  Future<void> setCurrency(String newCurrency) async {
    _currency = newCurrency;
    await _prefs.setString('currency', newCurrency);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setInt('theme_mode', mode.index);
    notifyListeners();
  }

  Future<void> setPinCode(String pin) async {
    _pinCode = pin;
    _isPinEnabled = pin.isNotEmpty;
    await _prefs.setString('pin_code', pin);
    await _prefs.setBool('is_pin_enabled', _isPinEnabled);
    _isAppUnlocked = true;
    notifyListeners();
  }

  Future<void> removePinCode() async {
    _pinCode = '';
    _isPinEnabled = false;
    _isBiometricsEnabled = false;
    await _prefs.remove('pin_code');
    await _prefs.setBool('is_pin_enabled', false);
    await _prefs.setBool('is_biometrics_enabled', false);
    _isAppUnlocked = true;
    notifyListeners();
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    _isBiometricsEnabled = enabled;
    await _prefs.setBool('is_biometrics_enabled', enabled);
    notifyListeners();
  }

  bool verifyPin(String enteredPin) {
    if (enteredPin == _pinCode) {
      _isAppUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) return false;

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'الرجاء التحقق من هويتك لفتح تطبيق محفظتي',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate) {
        _isAppUnlocked = true;
        notifyListeners();
      }
      return didAuthenticate;
    } catch (_) {
      return false;
    }
  }

  void lockApp() {
    if (_isPinEnabled) {
      _isAppUnlocked = false;
      notifyListeners();
    }
  }
}

