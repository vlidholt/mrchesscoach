import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../account.dart';
import '../board/piece_film.dart';
import '../client.dart';
import '../play/invites.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/fx.dart';
import '../widgets/lettering.dart';
import '../widgets/recent_games.dart';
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
  play('Play', 'ui/play_coach'),
  puzzles('Puzzles', 'ui/mate_2'),
  learn('Learn', 'ui/learn'),
  progress('Progress', 'ui/progress');

  const HomePage(this.label, this.picture);
  final String label;
  final String picture;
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

  /// Someone followed an invitation to this game.
  Future<void> _takeInvite() async {
    if (!mounted) return;
    final code = Invites.instance.take();
    if (code == null) return;
    await takeInvite(context, code);
    _afterMeeting();
  }

  @override
  void dispose() {
    _watch?.cancel();
    _again?.cancel();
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
      if (mounted && !Account.instance.isGuest) _watchMatches();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final asset in allBoardAssets) {
      precacheImage(AssetImage(asset), context);
    }
    unawaited(PieceFilm.loadAll());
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

  Future<void> _newGame() async {
    if (_levels.isEmpty) return;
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
                  sheet,
                  const Positioned(top: 4, right: 4, child: CloseStone()),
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
    await Navigator.of(context).push(
      FxPageRoute<void>(
        origin: origin,
        builder: (_) => GameScreen(game: game, levels: _levels, lesson: lesson),
      ),
    );
    if (mounted) await _load(pickLevel: false);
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
        setState(() => _page = HomePage.play);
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
    setState(() => _page = page);
    _load(pickLevel: false);
  }

  Future<void> _friend() async {
    if (await playFriend(context)) _afterMeeting();
  }

  Future<void> _quickMatch() async {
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
        matches: _matches,
        onContinue: (origin) => _open(_active!, origin: origin),
        onNewGame: _newGame,
        onFriend: _friend,
        onQuickMatch: _quickMatch,
        onMatch: _openMatch,
      ),
      HomePage.puzzles => PuzzleHomeTab(
        onChanged: () => _load(pickLevel: false),
      ),
      HomePage.learn => LearnView(levels: _levels),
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

  @override
  Widget build(BuildContext context) => Scaffold(
    body: FxScope(
      child: AmbientBackground(
        spotlight: const Alignment(-0.1, -0.55),
        intensity: _page == HomePage.play ? 0.55 : 0.3,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              // The pages are chosen at the top where there is no height to
              // spare for a bar at the bottom.
              final top =
                  c.maxWidth >= Breakpoints.tablet ||
                  c.maxWidth > c.maxHeight * 1.1;
              final low = c.maxHeight < 480;
              return Column(
                children: [
                  _Header(
                    height: low ? 48 : (top ? 72 : 54),
                    pages: top
                        ? _Pages(
                            page: _page,
                            height: low ? 42 : 52,
                            onPage: _setPage,
                          )
                        : null,
                    trophies: _trophies.length,
                    levels: _levels.length,
                    streak: _dailyStreak,
                    width: c.maxWidth,
                    onTrophies: () => _setPage(HomePage.progress),
                    onStreak: () => _setPage(HomePage.puzzles),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.97, end: 1.0).animate(a),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey((_page, _loading, _error)),
                        child: _content(),
                      ),
                    ),
                  ),
                  if (!top)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                      child: _Pages(
                        page: _page,
                        height: 58,
                        spread: true,
                        onPage: _setPage,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

// =============================================================================
// Header and pages

class _Header extends StatelessWidget {
  const _Header({
    required this.height,
    required this.pages,
    required this.trophies,
    required this.levels,
    required this.streak,
    required this.width,
    required this.onTrophies,
    required this.onStreak,
  });

  final double height;
  final Widget? pages;
  final int trophies;
  final int levels;
  final int streak;

  final double width;
  final VoidCallback onTrophies;
  final VoidCallback onStreak;

  @override
  Widget build(BuildContext context) {
    final pills = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Pill(
          label: '$trophies of $levels trophies',
          text: '$trophies/$levels',
          picture: 'ui/trophy_6',
          onPressed: onTrophies,
        ),
        const SizedBox(width: 6),
        _Pill(
          label: 'Daily puzzle, $streak days in a row',
          text: '$streak',
          picture: 'ui/flame',
          onPressed: onStreak,
        ),
      ],
    );
    final settings = RoundButton(
      label: 'Settings',
      picture: 'ui/gear',
      size: 44,
      onPressed: () => showSettings(context),
    );
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: pages == null ? 12 : 20),
        // The pages are exactly in the middle where there is room.
        child: width >= 840
            ? Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: pills,
                    ),
                  ),
                  ?pages,
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: settings,
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  if (pages == null || width >= Breakpoints.tablet) pills,
                  if (pages != null && width >= Breakpoints.tablet)
                    const Spacer(),
                  ?pages,
                  const Spacer(),
                  settings,
                ],
              ),
      ),
    );
  }
}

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
      builder: (context, pressed) => SizedBox(
        width: 62 + text.length * 8.0,
        height: 34,
        child: Plate(
          'ui/pill',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ArtImage(picture, height: 24),
              const SizedBox(width: 5),
              Label(text, size: 17),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The four pages; the open one lies on a walnut plate.
class _Pages extends StatelessWidget {
  const _Pages({
    required this.page,
    required this.height,
    required this.onPage,
    this.spread = false,
  });

  final HomePage page;
  final double height;
  final ValueChanged<HomePage> onPage;

  /// Icons above the names, across the whole width.
  final bool spread;

  Widget _item(HomePage item) {
    final open = item == page;
    final color = open ? Palette.paper : Palette.parchment;
    return PressButton(
      label: item.label,
      selected: open,
      onPressed: () => onPage(item),
      builder: (context, pressed) {
        final icon = AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: open ? 1 : 0.6,
          child: ArtImage(
            item.picture,
            height: height * (spread ? 0.45 : 0.6),
          ),
        );
        final name = Label(
          item.label,
          size: height * (spread ? 0.23 : 0.35),
          color: color,
          weight: open ? FontWeight.w800 : FontWeight.w700,
        );
        final content = spread
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  SizedBox(height: height * 0.03),
                  name,
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  SizedBox(width: height * 0.13),
                  name,
                ],
              );
        return SizedBox(
          height: height,
          width: spread
              ? null
              : height * 1.35 + item.label.length * height * 0.18,
          child: open
              ? Plate(
                  'ui/title_plate',
                  scale: height / (spread ? 96 : 62),
                  child: content,
                )
              : Center(child: content),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
    children: [
      for (final item in HomePage.values)
        if (spread) Expanded(child: _item(item)) else _item(item),
    ],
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
