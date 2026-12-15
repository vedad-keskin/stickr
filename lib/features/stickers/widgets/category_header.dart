import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';

/// Collection details, with optional page information or inline controls.
class CategoryHeader extends StatelessWidget {
  final String name;
  final String? shortName;
  final String badgeAsset;
  final int collectedCount;
  final int totalCount;
  final int? pageNumber;
  final int? totalPages;
  final bool isPageComplete;
  final Widget? leading;
  final Widget? subtitle;
  final VoidCallback? onTap;

  const CategoryHeader({
    super.key,
    required this.name,
    this.shortName,
    required this.badgeAsset,
    required this.collectedCount,
    required this.totalCount,
    this.pageNumber,
    this.totalPages,
    this.isPageComplete = false,
    this.leading,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = collectedCount == totalCount && totalCount > 0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: isComplete
              ? AppColors.goalGold.withValues(alpha: 0.4)
              : AppColors.divider,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('collection-header-action'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          splashColor: AppColors.pitchGreenGlow.withValues(alpha: .1),
          highlightColor: AppColors.pitchGreenGlow.withValues(alpha: .05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Badge
                leading ??
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.pitchDark,
                        border: Border.all(
                          color: isComplete
                              ? AppColors.goalGold.withValues(alpha: 0.5)
                              : AppColors.divider,
                          width: 1.5,
                        ),
                        boxShadow: [
                          if (isComplete)
                            BoxShadow(
                              color: AppColors.goalGoldGlow.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      child: ClipOval(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Image.asset(
                            badgeAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.category,
                              color: AppColors.textMuted,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                const SizedBox(width: 12),

                // Name & page
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tooltip(
                        message: context.tr(name),
                        child: Text(
                          context.tr(shortName ?? name).toUpperCase(),
                          key: const ValueKey('collection-header-name'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            height: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (subtitle != null ||
                          (pageNumber != null && totalPages != null)) ...[
                        const SizedBox(height: 4),
                        DefaultTextStyle.merge(
                          style: GoogleFonts.outfit(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          ),
                          child:
                              subtitle ??
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      context.tr('Page {page} of {total}', {
                                        'page': pageNumber!,
                                        'total': totalPages!,
                                      }).toUpperCase(),
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isPageComplete)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: Icon(
                                        Icons.star,
                                        semanticLabel: context.tr(
                                          'Page complete',
                                        ),
                                        color: AppColors.goalGold,
                                        size: 14,
                                      ),
                                    ),
                                ],
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Collection progress
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? AppColors.goalGold.withValues(alpha: 0.15)
                        : AppColors.pitchDark,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: isComplete
                          ? AppColors.goalGold.withValues(alpha: 0.5)
                          : AppColors.cardBorderUncollected,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isComplete)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.star,
                            color: AppColors.goalGold,
                            size: 14,
                          ),
                        ),
                      Text(
                        '$collectedCount/$totalCount',
                        style: GoogleFonts.orbitron(
                          color: isComplete
                              ? AppColors.goalGold
                              : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
