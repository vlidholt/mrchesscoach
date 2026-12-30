import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/widgets/paper_dialog.dart';

void main() {
  late BuildContext inside;

  Future<void> open(WidgetTester tester, void Function(String?) got) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => got(
              await showDialog<String>(
                context: context,
                builder: (context) {
                  inside = context;
                  return const Center(child: Text('window'));
                },
              ),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    expect(find.text('window'), findsOneWidget);
  }

  testWidgets('closes the window with its result', (tester) async {
    String? result;
    await open(tester, (r) => result = r);
    PaperDialog.close(inside, 'done');
    await tester.pumpAndSettle();
    expect(find.text('window'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(result, 'done');
  });

  testWidgets('leaves the page alone when the player was faster', (
    tester,
  ) async {
    await open(tester, (_) {});
    // Beside the window, and the answer comes while it still fades.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 20));
    expect(inside.mounted, isTrue);
    PaperDialog.close(inside, 'late');
    await tester.pumpAndSettle();
    PaperDialog.close(inside, 'later');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('closes the window below another one', (tester) async {
    String? result;
    await open(tester, (r) => result = r);
    showDialog<void>(
      context: inside,
      builder: (_) => const Center(child: Text('on top')),
    );
    await tester.pumpAndSettle();
    PaperDialog.close(inside, 'done');
    await tester.pumpAndSettle();
    expect(find.text('window'), findsNothing);
    expect(find.text('on top'), findsOneWidget);
    expect(result, 'done');
  });
}
