import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Gentle 3-step onboarding for curious non-Muslims. Skippable anytime.
class OnboardingSheet extends StatefulWidget {
  const OnboardingSheet({
    super.key,
    required this.onComplete,
    required this.onStartFirstQuestion,
  });

  final VoidCallback onComplete;
  final VoidCallback onStartFirstQuestion;

  @override
  State<OnboardingSheet> createState() => _OnboardingSheetState();
}

class _OnboardingSheetState extends State<OnboardingSheet> {
  int _step = 0;

  List<({String eyebrow, String title, String body})> get _pages => [
    (
      eyebrow: AppStrings.t('welcome'),
      title: AppStrings.t('onboard1_title'),
      body: AppStrings.t('onboard1_body'),
    ),
    (
      eyebrow: AppStrings.t('onboard2_eyebrow'),
      title: AppStrings.t('onboard2_title'),
      body: AppStrings.t('onboard2_body'),
    ),
    (
      eyebrow: AppStrings.t('onboard3_eyebrow'),
      title: AppStrings.t('onboard3_title'),
      body: AppStrings.t('onboard3_body'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final page = _pages[_step];
    return Dialog(
      backgroundColor: AppColors.pine950,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.onPineBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const DawnLogoMark(size: 28),
                  TextButton.icon(
                    onPressed: widget.onComplete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onPineMuted,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(AppStrings.t('skip_now')),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                page.eyebrow,
                style: AppTextStyles.eyebrow(color: AppColors.sage300),
              ),
              const SizedBox(height: 8),
              Text(
                page.title,
                style: AppTextStyles.display(32, color: AppColors.onPine, height: 1.12),
              ),
              const SizedBox(height: 12),
              Text(
                page.body,
                style: AppTextStyles.body(14.5, color: AppColors.onPineSoft),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Row(
                    children: List.generate(
                      _pages.length,
                      (i) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        width: i == _step ? 20 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _step
                              ? AppColors.sage400
                              : AppColors.onPine.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.t('step_of', {'step': _step + 1, 'total': _pages.length}),
                    style: AppTextStyles.body(
                      12.5,
                      color: AppColors.onPineMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (_step > 0)
                    TextButton.icon(
                      onPressed: () => setState(() => _step -= 1),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.onPineSoft,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(AppStrings.t('back')),
                    ),
                  if (_step < _pages.length - 1)
                    FilledButton.icon(
                      onPressed: () => setState(() => _step += 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sage400,
                        foregroundColor: AppColors.pine950,
                        minimumSize: const Size(48, 48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: Text(AppStrings.t('next_step')),
                    )
                  else
                    FilledButton.icon(
                      onPressed: () {
                        widget.onComplete();
                        widget.onStartFirstQuestion();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sage400,
                        foregroundColor: AppColors.pine950,
                        minimumSize: const Size(48, 48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(AppStrings.t('start_question_1')),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppConfig.subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(12.5, color: AppColors.onPineMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
