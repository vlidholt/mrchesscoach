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

  /// Whether the board is shown in 3D.
  bool get board3d => _store?.getBool('board3d') ?? true;
  set board3d(bool value) => _set('board3d', value);

  bool get sound => _store?.getBool('sound') ?? true;
  set sound(bool value) => _set('sound', value);

  bool get music => _store?.getBool('music') ?? true;
  set music(bool value) => _set('music', value);

  void _set(String key, bool value) {
    _store?.setBool(key, value);
    notifyListeners();
  }
}
