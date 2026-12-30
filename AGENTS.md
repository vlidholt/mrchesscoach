# Flutter & Serverpod project

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`.

The server and Flutter app run under the Serverpod runner, a background process per server package. The user attaches to it with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then call `tail_runner_logs` to learn whether it is still starting or why it stopped. If nothing is running, start it with `serverpod runner start` in `mrchesscoach_server`, which returns once the server is up and leaves it running for the user to attach to. If it fails, fix the cause it reports (a build error, a port held by another process, Docker) instead of retrying; only a `serverpod runner start` your shell killed on a timeout is run again, since the runner keeps starting. Flutter apps declared with `auto_launch` launch once the user attaches; launch any app before that with the MCP tool `spawn_flutter_app`. Leave the runner running, and run `serverpod runner stop` only when asked.

While running, the runner watches for file changes to run incremental code generation and hot reload both the server and the Flutter app. `serverpod runner status` prints its state and the server addresses, which are not always the configured ports when another Serverpod runner on the machine holds them.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

## The app: Mr. Chess Coach

People play chess against "the coach" at 8 named strengths (Novice to Grandmaster), solve checkmate puzzles, learn the rules, openings and endgames, and play each other. The coach is both the opponent and the teacher: he grades every player move and stops them at mistakes. Everything works without signing in (a guest account is made silently) and, in builds with offline play, without a network. Signing in (email with one-time codes) is only needed to play others, and saves the progress.

Read `docs/design.md` before changing anything people see: it holds the decisions agreed with Viktor. `docs/art.md` describes the pictures and the scripts in `art/` that make them, `docs/sounds.md` and `docs/music.md` the sound.

Voice: never mention Stockfish, engines or computers in anything the user sees (UI copy, templates, AI prompts). The opponent is "the coach" / "I". Coach messages are short (1–2 sentences) so they fit the speech bubbles on a phone.

### Packages

- `mrchesscoach_shared`: the models and all of the coach: rules, engine, games, coaching, puzzles, lessons, progress, and `PlayerSync`. It runs both on the server and inside the app (offline). Every call gets a `CoachContext` (`lib/src/context.dart`) with the database session, the user and the transaction.
- `mrchesscoach_server`: thin endpoints over the shared package, plus what only a server does: the language model, accounts, playing others, the web app.
- `mrchesscoach_client`: generated. `mrchesscoach_flutter`: the app.

In shared code pass `transaction: context.transaction` to EVERY database call: the ORM otherwise looks up the transaction of its own session, and SQLite then locks up. `config/generator.yaml` lists the shared package under `shared_packages`; a runner that was started before that line existed writes broken generated code and must be restarted.

### Shared package (`mrchesscoach_shared/lib/src/`)

- `chess/`: `games.dart` (`CoachGames`: start, move, retry, play on, undo, resign; the authority on the rules; with coaching on, a mistake, miss or blunder pauses the game with `awaitingDecision`), `chess_engine.dart` (the Stockfish wrapper from `stockfish_dart`; only ONE can run per process, so it is a singleton with a lock; tests call `ChessEngine.instance.shutdown()` in `tearDownAll` and run with `concurrency: 1`; for the same reason the app cannot use it again after a hot restart, only after a real one), `levels.dart` (the lowest levels use Skill Level 0 with a shallow depth, because the Elo limit bottoms out around 1320), `chess_rules.dart`.
- `coach/`: `coach.dart` (verdicts, explanations, hints, threats, questions, reviews), `game_coach.dart` (analyses each position once, classifies moves), `move_classifier.dart`, `coach_writer.dart` (all prompts; the model only gets verified facts and must not invent moves), `coach_words.dart` (the hook through which the server supplies the language model), `plain_words.dart` (what the coach says without a model: offline, on errors, over the rate limit; read off the analysed lines, so always true), `learn.dart` (openings, lessons, puzzles, mate levels, daily puzzle, mistakes), `progress.dart`, `stats_service.dart` (puzzle rating, streaks).
- `coach/content/`: hand-written `openings.dart` and `lessons.dart`; `puzzle_data.dart` (4,894 tactics) and `mate_levels.dart` (10,000+ checkmate levels in chapters, made by `mrchesscoach_server/tool/build_mate_levels.py`), both from the Lichess puzzle database (CC0). It is Dart code on purpose: Serverpod Cloud only ships the executable, `config/`, `web/` and `migrations/`. The order of levels that people have solved must not change.
- `sync/sync.dart` (`PlayerSync`): copies a player's data to the device and brings back what they did offline. `apply` can run twice without harm, replays every game by the rules, lets the later version of a game win, keeps the best stars and rechecks trophies.

### Server (`mrchesscoach_server/lib/src/`)

- `chess/`, `coach/`: `client.game.*`, `client.coach.*`, `client.learn.*`, `client.progress.*`. `coach_ai.dart` is the language model via `dartantic_ai`, configured by passwords: `geminiApiKey` (also `openaiApiKey`/`anthropicApiKey`) and optional `coachModel` (`provider:model`, default `google:gemini-3.8-flash`). `CoachAi.override` swaps in a fake for tests.
- `account/`: guest and signed-in accounts. A guest who signs in brings everything along: `guestTicket` before, `claimGuest` after. `auth/`: anonymous sign-in and email codes (in development the codes are in the runner log).
- `play/`: `client.play.*`: invitations, quick match, moves, draws, rematches, chat, reactions, reports and blocks. The database is the truth (row locks in `match_service.dart`); messages only wake up the `watch` streams, which also look by themselves now and then. Glicko-2 rating per pace (`glicko.dart`).
- `sync/`: `client.sync.download` and `upload`.
- `web/`: serves the Flutter web app; `tool/pack_web.dart` packs it after `serverpod run flutter_build`, and with `--offline` builds the offline coach.
- Trophies are only for beating the coach without help or undo; the server keeps track.

### Flutter (`mrchesscoach_flutter/lib/`)

Every main screen must fit a phone (down to 375x667) WITHOUT scrolling; only menus and lists scroll. Layouts: phone, tablet portrait (≥`Breakpoints.tablet`), wide (≥`Breakpoints.desktop` or landscape: board left, `Panel` right), and low (a phone on its side). Interface always lies on top of the scene. Scrollables can be dragged with a mouse too.

- `offline/`: `CoachClient` extends the generated client. When the network fails, calls to `game`, `coach`, `learn` and `progress` go to the `Device`: the shared package on a SQLite copy of the player's data (`LocalDevice` in `local_device.dart`, opened by `device_native.dart`). `reconnect` uploads what was done and takes a fresh copy. Playing others needs the network. On the web the same `LocalDevice` runs in a worker: `device_web.dart` is the page's side, `web_worker.dart` the worker (a program of its own, compiled to WebAssembly because `dartchess` counts in 64 bits), `web_messages.dart` what they say to each other. The page starts the engine (`web/offline/engine.js`) and gives the worker a line to it. `web/sw.js` stores the whole game in the browser, so a new version shows from the second load on. There the database has one connection: a call that forgets its transaction waits for ever. The engine has no iOS or Android build yet.
- OFFLINE PLAY IS OFF unless a build asks for it: `playsOffline` in `offline/device.dart`, set with `--dart-define=OFFLINE=true`; `OFFLINE=true serverpod run flutter_build` for the web. The engine and `dartchess` are under the GPL, and builds that are given away leave both out until Viktor has decided about the licence. Do not turn it on for a release or a deployment without asking. On the server they are not given away.
- `assets/config.json` holds the live server, which release builds use. The runner passes its own address to debug builds, and the server fills the file in on the web.
- `macos/place_engine.sh`: a build phase that takes the engine out of builds without offline play, and otherwise puts its library next to its loader. Flutter wraps each in a framework of its own, where the loader does not find it.
- `account.dart` (start-up, guest, sign-in, sign-out), `sign_in_storage.dart` (the app's preferences, so that a Mac never asks for the keychain), `settings.dart`, `audio/sfx.dart`.
- `theme.dart`: palette, `Typo`, `Breakpoints`, `AmbientBackground`. Lettering (`TitleText`, Alegreya) only for titles and large buttons; everything else is the system font (Roboto, bundled, on the web).
- `widgets/`: `surface.dart` (`Surface`, `OnPaper`, `Veil`), `panel.dart`, `paper_dialog.dart`, `buttons.dart` (`GameButton`: raised from 48 px on; `RoundButton`, `Segments`, `OnOff`), `navigation.dart` (`BottomTabs`, `SideRail`), `motion.dart`, `fx.dart` (`FxScope`, one per screen: particles, shake, flash; never inside something that scrolls), `chess_board.dart` with `board/`, `game_panels.dart`, `result_card.dart`.
- The coach: `coach_clips.dart` plays his rendered films (`CoachMood`), `coach_avatar.dart` has `CoachBust` (big), `CoachAvatar` (medallion), `CoachChat` and bubbles whose pointer finds him, `coach_presence.dart` (`OneCoach`) sees to it that he is never on the screen twice, `opposite.dart` is the start screen where you sit opposite him, and the flight from there to the board.
- `rules/` and `screens/rules_screen.dart`: chess for beginners, 15 lessons, checked in the app without the server.
- `game/chess_model.dart`: a small, display-only chess model. `dartchess` does NOT run as JavaScript and is under the GPL, so only `offline/local_device.dart` may reach it. Legal moves come from the server or the device.
- `play/`: matches against people, the invitation card (link, QR, share), chat.
- `dev/remote.dart` and `tool/remote.dart`: drive a debug build from the command line: `dart run tool/remote.dart run tap text=Play then wait 1000 then shot out.png 1`, `run display w=390 h=844 top=47 bottom=34`, `run move uci=e2e4`, `run enter text=…`, `run texts`, `run network off=true` (plays as if the network were gone). `VM_SERVICE` picks the app.

Known quirks: when many files change at once, the runner's incremental generation can leave the generated code half-written; run `serverpod generate` in the server package. Flutter changes to `const` classes, assets, shaders or `pubspec.yaml` need `hot_restart`. `dart format` 3.14.4 breaks `while (x case final y?)`.

## Working with the server

ALWAYS use the MCP server instead of the command line for the tasks below. The `serverpod runner` commands are the exception: they manage the stack itself. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_runner_logs` to read the output of the runner itself (code generation, compilation, Docker, raw server output). The only tool that also works while the server is starting or after it stopped.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `mrchesscoach_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Migrations are a narrow exception: the `migration.sql` of a generated migration MAY be edited by hand when the generated SQL would lose data — to add a data transformation, or to reach a destructive change through non-destructive steps. Never touch the other files in the migration directory, and keep the schema the SQL ends up with identical to `definition.sql` — new databases are created from that file and never run `migration.sql`.

Only when the MCP is not available or `serverpod runner start` cannot bring the server up, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for destructive changes). It only writes the migration; the runner applies pending migrations when it boots the server.

Tests need no Docker. `config/test.yaml` sets `database.dataPath`, so Serverpod starts and manages the test database (an embedded PostgreSQL) itself, and the project's `docker-compose.yaml` is not used for it. Just run `dart test` in the server package. The shared package has tests of its own (`dart test`), the app too (`flutter test`; `test/offline` runs the whole coach on a device database).

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `mrchesscoach_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.
