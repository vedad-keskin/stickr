import 'package:stickr/core/localization/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';

/// Top stats bar showing user info, progress, and navigation controls.
/// Used in both CategorySelectScreen and StickerPageScreen.
class CollectionStats extends StatelessWidget {
  final int collectedCount;
  final int totalStickers;
  final String username;
  final VoidCallback? onProfile;
  final VoidCallback? onLogout;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String? syncError;

  const CollectionStats({
    super.key,
    required this.collectedCount,
    required this.totalStickers,
    required this.username,
    this.onProfile,
    this.onLogout,
    this.onBack,
    this.trailing,
    this.syncError,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalStickers > 0 ? collectedCount / totalStickers : 0.0;
    final pct = (progress * 100).toStringAsFixed(1);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row 1: Navigation, user, logout
            LayoutBuilder(
              builder: (context, constraints) {
                final fixedWidth =
                    28.0 +
                    (onBack != null ? 36 : 0) +
                    (onLogout != null ? 36 : 0);
                final available = (constraints.maxWidth - fixedWidth).clamp(
                  0.0,
                  double.infinity,
                );
                final nameText = Text(
                  username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.orbitron(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                );
                final nameLabel = onProfile == null
                    ? nameText
                    : TextButton(
                        onPressed: onProfile,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                          alignment: Alignment.centerLeft,
                        ),
                        child: nameText,
                      );
                return Row(
                  children: [
                    if (onBack != null) ...[
                      IconButton(
                        onPressed: onBack,
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                        tooltip: context.tr('Back'),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    const Icon(
                      Icons.sports_soccer,
                      color: AppColors.pitchGreenGlow,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    if (trailing == null)
                      Expanded(child: nameLabel)
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: available / 2),
                        child: nameLabel,
                      ),
                    if (trailing != null)
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: trailing!,
                        ),
                      ),
                    if (onLogout != null)
                      IconButton(
                        onPressed: onLogout,
                        icon: const Icon(
                          Icons.logout,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        tooltip: context.tr('Logout'),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),

            // Row 2: Full-width progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.cardBorderUncollected,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress >= 1.0
                      ? AppColors.goalGold
                      : AppColors.pitchGreenGlow,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$collectedCount/$totalStickers ($pct%)',
              style: GoogleFonts.orbitron(
                color: AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (syncError != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    syncError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
