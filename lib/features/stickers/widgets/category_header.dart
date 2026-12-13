import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';

/// Displays category name, badge, and collection progress at the top of each sticker page.
class CategoryHeader extends StatelessWidget {
  final String name;
  final String badgeAsset;
  final int collectedCount;
  final int totalCount;
  final int pageNumber;
  final int totalPages;
  final bool isPageComplete;

  const CategoryHeader({
    super.key,
    required this.name,
    required this.badgeAsset,
    required this.collectedCount,
    required this.totalCount,
    required this.pageNumber,
    required this.totalPages,
    required this.isPageComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = collectedCount == totalCount && totalCount > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: Row(
        children: [
          // Badge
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
                    color: AppColors.goalGoldGlow.withValues(alpha: 0.3),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(name),
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        context.tr('Page {page} of {total}', {
                          'page': pageNumber,
                          'total': totalPages,
                        }),
                        style: GoogleFonts.inter(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (isPageComplete)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.star,
                          semanticLabel: context.tr('Page complete'),
                          color: AppColors.goalGold,
                          size: 14,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Collection progress
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
    );
  }
}
