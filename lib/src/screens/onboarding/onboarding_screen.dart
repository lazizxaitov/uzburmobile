import 'package:flutter/material.dart';
import '../../theme/page_transitions.dart';

import '../../../l10n/app_localizations.dart';
import '../home/home_screen.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/remote_image.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final title = _localized(
      ru: state.splashTitleRu,
      uz: state.splashTitleUz,
      lang: lang,
      fallback: l10n.onboardingTitle,
    );
    final subtitle = _localized(
      ru: state.splashSubtitleRu,
      uz: state.splashSubtitleUz,
      lang: lang,
      fallback: l10n.onboardingSubtitle,
    );
    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.bgMain.withValues(alpha: 0.5),
                    AppColors.bgWhite,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _go(context),
                        child: Text(
                          l10n.skip,
                          style: TextStyle(
                            color: AppColors.primaryDark.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 280,
                                height: 280,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.10,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: RemoteImage(
                                  url: state.splashImageUrl,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 32, height: 1.15),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textMain.withValues(
                                          alpha: 0.7,
                                        ),
                                        height: 1.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 6,
                        shadowColor: AppColors.primary.withValues(alpha: 0.2),
                      ),
                      onPressed: () => _go(context),
                      child: Text(
                        l10n.start,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _go(BuildContext context) async {
    await AppStateScope.of(context).markOnboardingSeen();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(AppPageRoute<void>(builder: (_) => const HomeScreen()));
  }

  String _localized({
    required String ru,
    required String uz,
    required String lang,
    required String fallback,
  }) {
    final ruText = ru.trim();
    final uzText = uz.trim();
    if (lang == 'uz') {
      return uzText.isNotEmpty
          ? uzText
          : (ruText.isNotEmpty ? ruText : fallback);
    }
    return ruText.isNotEmpty ? ruText : (uzText.isNotEmpty ? uzText : fallback);
  }
}
