import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/constants/app_dimens.dart';
import 'package:orbit_investor/core/theme/app_theme.dart';

void main() {
  test('styles keep the platform font family and are 2 pt above M3', () {
    final themed = Typography.englishLike2021
        .merge(Typography.material2021(platform: defaultTargetPlatform).black);

    expect(AppTextStyles.headline.fontFamily, themed.headlineSmall!.fontFamily);
    expect(AppTextStyles.headline.fontFamily, isNotNull);
    expect(
      AppTextStyles.headline.fontSize,
      themed.headlineSmall!.fontSize! + 2,
    );
    expect(AppTextStyles.body.fontFamily, themed.bodyMedium!.fontFamily);
    expect(AppTextStyles.body.fontSize, themed.bodyMedium!.fontSize! + 2);
    expect(AppTextStyles.caption.fontSize, themed.bodySmall!.fontSize! + 2);
  });

  test("Material's own text (buttons, chips, inputs) is 2 pt larger too", () {
    // M3 sizes live in the geometry theme; ThemeData's textTheme has none.
    const base = Typography.englishLike2021;
    final theme = AppTheme.light().textTheme;
    expect(theme.labelLarge!.fontSize, base.labelLarge!.fontSize! + 2);
    expect(theme.bodyLarge!.fontSize, base.bodyLarge!.fontSize! + 2);
    expect(theme.bodyMedium!.fontSize, AppTextStyles.body.fontSize);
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

  test('sizes are Material + 2, rounded to the nearest even number', () {
    expect(AppFontSizes.scaled(14), 16);
    expect(AppFontSizes.scaled(11), 14);
    expect(AppFontSizes.scaled(45), 48);
    expect(AppFontSizes.scaled(57), 60);
  });

  test('every font size in the app is an even number', () {
    final theme = AppTheme.light().textTheme;
    final sizes = <String, double?>{
      'headline': AppTextStyles.headline.fontSize,
      'titleLarge': AppTextStyles.titleLarge.fontSize,
      'title': AppTextStyles.title.fontSize,
      'brand': AppTextStyles.brand.fontSize,
      'titleSmall': AppTextStyles.titleSmall.fontSize,
      'appBarTitle': AppTextStyles.appBarTitle.fontSize,
      'amountHero': AppTextStyles.amountHero.fontSize,
      'bodyLarge': AppTextStyles.bodyLarge.fontSize,
      'bodyLargeSecondary': AppTextStyles.bodyLargeSecondary.fontSize,
      'body': AppTextStyles.body.fontSize,
      'bodySecondary': AppTextStyles.bodySecondary.fontSize,
      'bodyStrong': AppTextStyles.bodyStrong.fontSize,
      'caption': AppTextStyles.caption.fontSize,
      'captionSecondary': AppTextStyles.captionSecondary.fontSize,
      'errorTitle': AppTextStyles.errorTitle.fontSize,
      'chip': AppTextStyles.chip.fontSize,
      'chipSelected': AppTextStyles.chipSelected.fontSize,
      'label': AppTextStyles.label.fontSize,
      'chartAxis': AppTextStyles.chartAxis.fontSize,
      'chartTooltip': AppTextStyles.chartTooltip.fontSize,
      'dialogTitle': AppTextStyles.dialogTitle.fontSize,
      'dialogBody': AppTextStyles.dialogBody.fontSize,
      'button': AppTextStyles.button.fontSize,
      'navLabel': AppTextStyles.navLabel.fontSize,
      'navLabelSelected': AppTextStyles.navLabelSelected.fontSize,
      'badge': AppTextStyles.badge.fontSize,
      'theme.displayLarge': theme.displayLarge?.fontSize,
      'theme.displayMedium': theme.displayMedium?.fontSize,
      'theme.displaySmall': theme.displaySmall?.fontSize,
      'theme.headlineLarge': theme.headlineLarge?.fontSize,
      'theme.headlineMedium': theme.headlineMedium?.fontSize,
      'theme.headlineSmall': theme.headlineSmall?.fontSize,
      'theme.titleLarge': theme.titleLarge?.fontSize,
      'theme.titleMedium': theme.titleMedium?.fontSize,
      'theme.titleSmall': theme.titleSmall?.fontSize,
      'theme.bodyLarge': theme.bodyLarge?.fontSize,
      'theme.bodyMedium': theme.bodyMedium?.fontSize,
      'theme.bodySmall': theme.bodySmall?.fontSize,
      'theme.labelLarge': theme.labelLarge?.fontSize,
      'theme.labelMedium': theme.labelMedium?.fontSize,
      'theme.labelSmall': theme.labelSmall?.fontSize,
    };
    for (final MapEntry(:key, :value) in sizes.entries) {
      expect(value, isNotNull, reason: key);
      expect(value! % 2, 0, reason: '$key is $value');
    }
  });
}
