import 'package:hive/hive.dart';

import '../../repository.dart';

class Settings { // todo: synchronous access only
  static const ACCESS_TOKEN = 'access_token';
  static const REFRESH_TOKEN = 'refresh_token';
  static const CURRENT_ACCOUNT = 'current_account';
  static const USER_EMAIL = 'user_email';
  static const INCLUDE_NUMBERS = 'include_numbers';
  static const REPLICATION_SERVER = 'replication_server';
  static const LAST_RECEIVED = 'last_received';
  static const DEVICE_ID = 'device_id';
  static const SPEECH_SPEED = 'speech_speed';
  static const SPEECH_PLAYLIST = 'speech_playlist';
  static const SPEECH_REPEAT = 'speech_repeat';
  static const STUDY_SPEECH_ON = 'study_speech_on';
  static const STUDY_PUZZLE_SIZE = 'study_puzzle_size';

  static final Settings _instance = Settings._internal();

  final String boxName = 'settings';

  factory Settings() {
    return _instance;
  }

  Settings._internal();

  Box<String>? _box;

  Future<Box<String>> getBox() async {
    await HiveService().init();
    print('Getting box $boxName');
    return Hive.openBox(boxName);
  }

  /// Returns the value associated with the given [key]. If the key does not
  /// exist, `null` is returned.
  ///
  /// If [defaultValue] is specified, it is returned in case the key does not
  /// exist.
  Future<String?> load(String key, {String? defaultValue}) async {
    if (_box == null) _box = await getBox();
    print('Settings from box $boxName: ${_box!.values.length}');
    return _box!.get(key) ?? defaultValue;
  }

  String? get(String key) {
    return _box!.get(key);
  }

  /// Saves the [key] - [value] pair.
  /// Can be used synchronously. 
  /// (https://docs.hivedb.dev/#/basics/read_write?id=write)
  Future save(String key, String value) async {
    if (_box == null) _box = await getBox();
    await _box!.put(key, value);
  }

  Future<int?> loadInt(String key, {int? defaultValue}) async {
    final value = await load(key);
    return value != null ? int.parse(value) : defaultValue;
  }

  int? getInt(String key) {
    final value = get(key);
    return value != null ? int.parse(value) : null;
  }

  Future saveInt(String key, int value) async {
    return save(key, value.toString());
  }

  Future<double?> loadDouble(String key, {double? defaultValue}) async {
    final value = await load(key);
    return value != null ? double.parse(value) : defaultValue;
  }

  double? getDouble(String key) {
    final value = get(key);
    return value != null ? double.parse(value) : null;
  }

  Future saveDouble(String key, double value) async {
    return save(key, value.toString());
  }

  Future<bool?> loadBool(String key, {bool? defaultValue}) async {
    final value = await load(key);
    return value != null ? value == 'true' : defaultValue;
  }

  bool? getBool(String key) {
    final value = get(key);
    return value != null ? value == 'true' : null;
  }

  Future saveBool(String key, bool value) async {
    return save(key, value.toString());
  }

  /// Deletes the [key] - [value] pair.
  Future delete(String key) async {
    if (_box == null) _box = await getBox();
    await _box!.delete(key);
  }

  /// Gets device id synchronously
  int get deviceId {
    if (_box == null) return 0;
    int id;
    var result = _box!.get(DEVICE_ID);
    if (result == null) {
      id = IdGenerator().next();
      saveInt(DEVICE_ID, id);
    } else {
      id = int.parse(result);
    }
    return id;
  }
}
