import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickr/core/widgets/update_visuals.dart';

void main() {
  testWidgets('progress interpolates and the reserved slot stays fixed', (
    tester,
  ) async {
    Widget screen(double? value, {bool show = true, bool reduced = false}) =>
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: UpdateLayout(
                reserve: true,
                color: Colors.black,
                panel: show
                    ? UpdateProgress(
                        value: value,
                        color: Colors.amber,
                        backgroundColor: Colors.grey,
                        label: 'Download',
                      )
                    : null,
                child: const SizedBox.expand(key: ValueKey('content')),
              ),
            ),
          ),
        );
    await tester.pumpWidget(screen(.1, show: false));
    final bounds = tester.getRect(find.byKey(const ValueKey('content')));
    await tester.pumpWidget(screen(.1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getRect(find.byKey(const ValueKey('content'))), bounds);
    await tester.pumpWidget(screen(.8));
    await tester.pump(const Duration(milliseconds: 100));
    double? fill() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;
    expect(fill(), greaterThan(.1));
    expect(fill(), lessThan(.8));
    await tester.pump(const Duration(milliseconds: 400));
    expect(fill(), .8);
    await tester.pumpWidget(screen(.3, reduced: true));
    await tester.pump();
    expect(fill(), .3);
    await tester.pumpWidget(screen(.3, show: false));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getRect(find.byKey(const ValueKey('content'))), bounds);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
