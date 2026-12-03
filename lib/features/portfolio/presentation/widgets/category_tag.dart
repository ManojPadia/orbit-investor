import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';

/// The asset category with its sub-category (`EQUITY · LARGE CAP`), in the
/// category's chart colour. Used on holding cards and the scheme header.
class CategoryTag extends StatelessWidget {
  const CategoryTag({
    super.key,
    required this.category,
    required this.subCategory,
  });

  final AssetCategory category;
  final String subCategory;

  @override
  Widget build(BuildContext context) {
    final text = subCategory.isEmpty
        ? category.label
        : AppStrings.dotSeparated(category.label, subCategory);
    return TagPill(text: text, color: AppColors.forCategory(category));
  }
}
