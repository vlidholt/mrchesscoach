import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../settings.dart';

/// Short pieces of music for great moments.
enum Jingle {
  victory(0.9),
  fail(0.7),
  treasure(0.85);

  const Jingle(this.volume);
  final double volume;
}

/// The songs that go round and round. Each plays once its recording is in
/// `assets/music/`, see `docs/music.md`.
enum Song {
  menu(0.42),
  game(0.24);

  const Song(this.volume);
  final double volume;
}

/// Plays the sounds and the music, and lets the phone answer a touch.
///
/// Most recordings come from Blocks & Spells. `docs/sounds.md` lists them, and
/// those that are still to be made.
class Sfx {
  Sfx._();
  static final instance = Sfx._();

  final _sources = <String, AudioSource>{};
  final _jingles = <Jingle, AudioSource>{};
  final _songs = <Song, SoundHandle>{};
  final _lastPlayed = <String, DateTime>{};
  final _random = Random();
  bool _ready = false;
  bool _away = false;
  Song? _song;
  SoundHandle? _jingle;
  int _lastPlace = 0;

  /// Loudness per sound; the files are peak-normalized, not equally loud.
  static const _volumes = {
    'bell': 0.42,
    'button': 0.6,
    'crate': 0.34,
    'deal': 0.3,
    'gem': 0.5,
    'invalid': 0.5,
    'lose': 0.5,
    'pick': 0.3,
    'place_1': 0.6,
    'place_2': 0.6,
    'place_3': 0.6,
    'popup': 0.4,
    'power_create': 0.55,
    'whoosh': 0.4,
    'star_1': 0.6,
    'star_2': 0.6,
    'star_3': 0.65,
    'win': 0.65,
  };

  static const _names = [
    'bell', 'button', 'chest', 'crate', 'deal', 'firework_1', 'firework_2', //
    'gem', 'invalid', 'logo', 'lose', 'mystery', 'pick', 'place_1', 'place_2',
    'place_3', 'popup', 'power_create', 'prism', 'star_1', 'star_2', 'star_3',
    'whoosh', 'win', 'clear_1', 'clear_2', 'clear_3', 'clear_4', 'clear_5',
    'clear_6', 'clear_7', 'clear_8',
  ];

  Future<SoLoud> _open() async {
    final engine = SoLoud.instance;
    if (!engine.isInitialized) {
      await engine.init(bufferSize: 512, channels: Channels.stereo);
      engine.setMaxActiveVoiceCount(24);
    }
    return engine;
  }

  /// Gets the sound of the logo ready, before all others.
  Future<void> loadLogo() async {
    try {
      final engine = await _open();
      _sources['logo'] ??= await engine.loadAsset('assets/sounds/logo.wav');
    } catch (error) {
      debugPrint('Sound is unavailable: $error');
    }
  }

  Future<void> load() async {
    try {
      final engine = await _open();
      for (final name in _names) {
        if (_sources.containsKey(name)) continue;
        _sources[name] = await engine.loadAsset('assets/sounds/$name.wav');
      }
      for (final jingle in Jingle.values) {
        _jingles[jingle] = await engine.loadAsset(
          'assets/music/${jingle.name}.opus',
        );
      }
      _ready = true;
      await _loadSongs();
      Settings.instance.addListener(_update);
      _update();
    } catch (error) {
      // The game stays playable without audio.
      debugPrint('Sound is unavailable: $error');
    }
  }

  Future<void> _loadSongs() async {
    final engine = SoLoud.instance;
    final there = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets().toSet();
    for (final song in Song.values) {
      final asset = 'assets/music/${song.name}.opus';
      if (!there.contains(asset)) continue;
      final voice = engine.play(
        await engine.loadAsset(asset, mode: LoadMode.disk),
        volume: song.volume,
        looping: true,
        paused: true,
      );
      // Many effects at once must not push it out.
      engine.setProtectVoice(voice, true);
      _songs[song] = voice;
    }
  }

  void _update() {
    if (!_ready) return;
    final engine = SoLoud.instance;
    for (final MapEntry(key: song, value: voice) in _songs.entries) {
      final on = song == _song && Settings.instance.music && !_away;
      if (engine.getPause(voice) != on) continue;
      engine.setPause(voice, !on);
    }
    if (_away && _jingle != null) unawaited(engine.stop(_jingle!));
  }

  /// Changes to [song]; each goes on where it was.
  void music(Song song) {
    _song = song;
    _update();
  }

  int _tables = 0;

  /// A screen with a board opens or closes; the song follows.
  void sitDown() => music(++_tables > 0 ? Song.game : Song.menu);
  void getUp() => music(--_tables > 0 ? Song.game : Song.menu);

  /// Silent while the app is not on screen.
  void away(bool away) {
    _away = away;
    _update();
  }

  void play(String name, {double volume = 1, double pitch = 1}) {
    if (!Settings.instance.sound || _away) return;
    final source = _sources[name];
    if (source == null) return;
    final now = DateTime.now();
    final last = _lastPlayed[name];
    if (last != null && now.difference(last).inMilliseconds < 35) return;
    _lastPlayed[name] = now;
    final engine = SoLoud.instance;
    final handle = engine.play(
      source,
      volume: (_volumes[name] ?? 0.7) * volume,
    );
    if (pitch != 1) engine.setRelativePlaySpeed(handle, pitch);
  }

  void jingle(Jingle jingle) {
    if (!Settings.instance.sound || !_ready || _away) return;
    final engine = SoLoud.instance;
    if (_jingle case final last?) unawaited(engine.stop(last));
    _jingle = engine.play(_jingles[jingle]!, volume: jingle.volume);
  }

  /// A piece is set down. Never the same take twice in a row.
  void place({bool capture = false}) {
    var take = 1 + _random.nextInt(_lastPlace == 0 ? 3 : 2);
    if (_lastPlace != 0 && take >= _lastPlace) take++;
    _lastPlace = take;
    play('place_$take', pitch: 0.96 + _random.nextDouble() * 0.08);
    if (capture) play('crate', pitch: 1.1 + _random.nextDouble() * 0.15);
  }

  /// A rising scale, for one right move after another.
  void step(int step) => play('clear_${step.clamp(1, 8)}', volume: 0.75);

  void tap() => HapticFeedback.selectionClick();
  void thud() => HapticFeedback.lightImpact();
  void bump() => HapticFeedback.mediumImpact();
}
