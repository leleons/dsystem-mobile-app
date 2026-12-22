import 'package:shared_preferences/shared_preferences.dart';

abstract class LocalPersistence {
  Future<void> init();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class MemoryPersistence implements LocalPersistence {
  MemoryPersistence([Map<String, String>? seed]) : _data = {...?seed};

  final Map<String, String> _data;

  @override
  Future<void> init() async {}

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

class SharedPrefsPersistence implements LocalPersistence {
  SharedPreferences? _prefs;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('SharedPrefsPersistence.init() não foi chamado.');
    }
    return prefs;
  }

  @override
  Future<String?> read(String key) async => _store.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _store.setString(key, value);
  }

  @override
  Future<void> delete(String key) async {
    await _store.remove(key);
  }
}
