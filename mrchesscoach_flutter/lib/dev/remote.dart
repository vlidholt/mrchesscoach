import 'dart:convert';
import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

import '../settings.dart';

typedef RemoteCommand = Future<Object?> Function(Map<String, String> args);

/// Lets a script take screenshots of, and drive, a debug build through the VM
/// service. Does nothing in release builds.
abstract final class DevRemote {
  static final screen = GlobalKey();
  static final _commands = <String, RemoteCommand>{};
  static bool _registered = false;

  /// The screen to imitate, or null for the window itself.
  static final display = ValueNotifier<MediaQueryData?>(null);

  /// Wraps the app so that it can be photographed, and shown as on another
  /// device.
  static Widget frame(Widget child) => kReleaseMode
      ? child
      : ValueListenableBuilder(
          valueListenable: display,
          child: RepaintBoundary(key: screen, child: child),
          builder: (context, data, child) => FittedBox(
            child: SizedBox.fromSize(
              size: data?.size ?? MediaQuery.sizeOf(context),
              child: MediaQuery(
                data: data ?? MediaQuery.of(context),
                child: child!,
              ),
            ),
          ),
        );

  /// Runs a command from within the app.
  static Future<Object?> perform(String name, Map<String, String> args) async =>
      _commands[name]!(args);

  static void on(String name, RemoteCommand command) {
    if (kReleaseMode) return;
    _commands[name] = command;
  }

  /// Pressing by place or by text, as in the picture `shot` makes.
  static void _addTouch() {
    Future<void> press(Offset at, {Offset? to, int ms = 60}) async {
      final box = screen.currentContext!.findRenderObject()! as RenderBox;
      final from = box.localToGlobal(at);
      final binding = GestureBinding.instance;
      final pointer = _pointer++;
      binding
        ..handlePointerEvent(
          PointerAddedEvent(pointer: pointer, position: from),
        )
        ..handlePointerEvent(
          PointerDownEvent(pointer: pointer, position: from),
        );
      var last = from;
      if (to != null) {
        final end = box.localToGlobal(to);
        for (var i = 1; i <= 12; i++) {
          await Future<void>.delayed(Duration(milliseconds: ms ~/ 12 + 8));
          final next = Offset.lerp(from, end, i / 12)!;
          binding.handlePointerEvent(
            PointerMoveEvent(
              pointer: pointer,
              position: next,
              delta: next - last,
            ),
          );
          last = next;
        }
      } else {
        await Future<void>.delayed(Duration(milliseconds: ms));
      }
      binding
        ..handlePointerEvent(PointerUpEvent(pointer: pointer, position: last))
        ..handlePointerEvent(
          PointerRemovedEvent(pointer: pointer, position: last),
        );
    }

    Offset number(Map<String, String> args, String x, String y) =>
        Offset(double.parse(args[x]!), double.parse(args[y]!));

    /// The middle of the last thing on screen with this text or button label.
    Offset? find(String text) {
      Offset? found;
      final root = screen.currentContext!;
      final frame = root.findRenderObject()! as RenderBox;
      void visit(Element element) {
        final widget = element.widget;
        final match = switch (widget) {
          Text(:final data) => data == text,
          RichText(text: final span) => span.toPlainText() == text,
          Semantics(properties: SemanticsProperties(:final label)) =>
            label == text,
          Tooltip(:final message) => message == text,
          _ => false,
        };
        if (match) {
          final box = element.findRenderObject();
          if (box is RenderBox && box.hasSize && box.attached) {
            final at = box.localToGlobal(
              box.size.center(Offset.zero),
              ancestor: frame,
            );
            if ((Offset.zero & frame.size).contains(at)) found = at;
          }
        }
        element.debugVisitOnstageChildren(visit);
      }

      (root as Element).debugVisitOnstageChildren(visit);
      return found;
    }

    on('tap', (args) async {
      final at = args['text'] == null
          ? number(args, 'x', 'y')
          : find(args['text']!);
      if (at == null) throw StateError('Not on screen: ${args['text']}');
      await press(at, ms: int.parse(args['ms'] ?? '60'));
      return '${at.dx.round()},${at.dy.round()}';
    });
    on('drag', (args) async {
      await press(
        number(args, 'x', 'y'),
        to: number(args, 'x2', 'y2'),
        ms: int.parse(args['ms'] ?? '300'),
      );
      return 'ok';
    });
    on('enter', (args) async {
      final focus = FocusManager.instance.primaryFocus?.context;
      var field = focus?.findAncestorStateOfType<EditableTextState>();
      // Without the focus, the topmost field.
      void visit(Element element) {
        if (element is StatefulElement && element.state is EditableTextState) {
          field = element.state as EditableTextState;
        }
        element.debugVisitOnstageChildren(visit);
      }

      if (field == null)
        (screen.currentContext! as Element).visitChildren(visit);
      if (field == null) throw StateError('No text field on screen');
      field!.userUpdateTextEditingValue(
        TextEditingValue(
          text: args['text']!,
          selection: TextSelection.collapsed(offset: args['text']!.length),
        ),
        SelectionChangedCause.keyboard,
      );
      return 'ok';
    });
    on('texts', (_) async {
      final all = <String>[];
      void visit(Element element) {
        if (element.widget case RichText(:final text)) {
          all.add(text.toPlainText());
        }
        element.debugVisitOnstageChildren(visit);
      }

      (screen.currentContext! as Element).debugVisitOnstageChildren(visit);
      return all;
    });
  }

  static int _pointer = 5000;

  static void start() {
    if (kReleaseMode || _registered) return;
    _registered = true;
    _addTouch();
    registerExtension('ext.coach.shot', (_, args) async {
      final box =
          screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(
        pixelRatio: double.parse(args['scale'] ?? '2'),
      );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return ServiceExtensionResponse.result(
        jsonEncode({'png': base64Encode(png!.buffer.asUint8List())}),
      );
    });
    on('set', (args) async {
      for (final MapEntry(:key, :value) in args.entries) {
        switch (key) {
          case 'board3d':
            Settings.instance.board3d = value == 'true';
          case 'sound':
            Settings.instance.sound = value == 'true';
        }
      }
      return 'ok';
    });
    on('display', (args) async {
      double number(String key) => double.parse(args[key] ?? '0');
      final view = MediaQueryData.fromView(
        ui.PlatformDispatcher.instance.views.first,
      );
      display.value = args['w'] == null
          ? null
          : view.copyWith(
              size: Size(number('w'), number('h')),
              devicePixelRatio: args['ratio'] == null
                  ? view.devicePixelRatio
                  : number('ratio'),
              padding: EdgeInsets.fromLTRB(
                0,
                number('top'),
                number('right'),
                number('bottom'),
              ),
            );
      return 'ok';
    });
    registerExtension('ext.coach.run', (_, args) async {
      final command = _commands[args['command']];
      if (command == null) {
        return ServiceExtensionResponse.error(
          ServiceExtensionResponse.extensionError,
          'Unknown command. Known: ${_commands.keys.join(', ')}',
        );
      }
      try {
        return ServiceExtensionResponse.result(
          jsonEncode({'result': await command(args)}),
        );
      } catch (e, stack) {
        return ServiceExtensionResponse.error(
          ServiceExtensionResponse.extensionError,
          '$e\n$stack',
        );
      }
    });
  }
}
