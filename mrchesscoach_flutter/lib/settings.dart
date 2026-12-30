import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the player has chosen for this device.
class Settings extends ChangeNotifier {
  Settings._();
  static final instance = Settings._();

  SharedPreferences? _store;

  Future<void> load() async {
    _store = await SharedPreferences.getInstance();
    notifyListeners();
  }

  bool get sound => _store?.getBool('sound') ?? true;
  set sound(bool value) => _set('sound', value);

  bool get music => _store?.getBool('music') ?? true;
  set music(bool value) => _set('music', value);

  /// Whether the player knows how to play chess; null until the coach asked.
  bool? get knowsRules => _store?.getBool('knowsRules');
  set knowsRules(bool? value) => _set('knowsRules', value ?? true);

  /// When and how often the coach suggested to save the progress.
  DateTime? get askedToSave => switch (_store?.getInt('askedToSave')) {
    final time? => DateTime.fromMillisecondsSinceEpoch(time),
    null => null,
  };
  int get timesAskedToSave => _store?.getInt('timesAskedToSave') ?? 0;
  void noteAskedToSave() {
    _store
      ?..setInt('timesAskedToSave', timesAskedToSave + 1)
      ..setInt('askedToSave', DateTime.now().millisecondsSinceEpoch);
  }

  void _set(String key, bool value) {
    _store?.setBool(key, value);
    notifyListeners();
  }
}
