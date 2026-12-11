import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/football_background.dart';

/// Shared presentation for account, username and recovery screens.
class AccountLayout extends StatelessWidget {
  final String title;
  final Widget child;
  final bool showBack;
  final bool busy;
  const AccountLayout({
    super.key,
    required this.title,
    required this.child,
    this.showBack = true,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final text = GoogleFonts.orbitronTextTheme(base.textTheme).apply(
      bodyColor: AppColors.brandCream,
      displayColor: AppColors.brandCream,
    );
    return Theme(
      data: base.copyWith(
        textTheme: text,
        inputDecorationTheme: base.inputDecorationTheme.copyWith(
          labelStyle: GoogleFonts.orbitron(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
          hintStyle: GoogleFonts.orbitron(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
          filled: true,
          fillColor: AppColors.pitchDark,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.pitchGreenLight,
            foregroundColor: AppColors.brandCream,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            textStyle: GoogleFonts.orbitron(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.pitchGreenGlow,
            textStyle: GoogleFonts.orbitron(fontSize: 12, height: 1.5),
          ),
        ),
      ),
      child: PopScope(
        canPop: !busy && showBack,
        child: Scaffold(
          backgroundColor: AppColors.brandBackground,
          body: Stack(
            children: [
              const Positioned.fill(
                child: FootballBackground(showPitchLine: false),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              if (showBack)
                                IconButton(
                                  onPressed: busy
                                      ? null
                                      : () => Navigator.of(context).maybePop(),
                                  tooltip: context.tr('Back'),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                )
                              else
                                const SizedBox(width: 48),
                              Expanded(
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.orbitron(
                                    color: AppColors.brandCream,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 64,
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.brandOrange,
                                  AppColors.goalGold,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: .88),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.cardBorderUncollected,
                              ),
                            ),
                            child: DefaultTextStyle(
                              style: GoogleFonts.orbitron(
                                color: AppColors.brandCream.withValues(
                                  alpha: .85,
                                ),
                                fontSize: 12,
                                height: 1.7,
                              ),
                              child: child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
