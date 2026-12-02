import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/app/shell/app_shell.dart';
import 'package:orbit_investor/app/shell/back_policy.dart';

void main() {
  test('Back on the Home root asks to exit (NAV-04)', () {
    expect(resolveRootBack(AppTab.home.index), RootBackAction.confirmExit);
  });

  test('Back on any other tab root switches to Home (NAV-04)', () {
    expect(resolveRootBack(AppTab.portfolio.index), RootBackAction.switchToHome);
    expect(resolveRootBack(AppTab.calculator.index), RootBackAction.switchToHome);
  });

  test('Home is the first tab', () {
    expect(AppTab.home.index, homeTabIndex);
  });
}
