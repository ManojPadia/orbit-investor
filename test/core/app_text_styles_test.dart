import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/theme/app_theme.dart';

void main() {
  test('styles keep the platform font family and the M3 size', () {
    final themed = Typography.englishLike2021
        .merge(Typography.material2021(platform: defaultTargetPlatform).black);

    expect(AppTextStyles.headline.fontFamily, themed.headlineSmall!.fontFamily);
    expect(AppTextStyles.headline.fontFamily, isNotNull);
    expect(AppTextStyles.headline.fontSize, themed.headlineSmall!.fontSize);
    expect(AppTextStyles.body.fontFamily, themed.bodyMedium!.fontFamily);
    expect(AppTextStyles.body.fontSize, themed.bodyMedium!.fontSize);
  });

  test('every text style sets a colour except the ones coloured at runtime', () {
    final styles = <TextStyle>[
      AppTextStyles.headline,
      AppTextStyles.titleLarge,
      AppTextStyles.title,
      AppTextStyles.brand,
      AppTextStyles.titleSmall,
      AppTextStyles.appBarTitle,
      AppTextStyles.bodyLarge,
      AppTextStyles.bodyLargeSecondary,
      AppTextStyles.body,
      AppTextStyles.bodySecondary,
      AppTextStyles.bodyStrong,
      AppTextStyles.caption,
      AppTextStyles.captionSecondary,
      AppTextStyles.dialogTitle,
      AppTextStyles.dialogBody,
      AppTextStyles.navLabel,
      AppTextStyles.navLabelSelected,
    ];
    for (final style in styles) {
      expect(style.color, isNotNull, reason: style.debugLabel);
    }
  });

  test('the theme uses AppTextStyles for its components', () {
    final theme = AppTheme.light();
    expect(theme.appBarTheme.titleTextStyle, AppTextStyles.appBarTitle);
    expect(theme.dialogTheme.titleTextStyle, AppTextStyles.dialogTitle);
    expect(theme.dialogTheme.contentTextStyle, AppTextStyles.dialogBody);
    expect(
      theme.navigationBarTheme.labelTextStyle!.resolve({WidgetState.selected}),
      AppTextStyles.navLabelSelected,
    );
    expect(theme.navigationBarTheme.labelTextStyle!.resolve({}), AppTextStyles.navLabel);
  });
}
