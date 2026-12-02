/// Layout numbers: spacing, corner radii, sizes, font sizes and opacities.
///
/// Widgets and the theme use these names instead of bare numbers, so the
/// visual rhythm is defined once. Pure Dart; values are logical pixels.
abstract final class AppSpacing {
  static const xxs = 3.0;
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 20.0;
  static const xxxl = 24.0;
  static const huge = 32.0;
}

abstract final class AppRadius {
  static const sm = 10.0;
  static const md = 12.0;
  static const lg = 14.0;
  static const xl = 16.0;
  static const xxl = 20.0;
}

abstract final class AppSizes {
  // Icons.
  static const iconSm = 18.0;
  static const iconMd = 20.0;
  static const iconLg = 36.0;
  static const iconXl = 64.0;

  // Controls.
  static const buttonHeight = 52.0;
  static const retryButtonWidth = 140.0;
  static const retryButtonHeight = 48.0;
  static const brandLogo = 48.0;
  static const inlineSpinner = 22.0;
  static const inlineSpinnerStroke = 2.5;
  static const focusedBorderWidth = 1.5;
  static const appBarScrolledElevation = 0.5;
  static const skeletonHeight = 96.0;

  /// Content never gets wider than this (tablets, landscape keyboards).
  static const maxFormWidth = 440.0;

  // Charts (HOM-03 / HOM-07).
  static const chartHeight = 180.0;
  static const chartLineWidth = 2.5;
  static const chartLeftAxisReserved = 48.0;
  static const chartBottomAxisReserved = 26.0;
  static const chartDashLength = 4;
  static const chartTouchDot = 4.0;
  static const doughnutSize = 160.0;
  static const doughnutHole = 44.0;
  static const doughnutRing = 28.0;
  static const legendDot = 10.0;

  // Home dashboard.
  static const quickActionCircle = 48.0;
  static const sipCardWidth = 220.0;
  static const transactionIconCircle = 40.0;
  static const sheetHandleWidth = 36.0;
  static const sheetHandleHeight = 4.0;

  // Transaction details (TXD-06 status timeline).
  static const timelineDot = 12.0;
  static const timelineLineWidth = 2.0;
}

/// Font sizes for the few styles that are not one of Material 3's type-scale
/// roles. Everything else takes its size from the M3 scale (see
/// `AppTextStyles`).
abstract final class AppFontSizes {
  /// Added to every Material 3 type-scale size, so all text in the app is
  /// this many points larger than Material's defaults (larger text for
  /// readability). The custom sizes below already include it.
  static const typeScaleDelta = 2.0;

  /// Material's size for a role, raised by [typeScaleDelta] and rounded to
  /// the nearest even number (ties go up): every font size in the app is
  /// even. M3's 57 / 45 / 11 become 60 / 48 / 14.
  static double scaled(double materialSize) =>
      ((materialSize + typeScaleDelta) / 2).roundToDouble() * 2;

  // Custom sizes: even, and already include [typeScaleDelta].
  static const badge = 12.0;
  static const navLabel = 14.0;
  static const dialogBody = 18.0;
  static const button = 18.0;
  static const appBarTitle = 20.0;
  static const dialogTitle = 22.0;

  static const dialogBodyLineHeight = 1.4;
  static const badgeLetterSpacing = 0.4;
}

abstract final class AppOpacity {
  static const subtleTint = 0.08;
  static const tint = 0.12;
  static const border = 0.3;
  static const skeletonMin = 0.45;
  static const chartFill = 0.22;
}
