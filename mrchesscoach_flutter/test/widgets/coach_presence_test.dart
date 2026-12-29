import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/widgets/coach_presence.dart';

void main() {
  Finder coach(String key) => find.byKey(ValueKey(key), skipOffstage: false);

  double shown(WidgetTester tester, String key) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: coach(key),
              matching: find.byType(FadeTransition, skipOffstage: false),
            )
            .first,
      )
      .opacity
      .value;

  Widget one(String key) =>
      OneCoach(child: SizedBox(key: ValueKey(key), width: 10, height: 10));

  Future<NavigatorState> open(WidgetTester tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        home: Scaffold(body: one('page')),
      ),
    );
    await tester.pumpAndSettle();
    return key.currentState!;
  }

  Future<void> dialog(NavigatorState navigator, Widget child) =>
      showDialog<void>(context: navigator.context, builder: (_) => child);

  testWidgets('He leaves the page for a dialog and comes back', (tester) async {
    final navigator = await open(tester);
    expect(shown(tester, 'page'), 1);

    dialog(navigator, Dialog(child: one('dialog'))).ignore();
    await tester.pumpAndSettle();
    expect(shown(tester, 'page'), 0);
    expect(shown(tester, 'dialog'), 1);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(shown(tester, 'page'), 1);
  });

  testWidgets('He stays when a dialog comes without him', (tester) async {
    final navigator = await open(tester);
    dialog(navigator, const Dialog(child: Text('Hello'))).ignore();
    await tester.pumpAndSettle();
    expect(shown(tester, 'page'), 1);
  });

  testWidgets('Only the last of several dialogs has him', (tester) async {
    final navigator = await open(tester);
    dialog(navigator, Dialog(child: one('first'))).ignore();
    await tester.pumpAndSettle();
    dialog(navigator, Dialog(child: one('second'))).ignore();
    await tester.pumpAndSettle();
    expect(shown(tester, 'page'), 0);
    expect(shown(tester, 'first'), 0);
    expect(shown(tester, 'second'), 1);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(shown(tester, 'first'), 1);
    expect(shown(tester, 'page'), 0);
  });
}
