import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/app.dart';
import 'package:orbit_investor/app/shell/app_shell.dart';
import 'package:orbit_investor/core/constants/app_keys.dart';
import 'package:orbit_investor/core/constants/app_strings.dart';
import 'package:orbit_investor/core/presentation/theme/app_theme.dart';
import 'package:orbit_investor/features/calculator/domain/calculator_mode.dart';
import 'package:orbit_investor/features/calculator/presentation/screens/calculator_screen.dart';

import '../../../helpers/test_overrides.dart';

void main() {
  final amount = find.byKey(AppKeys.calculatorAmount);
  final years = find.byKey(AppKeys.calculatorYears);
  final annualReturn = find.byKey(AppKeys.calculatorAnnualReturn);

  Future<void> pumpCalculator(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const CalculatorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> selectMode(WidgetTester tester, CalculatorMode mode) async {
    await tester.tap(find.byKey(AppKeys.calculatorMode(mode.name)));
    await tester.pumpAndSettle();
  }

  String fieldText(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

  String valueOf(WidgetTester tester, Key row) => tester
      .widgetList<Text>(
        find.descendant(of: find.byKey(row), matching: find.byType(Text)),
      )
      .last
      .data!;

  /// A tall window, so the whole form and the results are built at once.
  void useTallView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1290, 6000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows the SIP reference result for the defaults and the '
      'disclaimer (CAL-04 / CAL-07)', (tester) async {
    useTallView(tester);
    await pumpCalculator(tester);

    expect(fieldText(tester, amount), '10000');
    expect(fieldText(tester, annualReturn), '12');
    expect(fieldText(tester, years), '10');
    expect(valueOf(tester, AppKeys.calculatorInvested), '₹12,00,000');
    expect(valueOf(tester, AppKeys.calculatorReturns), '₹11,23,391');
    expect(valueOf(tester, AppKeys.calculatorMaturity), '₹23,23,391');
    expect(find.byKey(AppKeys.calculatorChart), findsOneWidget);
    expect(find.text(AppStrings.calculatorDisclaimer), findsOneWidget);
  });

  testWidgets('results update live while typing', (tester) async {
    useTallView(tester);
    await pumpCalculator(tester);

    await tester.enterText(amount, '5000');
    await tester.enterText(annualReturn, '10');
    await tester.enterText(years, '15');
    await tester.pump();

    expect(valueOf(tester, AppKeys.calculatorMaturity), '₹20,89,621');
  });

  testWidgets('CAL-03: invalid input shows an inline message and hides the '
      'results; fixing it brings them back', (tester) async {
    useTallView(tester);
    await pumpCalculator(tester);

    await tester.enterText(amount, '499');
    await tester.pump();
    expect(
      find.text(AppStrings.amountOutOfRange('₹500', '₹1,00,000')),
      findsOneWidget,
    );
    expect(find.byKey(AppKeys.calculatorResults), findsNothing);
    expect(find.byKey(AppKeys.calculatorResultsHidden), findsOneWidget);
    // The disclaimer stays.
    expect(find.text(AppStrings.calculatorDisclaimer), findsOneWidget);

    await tester.enterText(amount, '');
    await tester.pump();
    expect(find.text(AppStrings.amountRequired), findsOneWidget);

    await tester.enterText(amount, '500');
    await tester.enterText(annualReturn, '1.2.3');
    await tester.pump();
    expect(find.text(AppStrings.annualReturnNotNumber), findsOneWidget);
    expect(find.byKey(AppKeys.calculatorResults), findsNothing);

    await tester.enterText(annualReturn, '12');
    await tester.pump();
    expect(find.byKey(AppKeys.calculatorResults), findsOneWidget);
  });

  testWidgets('input formatters keep letters out of the numeric fields', (
    tester,
  ) async {
    useTallView(tester);
    await pumpCalculator(tester);

    await tester.enterText(amount, '12ab3.4');
    await tester.enterText(annualReturn, '1x2.5%');
    await tester.pump();
    expect(fieldText(tester, amount), '1234');
    expect(fieldText(tester, annualReturn), '12.5');
  });

  testWidgets('CAL-01: switching modes keeps each mode\'s inputs', (
    tester,
  ) async {
    useTallView(tester);
    await pumpCalculator(tester);

    await tester.enterText(amount, '2500');
    await tester.enterText(annualReturn, '8');
    await tester.enterText(years, '5');
    await tester.pump();

    await selectMode(tester, CalculatorMode.lumpsum);
    expect(find.text(AppStrings.calculatorAmountLumpsum), findsOneWidget);
    expect(fieldText(tester, amount), '100000');
    expect(fieldText(tester, years), '10');
    expect(valueOf(tester, AppKeys.calculatorMaturity), '₹3,10,585');

    await tester.enterText(amount, '50000');
    await tester.enterText(annualReturn, '8');
    await tester.enterText(years, '5');
    await tester.pump();
    expect(valueOf(tester, AppKeys.calculatorMaturity), '₹73,466');

    await selectMode(tester, CalculatorMode.sip);
    expect(fieldText(tester, amount), '2500');
    expect(fieldText(tester, annualReturn), '8');
    expect(fieldText(tester, years), '5');
    expect(valueOf(tester, AppKeys.calculatorMaturity), '₹1,84,917');
  });

  testWidgets('CAL-08: dragging a slider updates its text field', (
    tester,
  ) async {
    useTallView(tester);
    await pumpCalculator(tester);

    final slider = find.byKey(AppKeys.calculatorYearsSlider);
    final left = tester.getTopLeft(slider);
    final size = tester.getSize(slider);
    // Far right end of the track: the maximum, 40 years.
    await tester.tapAt(left + Offset(size.width - 1, size.height / 2));
    await tester.pumpAndSettle();
    expect(fieldText(tester, years), '40');

    await tester.enterText(years, '20');
    await tester.pump();
    expect(tester.widget<Slider>(slider).value, 20);
  });

  testWidgets('inputs survive switching to another tab and back (NAV-03)', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(initialSession: demoSession()),
        child: const OrbitApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.tab(AppTab.calculator.name)));
    await tester.pumpAndSettle();

    await tester.enterText(amount, '7000');
    await tester.pump();
    await tester.tap(find.byKey(AppKeys.tab(AppTab.home.name)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.tab(AppTab.calculator.name)));
    await tester.pumpAndSettle();

    expect(fieldText(tester, amount), '7000');
    // Dispose the scope so the session-expiry timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in const [Size(360, 640), Size(430, 932)]) {
    testWidgets('layout fits ${size.width.toInt()}x${size.height.toInt()} '
        'at text scale 1.3, in both modes and with errors', (tester) async {
      tester.view
        ..physicalSize = size * 3
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpCalculator(tester);
      final list = find
          .descendant(
            of: find.byKey(AppKeys.calculatorList),
            matching: find.byType(Scrollable),
          )
          .first;

      /// Scrolls until [target] is built and visible, then checks the
      /// frame laid out without overflow.
      Future<void> scrollTo(Finder target, {bool up = false}) async {
        await tester.scrollUntilVisible(
          target,
          up ? -200 : 200,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final disclaimer = find.text(AppStrings.calculatorDisclaimer);
      final lumpsum = find.byKey(
        AppKeys.calculatorMode(CalculatorMode.lumpsum.name),
      );

      await scrollTo(disclaimer);
      await scrollTo(lumpsum, up: true);
      await selectMode(tester, CalculatorMode.lumpsum);

      // The largest possible figures.
      await tester.enterText(amount, '10000000');
      await scrollTo(annualReturn);
      await tester.enterText(annualReturn, '30');
      await scrollTo(years);
      await tester.enterText(years, '40');
      await tester.pump();
      await scrollTo(find.byKey(AppKeys.calculatorMaturity));
      await scrollTo(disclaimer);

      // Every field showing an error at once.
      await scrollTo(amount, up: true);
      await tester.enterText(amount, '1');
      await scrollTo(annualReturn);
      await tester.enterText(annualReturn, '1.2.3');
      await scrollTo(years);
      await tester.enterText(years, '99');
      await tester.pump();
      await scrollTo(disclaimer);
    });
  }
}
