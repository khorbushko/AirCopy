import 'package:shared_preferences/shared_preferences.dart';

abstract class AppValueStorable {
  Future<T?> retriveValue<T>(String key);
  Future<bool> storeValue<T>(T value, String key);
  Future<bool> dropValueFor(String key);

  Future<T?> retriveValueWithRawKey<T>(String rawKey);
  Future<bool> storeValueWithRawKey<T>(T value, String rawKey);
  Future<bool> dropValueWithRawKey(String rawKey);

  Future<Set<String>> getKeys();
}

final class ValueStorageProvider extends AppValueStorable {
  ValueStorageProvider._internal();
  static final ValueStorageProvider _singleton =
      ValueStorageProvider._internal();

  factory ValueStorageProvider() {
    return _singleton;
  }

  @override
  Future<T?> retriveValue<T>(String key) async {
    return await retriveValueWithRawKey(key.toString());
  }

  @override
  Future<bool> storeValue<T>(T value, String key) async {
    return await storeValueWithRawKey(value, key.toString());
  }

  @override
  Future<bool> dropValueFor(String key) async {
    return await dropValueWithRawKey(key.toString());
  }

  @override
  Future<T?> retriveValueWithRawKey<T>(String rawKey) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final value = prefs.get(rawKey) as T?;

    return value;
  }

  @override
  Future<bool> storeValueWithRawKey<T>(T value, String rawKey) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (value is int) {
      return await prefs.setInt(rawKey, value);
    } else if (value is bool) {
      return await prefs.setBool(rawKey, value);
    } else if (value is double) {
      return await prefs.setDouble(rawKey, value);
    } else if (value is String) {
      return await prefs.setString(rawKey, value);
    } else if (value is List<String>) {
      return await prefs.setStringList(rawKey, value);
    } else {
      throw UnsupportedError('$value is unsupported for this storage');
    }
  }

  @override
  Future<bool> dropValueWithRawKey(String rawKey) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.remove(rawKey);
  }

  @override
  Future<Set<String>> getKeys() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getKeys();
  }
}
