// ignore_for_file: avoid_print, depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';

import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

/// Screenshots and drives a running debug build.
///
///     dart run tool/remote.dart shot out.png [scale]
///     dart run tool/remote.dart run display w=375 h=667
///     dart run tool/remote.dart run tap text=Play then wait 800 then shot out.png
///
/// Several steps can be chained with `then`, and `wait 500` pauses. A build that
/// was not started by the Serverpod runner is found by its VM service address in
/// the environment variable `VM_SERVICE`.
Future<void> main(List<String> args) async {
  final uri = (Platform.environment['VM_SERVICE'] ?? _runnerService())
      .replaceFirst('http://', 'ws://')
      .replaceFirst(RegExp(r'/?$'), '/ws');
  final service = await vmServiceConnectUri(uri);
  final vm = await service.getVM();
  IsolateRef? isolate;
  for (final ref in vm.isolates!) {
    final full = await service.getIsolate(ref.id!);
    if (full.extensionRPCs?.contains('ext.coach.shot') ?? false) isolate = ref;
  }
  if (isolate == null) {
    print('The app is not running with the dev remote.');
    exit(1);
  }
  var step = <String>[];
  Future<void> perform() async {
    switch (step) {
      case ['shot', final path, ...final rest]:
        final r = await service.callServiceExtension(
          'ext.coach.shot',
          isolateId: isolate!.id,
          args: {if (rest.isNotEmpty) 'scale': rest.first},
        );
        File(path).writeAsBytesSync(base64Decode(r.json!['png'] as String));
        print(path);
      case ['slow', final factor]:
        // How many times slower everything moves; 1 is normal.
        await service.callServiceExtension(
          'ext.flutter.timeDilation',
          isolateId: isolate!.id,
          args: {'timeDilation': factor},
        );
      case ['wait', final ms]:
        await Future<void>.delayed(Duration(milliseconds: int.parse(ms)));
      case ['run', final command, ...final rest]:
        try {
          final r = await service.callServiceExtension(
            'ext.coach.run',
            isolateId: isolate!.id,
            args: {
              'command': command,
              for (final a in rest)
                a.substring(0, a.indexOf('=')): a.substring(a.indexOf('=') + 1),
            },
          );
          print(jsonEncode(r.json!['result']));
        } on RPCError catch (e) {
          print('${e.message} ${e.details}');
        }
      default:
        print('Unknown step $step');
    }
  }

  for (final a in args) {
    if (a == 'then') {
      await perform();
      step = [];
    } else {
      step.add(a);
    }
  }
  await perform();
  await service.dispose();
}

String _runnerService() {
  final info = File(
    '../mrchesscoach_server/.dart_tool/serverpod/'
    'flutter-vm-service-info-mrchesscoach.json',
  );
  return (jsonDecode(info.readAsStringSync()) as Map)['uri'] as String;
}
