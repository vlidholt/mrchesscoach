import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

import '../account.dart';
import '../board/piece_film.dart';
import '../client.dart';
import '../play/invites.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/fx.dart';
import '../widgets/lettering.dart';
import '../widgets/navigation.dart';
import '../widgets/opposite.dart';
import '../widgets/recent_games.dart';
import 'first_time.dart';
import 'game_screen.dart';
import 'home_tab.dart';
import 'learn_view.dart';
import 'meet_dialogs.dart';
import 'new_game_sheet.dart';
import 'progress_screen.dart';
import 'puzzle_home.dart';
import 'puzzle_screen.dart';
import 'review_screen.dart';
import 'settings_dialog.dart';

/// The menu: continue a game or start one, learn, and see your progress.
class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

/// The pages of the menu.
enum HomePage {
  play('Play', FluentIcons.chess_20_regular, FluentIcons.chess_20_filled),
  puzzles(
    'Puzzles',
    FluentIcons.puzzle_piece_24_regular,
    FluentIcons.puzzle_piece_24_filled,
  ),
  learn(
    'Learn',
    FluentIcons.hat_graduation_24_regular,
    FluentIcons.hat_graduation_24_filled,
  ),
  progress(
    'Progress',
    FluentIcons.data_bar_vertical_ascending_24_regular,
    FluentIcons.data_bar_vertical_ascending_24_filled,
  );

  const HomePage(this.label, this.icon, this.open);
  final String label;
  final IconData icon, open;
}

class _LobbyScreenState extends State<LobbyScreen> {
  List<ChessLevel> _levels = [];
  ChessGame? _active;
  List<ChessGame> _history = [];
  bool _loading = true;
  bool _starting = false;
  String? _error;

  int _level = 2;
  ColorChoice _color = ColorChoice.white;
  bool _coach = true;

  HomePage _page = HomePage.play;
  Set<int> _trophies = {};
  int _dailyStreak = 0;
  List<MatchView> _matches = const [];
  StreamSubscription<PlayHome>? _watch;

  @override
  void initState() {
    super.initState();
    _load();
    if (!Account.instance.isGuest) _watchMatches();
    Account.instance.addListener(_accountChanged);
    client.offline.addListener(_placeChanged);
    _lifecycle = AppLifecycleListener(onResume: _reconnect);
    _placeChanged();
    Invites.instance.addListener(_takeInvite);
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeInvite());
  }

  int _player = Account.instance.player;

  /// Someone signed in or out: everything starts over, in place, so that what
  /// asked for the sign-in can go on.
  void _accountChanged() {
    if (!mounted || _player == Account.instance.player) return;
    _player = Account.instance.player;
    _watch?.cancel();
    _matches = const [];
    if (!Account.instance.isGuest) _watchMatches();
    _load();
  }

  AppLifecycleListener? _lifecycle;
  Timer? _knock;

  /// While the device plays alone, it tries every now and then to reach the
  /// server.
  void _placeChanged() {
    _knock?.cancel();
    if (client.offline.value) {
      _knock = Timer.periodic(
        const Duration(seconds: 20),
        (_) => _reconnect(),
      );
    }
    if (mounted) setState(() {});
  }

  /// Nothing may be open: a game that runs here stays here until it is left.
  bool get _free => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  Future<bool> _reconnect() async {
    if (!client.offline.value) return true;
    if (!_free) return false;
    final player = Account.instance.player;
    final done = await Account.instance.reconnect(free: () => _free);
    if (done && mounted) {
      if (player == Account.instance.player) unawaited(_load(pickLevel: false));
      if (!Account.instance.isGuest) _watchMatches();
    }
    return done;
  }

  /// Playing others needs the server.
  Future<bool> _online() async {
    if (await _reconnect()) return true;
    _snack('You are offline, so nobody can join. I am still here, though!');
    return false;
  }

  /// Someone followed an invitation to this game.
  Future<void> _takeInvite() async {
    if (!mounted) return;
    final code = Invites.instance.take();
    if (code == null || !await _online() || !mounted) return;
    await takeInvite(context, code);
    _afterMeeting();
  }

  @override
  void dispose() {
    _watch?.cancel();
    _again?.cancel();
    _knock?.cancel();
    _lifecycle?.dispose();
    client.offline.removeListener(_placeChanged);
    Account.instance.removeListener(_accountChanged);
    Invites.instance.removeListener(_takeInvite);
    super.dispose();
  }

  /// Keeps the running games against other players up to date.
  void _watchMatches() {
    _watch?.cancel();
    _watch = client.play.watchHome().listen(
      (home) {
        if (mounted) setState(() => _matches = home.running);
      },
      onError: (Object _) => _rewatch(),
      onDone: _rewatch,
      cancelOnError: true,
    );
  }

  Timer? _again;
  void _rewatch() {
    _again?.cancel();
    _again = Timer(const Duration(seconds: 8), () {
      if (!mounted || Account.instance.isGuest) return;
      client.offline.value ? _rewatch() : _watchMatches();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final asset in allBoardAssets) {
      precacheImage(AssetImage(asset), context);
    }
    unawaited(PieceFilm.loadAll());
    unawaited(BoardFlight.load());
  }

  Future<void> _load({bool pickLevel = true}) async {
    setState(() {
      _loading = _levels.isEmpty;
      _error = null;
    });
    try {
      final results = await Future.wait([
        client.game.levels(),
        client.game.activeGame(),
        client.game.finishedGames(),
        client.game.trophies(),
        client.learn.puzzleHome(),
      ]);
      if (!mounted) return;
      setState(() {
        _levels = results[0] as List<ChessLevel>;
        _active = results[1] as ChessGame?;
        _history = results[2] as List<ChessGame>;
        _trophies = {
          for (final trophy in results[3] as List<CoachTrophy>) trophy.level,
        };
        _dailyStreak = (results[4] as PuzzleHome).dailyStreak;
        final recent = _active ?? _history.firstOrNull;
        if (pickLevel && recent != null) _level = recent.level;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'I can\'t reach the club right now.';
      });
    }
  }

  /// After the rules, a first game against the coach at his kindest.
  Future<void> _firstGame() async {
    if (_active != null) return _newGame();
    _level = _levels.first.index;
    _color = ColorChoice.white;
    _coach = true;
    await _start(null);
  }

  Future<void> _newGame() async {
    if (_levels.isEmpty) return;
    if (_active == null && _history.isEmpty) {
      final first = await askAboutRules(context);
      if (!mounted) return;
      if (first == FirstTime.firstGame) return _firstGame();
      if (first == FirstTime.notNow) return;
      if (Settings.instance.knowsRules == false) _level = _levels.first.index;
    }
    final sheet = NewGameSheet(
      levels: _levels,
      level: _level,
      color: _color,
      coach: _coach,
      trophies: _trophies,
      abandons: _active != null,
    );
    final choice = await showDialog<NewGameChoice>(
      context: context,
      barrierColor: Palette.veil,
      builder: (context) {
        final size = MediaQuery.sizeOf(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          alignment: size.width >= Breakpoints.tablet
              ? Alignment.center
              : Alignment.bottomCenter,
          insetPadding: const EdgeInsets.all(8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.height < 480 ? 760 : 480,
            ),
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  Entrance(
                    offset: const Offset(0, 90),
                    duration: const Duration(milliseconds: 380),
                    child: sheet,
                  ),
                  const Positioned(top: 8, right: 8, child: CloseStone()),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (choice == null || !mounted) return;
    setState(() {
      _level = choice.level;
      _color = choice.color;
      _coach = choice.coach;
    });
    await _start(choice.origin);
  }

  Future<void> _start(Offset? origin) async {
    setState(() => _starting = true);
    try {
      final game = await client.game.startGame(
        _level,
        switch (_color) {
          ColorChoice.white => PlayerColor.white,
          ColorChoice.black => PlayerColor.black,
          ColorChoice.random => null,
        },
        _coach,
      );
      await _open(game, origin: origin);
    } on ChessGameException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not start the game. Try again.');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  /// The lesson a resumed game belongs to, so its banner and tips return.
  Future<GameLesson?> _lessonOf(ChessGame game) async {
    final id = game.lessonId;
    if (id == null) return null;
    try {
      if (game.startFen != null) {
        final lessons = await client.learn.lessons();
        final l = lessons.where((l) => l.id == id).firstOrNull;
        return l == null
            ? null
            : GameLesson(
                title: l.title,
                goal: lessonGoalText(l),
                tips: l.tips,
              );
      }
      final course = await client.learn.opening(id);
      return GameLesson(
        title: course.name,
        goal: 'Play on from the main line and use its ideas',
        tips: course.ideas.take(3).toList(),
        openingPlies: course.steps.length,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _open(ChessGame game, {Offset? origin}) async {
    if (!mounted) return;
    final lesson = await _lessonOf(game);
    if (!mounted) return;
    final fromTable =
        _page == HomePage.play &&
        BoardFlight.ready &&
        !MediaQuery.disableAnimationsOf(context);
    Widget screen(BuildContext context) => GameScreen(
      game: game,
      levels: _levels,
      lesson: lesson,
      fromTable: fromTable,
    );
    await Navigator.of(context).push(
      fromTable
          ? TableRoute<void>(builder: screen)
          : FxPageRoute<void>(origin: origin, builder: screen),
    );
    if (!mounted) return;
    unawaited(_reconnect());
    await _load(pickLevel: false);
  }

  Future<void> _review(ChessGame game) async {
    await Navigator.of(context).push(
      FxPageRoute<void>(
        builder: (_) => ReviewScreen(gameId: game.id!, levels: _levels),
      ),
    );
  }

  /// Follows one of the coach's suggestions from the progress page.
  Future<void> _recommendation(CoachRecommendation r) async {
    switch (r.kind) {
      case 'mistakes':
        await openPuzzles(context, mistakesSetKey, 'Your mistakes');
      case 'puzzles':
        await openPuzzles(
          context,
          r.ref ?? 'mixed',
          r.title.replaceFirst(RegExp(r'^(Train|Strengthen): '), ''),
        );
      case 'opening' when r.ref != null:
        await openOpening(context, r.ref!, _levels);
      case 'lesson' when r.ref != null:
        try {
          final lessons = await client.learn.lessons();
          final lesson = lessons.where((l) => l.id == r.ref).firstOrNull;
          if (lesson != null && mounted) {
            await openLesson(context, lesson, _levels);
          }
        } catch (_) {
          _snack('Could not open the lesson.');
        }
      default:
        setState(() {
          _page = HomePage.play;
          _goesOn = false;
        });
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _setPage(HomePage page) {
    if (page == _page) return;
    setState(() {
      _page = page;
      _goesOn = false;
    });
    _load(pickLevel: false);
  }

  Future<void> _friend() async {
    if (!await _online() || !mounted) return;
    if (await playFriend(context)) _afterMeeting();
  }

  Future<void> _quickMatch() async {
    if (!await _online() || !mounted) return;
    final result = await quickMatch(context);
    if (result == QuickMatchEnd.coach && mounted) return _newGame();
    if (result == QuickMatchEnd.friend && mounted) return _friend();
    _afterMeeting();
  }

  Future<void> _openMatch(MatchView match) async {
    await openMatch(context, match);
    _afterMeeting();
  }

  void _afterMeeting() {
    if (mounted && !Account.instance.isGuest) _watchMatches();
  }

  ChessLevel? _levelOf(ChessGame game) =>
      _levels.where((l) => l.index == game.level).firstOrNull;

  Widget _content() {
    if (_loading) {
      return const Center(child: CoachThinking(label: 'Setting up the board'));
    }
    if (_error case final error?) {
      return _ErrorState(message: error, onRetry: _load);
    }
    final page = switch (_page) {
      HomePage.play => HomeTab(
        active: _active,
        activeLevel: _active == null ? null : _levelOf(_active!),
        starting: _starting,
        matches: client.offline.value ? const [] : _matches,
        onContinue: (origin) => _open(_active!, origin: origin),
        onNewGame: _newGame,
        onFriend: _friend,
        onQuickMatch: _quickMatch,
        onMatch: _openMatch,
      ),
      HomePage.puzzles => PuzzleHomeTab(
        onFirstGame: _firstGame,
        onChanged: () => _load(pickLevel: false),
      ),
      HomePage.learn => LearnView(
        levels: _levels,
        onFirstGame: _firstGame,
      ),
      HomePage.progress => ProgressView(
        levels: _levels,
        trophies: _trophies,
        dailyStreak: _dailyStreak,
        onRecommendation: _recommendation,
        recentGames: RecentGamesPanel(
          games: _history,
          levelOf: _levelOf,
          onOpen: _review,
        ),
      ),
    };
    return KeyedSubtree(key: ValueKey((_page, _player)), child: page);
  }

  /// The counters in a column, their pictures below each other.
  Widget _stacked(Widget trophies, Widget streak) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(height: 34, child: trophies),
      SizedBox(height: 34, child: streak),
    ],
  );

  /// Whether the page goes on below the edge of the screen.
  bool _goesOn = false;

  bool _onScroll(Notification notification) {
    final metrics = switch (notification) {
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && metrics.axis == Axis.vertical) {
      final goesOn = metrics.extentAfter > 1;
      if (goesOn != _goesOn) setState(() => _goesOn = goesOn);
    }
    return false;
  }

  static final _places = <NavItem>[
    for (final page in HomePage.values)
      (label: page.label, icon: page.icon, open: page.open),
  ];

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final trophies = _Pill(
      label: '${_trophies.length} of ${_levels.length} trophies',
      text: '${_trophies.length}/${_levels.length}',
      picture: 'ui/trophy_6',
      onPressed: () => _setPage(HomePage.progress),
    );
    final streak = _Pill(
      label: 'Daily puzzle, $_dailyStreak days in a row',
      text: '$_dailyStreak',
      picture: 'ui/flame',
      onPressed: () => _setPage(HomePage.puzzles),
    );
    Widget settings({Axis axis = Axis.vertical}) {
      final button = RoundButton(
        label: 'Settings',
        icon: FluentIcons.settings_24_filled,
        size: 40,
        onPressed: () => showSettings(context),
      );
      if (!client.offline.value) return button;
      final sign = RoundButton(
        label: 'Offline',
        icon: FluentIcons.cloud_off_24_filled,
        size: 40,
        onPressed: () async {
          final back = await _reconnect();
          _snack(
            back
                ? 'We are online again, and everything is saved.'
                : 'We are offline. I keep everything and save it once we are '
                      'back.',
          );
        },
      );
      return Flex(
        direction: axis,
        mainAxisSize: MainAxisSize.min,
        spacing: axis == Axis.vertical ? 4 : 8,
        children: axis == Axis.vertical ? [button, sign] : [sign, button],
      );
    }

    final page = NotificationListener<Notification>(
      onNotification: _onScroll,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: _content(),
      ),
    );
    void go(int i) => _setPage(HomePage.values[i]);
    return Scaffold(
      body: FxScope(
        child: AmbientBackground(
          spotlight: const Alignment(-0.1, -0.55),
          intensity: _page == HomePage.play ? 0.5 : 0.22,
          child: LayoutBuilder(
            builder: (context, c) {
              final rail =
                  c.maxWidth >= Breakpoints.desktop ||
                  c.maxWidth > c.maxHeight * 1.1;
              if (rail) {
                // The rail is on top of what reaches out of the page, such as
                // the table.
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      left: SideRail.width + insets.left,
                      child: SafeArea(left: false, child: page),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: SideRail(
                        items: _places,
                        index: _page.index,
                        onChanged: go,
                        inset: insets.left,
                        footer: c.maxHeight < 440
                            ? settings()
                            : Column(
                                children: [
                                  _stacked(trophies, streak),
                                  const SizedBox(height: 10),
                                  settings(),
                                  const SizedBox(height: 4),
                                ],
                              ),
                      ),
                    ),
                  ],
                );
              }
              // On a phone the first page has them beside the logo.
              final corner =
                  _page == HomePage.play && c.maxWidth < Breakpoints.tablet;
              return Column(
                children: [
                  Expanded(
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          if (!corner)
                            SizedBox(
                              height: 52,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Row(
                                  children: [
                                    trophies,
                                    const SizedBox(width: 4),
                                    streak,
                                    const Spacer(),
                                    settings(axis: Axis.horizontal),
                                  ],
                                ),
                              ),
                            ),
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              clipBehavior: Clip.none,
                              children: [
                                page,
                                if (corner)
                                  Positioned(
                                    top: 6,
                                    right: 12,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        settings(),
                                        const SizedBox(height: 2),
                                        _stacked(trophies, streak),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  BottomTabs(
                    raised: _goesOn,
                    items: _places,
                    index: _page.index,
                    onChanged: go,
                    inset: insets.bottom,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A small number with a picture in the bar at the top.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.text,
    required this.picture,
    required this.onPressed,
  });

  final String label;
  final String text;
  final String picture;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: PressButton(
      label: label,
      onPressed: onPressed,
      builder: (context, pressed) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ArtImage(picture, height: 26),
              ),
            ),
            const SizedBox(width: 4),
            Label(text, size: 17),
          ],
        ),
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CoachAvatar(size: 90, mood: CoachMood.surprised),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Typo.display(30),
            ),
            const SizedBox(height: 20),
            GoldButton(
              label: 'Try again',
              icon: FluentIcons.arrow_clockwise_24_filled,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
