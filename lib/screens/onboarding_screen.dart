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

  static const _pages = [
    (
      eyebrow: AppStrings.t('welcome'),
      title: 'For curious minds.\nNo pressure.',
      body:
          'You do not need to be Muslim. You do not need to know Arabic. Read one question at a time, in simple English. You can close this and come back any time.',
    ),
    (
      eyebrow: 'How each ayat works',
      title: 'Seven easy steps,\nfive real sources.',
      body:
          'An ayat is one verse of the Quran. A tafsir is an explanation of that verse. Each ayat page shows: 1) a question, 2) the verse in Arabic and simple English, 3) its background, 4) five explanations with sources, 5) where they agree or differ, 6) lessons for daily life, and 7) one question to think about.',
    ),
    (
      eyebrow: 'The 17-year journey',
      title: 'From 7 big questions\nto all 6,236 ayat.',
      body:
          'First, we ask 7 big questions. The first is "Why are we here?" (Quran 51:56). Then we read every ayat, one each day, in the order the verses were first revealed, starting with Al-Alaq 96:1. No ayat is skipped.',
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
