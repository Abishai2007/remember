import 'package:logging/logging.dart';
import 'package:rxdart/rxdart.dart';

class TextFocus {
  static final _log = Logger('TextFocus');
  final _focusKeys = <String>[];
  final BehaviorSubject<bool> _isActive = BehaviorSubject.seeded(false);

  Stream<bool> get stream => _isActive.stream.distinct();

  void addFocusKey(String key) {
    _focusKeys.add(key);
    final newValue = _focusKeys.isNotEmpty;
    _isActive.add(newValue);
    _log.fine('TextFocus.addFocusKey: $key, keys: $_focusKeys');
  }

  void removeFocusKey(String key) {
    _focusKeys.remove(key);
    final newValue = _focusKeys.isNotEmpty;
    _isActive.add(newValue);
    _log.fine('TextFocus.removeFocusKey: $key, keys: $_focusKeys');
  }
}