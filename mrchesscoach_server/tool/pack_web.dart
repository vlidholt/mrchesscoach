import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Makes the web app in [args] quick to load. Runs at the end of
/// `serverpod run flutter_build`.
///
/// Serverpod Cloud compresses text on the way, but not programs, shaders or
/// fonts, which are most of the download, and every file that it has not sent
/// lately takes a second or more. So this puts what a start needs into one
/// compressed file, in the order it is needed, all other pictures into a second
/// one, which the loading screen waits for too, and all sounds into a third. It
/// compresses the other files that gain from it, and gives every file a
/// fingerprint, so that browsers can keep it for good (see `cache_web_app.dart`).
/// The script in `mrchesscoach_flutter/web/index.html` unpacks it all again.
///
/// The files themselves stay as they are, in case a pack cannot be used.
void main(List<String> args) {
  final app = Directory(args.single);
  final files = {
    for (final file in Directory(
      '${app.path}/assets',
    ).listSync(recursive: true).whereType<File>())
      file.path.substring(app.path.length + 1): file,
  };
  final paths = files.keys.toList()..sort();

  final start = {
    for (final part in _start) ...paths.where(part.hasMatch),
  }.toList();
  final sounds = paths.where(_sounds.hasMatch).toList();
  final pictures = [
    for (final path in paths)
      if (path.startsWith('assets/assets/images/') && !start.contains(path))
        path,
  ];
  final others = {
    for (final path in paths)
      // The server makes this one up for each request.
      if (path != 'assets/assets/config.json' && !path.endsWith('.gitignore'))
        path: _compress(files[path]!),
  };

  final sound = _pack(app, 'sound', [
    for (final path in sounds) (path, files[path]!),
  ]);
  final picture = _pack(app, 'pictures', [
    for (final path in pictures) (path, files[path]!),
  ]);
  final first = _pack(
    app,
    'start',
    [for (final path in start) (path, files[path]!)],
    also: {
      'sound': sound,
      'sounds': sounds,
      'picture': picture,
      'pictures': pictures,
      'others': others,
    },
  );

  // The program, and the engines that draw it in different browsers. Chrome and
  // Safari run WebAssembly (see `web/flutter_bootstrap.js`), and what cannot
  // runs JavaScript with CanvasKit.
  final code = <String, List<Object>>{};
  for (final path in [
    'main.dart.wasm',
    'canvaskit/skwasm.wasm',
    'canvaskit/skwasm_heavy.wasm',
    'canvaskit/canvaskit.wasm',
    'canvaskit/chromium/canvaskit.wasm',
  ]) {
    final data = File('${app.path}/$path').readAsBytesSync();
    final name = '${_named(path, data)}.packed';
    final small = _gzip.encode(data);
    File('${app.path}/$name').writeAsBytesSync(small);
    code[path] = [name, small.length];
  }
  final scripts = {
    for (final path in ['main.dart.mjs', 'main.dart.js'])
      path: _named(path, File('${app.path}/$path').readAsBytesSync()),
  };
  scripts.forEach(
    (path, name) => File('${app.path}/$path').copySync('${app.path}/$name'),
  );

  final page = File('${app.path}/index.html');
  var html = page.readAsStringSync();
  void replace(Pattern from, String Function(Match match) to) {
    if (!html.contains(from)) throw StateError('index.html has no $from');
    html = html.replaceAllMapped(from, to);
  }

  replace(
    'const packed = null;',
    (_) => 'const packed = ${jsonEncode({'start': first, 'code': code})};',
  );
  // No other request before the first picture and the first line of code.
  replace(RegExp(r'loading/[\w.]+'), (match) {
    final path = match[0]!;
    final type = path.endsWith('.woff2') ? 'font/woff2' : 'image/webp';
    final data = File('${app.path}/$path').readAsBytesSync();
    return 'data:$type;base64,${base64Encode(data)}';
  });
  var bootstrap = File('${app.path}/flutter_bootstrap.js').readAsStringSync();
  scripts.forEach((path, name) {
    if (!bootstrap.contains('"$path"')) throw StateError('Nothing loads $path');
    bootstrap = bootstrap.replaceAll('"$path"', '"$name"');
  });
  replace(
    '<script src="flutter_bootstrap.js" async></script>',
    (_) => '<script>$bootstrap</script>',
  );
  page.writeAsStringSync(html);

  int size(String path) => File('${app.path}/$path').lengthSync() ~/ 1000;
  final program = code.values.take(2).fold(0, (sum, c) => sum + (c[1] as int));
  stdout.writeln(
    'Packed the web app: page ${html.length ~/ 1000} kB, program '
    '${program ~/ 1000} kB, start ${size(first)} kB (${start.length} files), '
    'pictures ${size(picture)} kB (${pictures.length} files), '
    'sounds ${size(sound)} kB (${sounds.length} files).',
  );
}

/// What a start reads first, in this order. All other pictures are in the
/// second pack by themselves, so none can be forgotten.
final _start = [
  r'/(AssetManifest\.bin|FontManifest)\.json$',
  r'\.(ttf|otf)$',
  r'^assets/shaders/',
  r'/ui/(logo|slices)',
  r'/fx/',
  r'/ui/(?!trophy_)',
  r'/images/(board|pieces/[wb]\w)\.',
  r'/opposite/(library_|chair|table|pieces|him\.)',
].map(RegExp.new);

final _sounds = RegExp(r'^assets/assets/sounds/|/music/(victory|fail)\.');

final _gzip = GZipCodec(level: 9);

/// Writes [contents] into one file: how long the list of files is, the list
/// with their sizes and whatever is in [also], and then one after the other.
/// Returns its name.
String _pack(
  Directory app,
  String name,
  List<(String, File)> contents, {
  Map<String, Object> also = const {},
}) {
  final bodies = [for (final (_, file) in contents) file.readAsBytesSync()];
  final list = utf8.encode(
    jsonEncode({
      'files': [
        for (final (i, (path, _)) in contents.indexed) [path, bodies[i].length],
      ],
      ...also,
    }),
  );
  final all = BytesBuilder(copy: false)
    ..add((ByteData(4)..setUint32(0, list.length)).buffer.asUint8List())
    ..add(list);
  bodies.forEach(all.add);
  final data = all.takeBytes();
  final path = '$name.${_fingerprint(data)}.packed';
  File('${app.path}/$path').writeAsBytesSync(_gzip.encode(data));
  return path;
}

/// The fingerprint of [file], and whether there is a compressed copy of it now.
List<Object> _compress(File file) {
  final data = file.readAsBytesSync();
  if (data.length > 4000) {
    final small = _gzip.encode(data);
    if (small.length < data.length * 0.85) {
      File('${file.path}.packed').writeAsBytesSync(small);
      return [_fingerprint(data), 1];
    }
  }
  return [_fingerprint(data)];
}

/// `folder/main.dart.wasm` as `folder/main.dart.0123456789ab.wasm`.
String _named(String path, Uint8List data) {
  final dot = path.lastIndexOf('.');
  return '${path.substring(0, dot)}.${_fingerprint(data)}'
      '${path.substring(dot)}';
}

/// Tells one version of a file from another (FNV-1a, 64 bits).
String _fingerprint(List<int> data) {
  var hash = 0xcbf29ce484222325;
  for (final byte in data) {
    hash = (hash ^ byte) * 0x100000001b3;
  }
  String hex(int half) => half.toRadixString(16).padLeft(8, '0');
  return hex(hash >>> 32) + hex(hash & 0xffffffff);
}
