import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  PinService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String pinKey = 'profile_pin';

  final FlutterSecureStorage _storage;

  static bool isValidFormat(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  Future<bool> hasPin() async => await _storage.read(key: pinKey) != null;

  Future<void> savePin(String pin) async {
    if (!isValidFormat(pin)) {
      throw ArgumentError('PIN must contain exactly 4 digits');
    }
    await _storage.write(key: pinKey, value: pin);
  }

  Future<bool> verifyPin(String pin) async =>
      await _storage.read(key: pinKey) == pin;

  Future<void> removePin() => _storage.delete(key: pinKey);
}
