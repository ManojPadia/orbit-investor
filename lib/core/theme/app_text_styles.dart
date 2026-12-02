import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'app_colors.dart';

/// Every text style in the app. Widgets use `AppTextStyles.x` and nothing
/// else: no `TextStyle(...)` and no `Theme.of(context).textTheme` in features.
///
/// Sizes, weights, letter spacing, line heights and font family come from
/// Material 3's type scale ([_scale]), so text matches Material's widgets;
/// only the roles M3 doesn't have (badge, nav label, dialog body) use
/// [AppFontSizes]. A style that needs a runtime colour (gain/loss, status)
/// uses `AppTextStyles.x.copyWith(color: ...)` - nothing else is overridden.
abstract final class AppTextStyles {
  /// M3 sizes/weights/spacing plus the platform's font family (on iOS the
  /// display face for headings, the text face for body), exactly as
  /// `ThemeData` would build them.
  /// Order matters: the geometry styles have `inherit: false`, so they must
  /// be the receiver - merging them *into* the platform styles would replace
  /// those wholesale and drop the font family.
  ///
  /// Every size is raised by 2 and kept even ([AppFontSizes.scaled]).
  static final TextTheme _scale = _scaled(
    Typography.englishLike2021.merge(
      Typography.material2021(platform: defaultTargetPlatform).black,
    ),
  );

  /// Every role's size through [AppFontSizes.scaled] (+2, rounded to even).
  static TextTheme _scaled(TextTheme t) {
    TextStyle? grow(TextStyle? s) {
      final size = s?.fontSize;
      return size == null
          ? s
          : s!.copyWith(fontSize: AppFontSizes.scaled(size));
    }

    return t.copyWith(
      displayLarge: grow(t.displayLarge),
      displayMedium: grow(t.displayMedium),
      displaySmall: grow(t.displaySmall),
      headlineLarge: grow(t.headlineLarge),
      headlineMedium: grow(t.headlineMedium),
      headlineSmall: grow(t.headlineSmall),
      titleLarge: grow(t.titleLarge),
      titleMedium: grow(t.titleMedium),
      titleSmall: grow(t.titleSmall),
      bodyLarge: grow(t.bodyLarge),
      bodyMedium: grow(t.bodyMedium),
      bodySmall: grow(t.bodySmall),
      labelLarge: grow(t.labelLarge),
      labelMedium: grow(t.labelMedium),
      labelSmall: grow(t.labelSmall),
    );
  }

  static const _medium = FontWeight.w500;
  static const _semiBold = FontWeight.w600;
  static const _bold = FontWeight.w700;

  // Headings.
  /// Screen heading, e.g. "Welcome back".
  static final headline = _scale.headlineSmall!
      .copyWith(fontWeight: _bold, color: AppColors.textPrimary);

  /// Sheet heading, e.g. "Developer settings".
  static final titleLarge =
      _scale.titleLarge!.copyWith(color: AppColors.textPrimary);

  /// Card / section heading.
  static final title = _scale.titleMedium!
      .copyWith(fontWeight: _bold, color: AppColors.textPrimary);

  /// Brand name next to the logo.
  static final brand =
      _scale.titleMedium!.copyWith(fontWeight: _bold, color: AppColors.navy);

  /// Small group heading inside a form or sheet.
  static final titleSmall =
      _scale.titleSmall!.copyWith(color: AppColors.textPrimary);

  static const appBarTitle = TextStyle(
    fontSize: AppFontSizes.appBarTitle,
    fontWeight: _bold,
    color: AppColors.textPrimary,
  );

  /// The most prominent number on a screen: Home's current value (HOM-01).
  static final amountHero = _scale.headlineMedium!
      .copyWith(fontWeight: _bold, color: AppColors.textPrimary);

  // Body.
  static final bodyLarge =
      _scale.bodyLarge!.copyWith(color: AppColors.textPrimary);
  static final bodyLargeSecondary =
      _scale.bodyLarge!.copyWith(color: AppColors.textSecondary);
  static final body = _scale.bodyMedium!.copyWith(color: AppColors.textPrimary);
  static final bodySecondary =
      _scale.bodyMedium!.copyWith(color: AppColors.textSecondary);

  /// Emphasised value: amounts, the value side of a label/value row.
  static final bodyStrong = _scale.bodyMedium!
      .copyWith(fontWeight: _semiBold, color: AppColors.textPrimary);
  static final caption =
      _scale.bodySmall!.copyWith(color: AppColors.textPrimary);
  static final captionSecondary =
      _scale.bodySmall!.copyWith(color: AppColors.textSecondary);

  /// Heading of an error-styled box, e.g. a failed transaction (TXD-03).
  static final errorTitle = _scale.bodyMedium!
      .copyWith(fontWeight: _bold, color: AppColors.loss);

  /// Filter chip label, unselected and selected (TXN-05).
  static final chip = _scale.labelLarge!
      .copyWith(fontWeight: _medium, color: AppColors.textPrimary);
  static final chipSelected = _scale.labelLarge!
      .copyWith(fontWeight: _semiBold, color: AppColors.onNavy);

  /// Short label under an icon (quick-action tiles).
  static final label =
      _scale.labelMedium!.copyWith(color: AppColors.textPrimary);

  // Charts.
  static final chartAxis =
      _scale.labelSmall!.copyWith(color: AppColors.textSecondary);
  static final chartTooltip = _scale.labelMedium!
      .copyWith(fontWeight: _semiBold, color: AppColors.onNavy);

  // Components.
  static const dialogTitle = TextStyle(
    fontSize: AppFontSizes.dialogTitle,
    fontWeight: _bold,
    color: AppColors.textPrimary,
  );
  static const dialogBody = TextStyle(
    fontSize: AppFontSizes.dialogBody,
    height: AppFontSizes.dialogBodyLineHeight,
    color: AppColors.textSecondary,
  );
  static const button =
      TextStyle(fontSize: AppFontSizes.button, fontWeight: _semiBold);
  static const navLabel = TextStyle(
    fontSize: AppFontSizes.navLabel,
    fontWeight: _medium,
    color: AppColors.textSecondary,
  );
  static const navLabelSelected = TextStyle(
    fontSize: AppFontSizes.navLabel,
    fontWeight: _bold,
    color: AppColors.navy,
  );

  /// Status pill text; the colour is set per status.
  static const badge = TextStyle(
    fontSize: AppFontSizes.badge,
    fontWeight: _bold,
    letterSpacing: AppFontSizes.badgeLetterSpacing,
  );

  /// The theme's text roles, so Material widgets (inputs, chips, list tiles,
  /// dropdowns) render with the same styles as our own text.
  /// Every role is raised by [AppFontSizes.typeScaleDelta] too, so
  /// Material's own text (input fields, buttons, snackbars) grows with ours.
  static TextTheme textTheme(TextTheme base) {
    // `base` carries colours only (ThemeData adds sizes later), so take the
    // already-raised sizes from [_scale] rather than applying a delta.
    final grown = base.merge(_scale);
    return grown.copyWith(
      headlineSmall: grown.headlineSmall?.merge(headline),
      titleLarge: grown.titleLarge?.merge(titleLarge),
      titleMedium: grown.titleMedium?.copyWith(color: AppColors.textPrimary),
      titleSmall: grown.titleSmall?.merge(titleSmall),
      bodyLarge: grown.bodyLarge?.merge(bodyLarge),
      bodyMedium: grown.bodyMedium?.merge(body),
      bodySmall: grown.bodySmall?.merge(caption),
    );
  }
}
