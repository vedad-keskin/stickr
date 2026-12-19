import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/widgets/update_visuals.dart';
import 'support/test_fonts.dart';

void main() {
  setUpAll(installTestFonts);
  testWidgets('progress animates without idle artifacts or resizing the page', (
    tester,
  ) async {
    Widget screen(double? value, {bool show = true, bool reduced = false}) =>
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: UpdateLayout(
                enabled: true,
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
    expect(bounds, tester.getRect(find.byType(Scaffold)));
    expect(find.text('Google Play'), findsNothing);
    await tester.pumpWidget(screen(.1));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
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
    expect(find.text('80%'), findsOneWidget);
    await tester.pumpWidget(screen(.3, reduced: true));
    await tester.pump();
    expect(fill(), .3);
    final progressText = tester.widget<Text>(find.text('30%'));
    expect(progressText.textAlign, TextAlign.center);
    expect(progressText.style!.fontFamily, startsWith('Orbitron'));
    expect(progressText.style!.decoration, TextDecoration.none);
    expect(
      tester.getCenter(find.text('30%')).dx,
      tester.getCenter(find.byType(LinearProgressIndicator)).dx,
    );
    await tester.pumpWidget(screen(null, reduced: true));
    await tester.pump();
    expect(find.textContaining('%'), findsNothing);
    await tester.pumpWidget(screen(.3, show: false));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getRect(find.byKey(const ValueKey('content'))), bounds);
    expect(find.text('Google Play'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
