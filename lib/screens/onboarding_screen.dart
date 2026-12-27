import 'package:flutter/material.dart';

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
      eyebrow: 'WELCOME',
      title: 'For curious minds.\nNo pressure.',
      body:
          'You do not need to be Muslim—or know any Arabic—to explore here. Take one question at a time, read quietly, and leave whenever you wish.',
    ),
    (
      eyebrow: 'HOW EACH AYAT WORKS',
      title: 'Seven calm steps,\nfive real sources.',
      body:
          'Every verse is presented in 7 steps: a human question, the Arabic & simple English, historical context, 5 respected tafsirs with real citations, where they agree or differ, practical lessons, and one closing question.',
    ),
    (
      eyebrow: 'THE 17-YEAR JOURNEY',
      title: 'From 7 big questions\nto all 6,236 ayat.',
      body:
          'We begin with 7 thematic opening questions—starting with "Why are we here?" (51:56)—before walking through the Quran in revelation order from Al-Alaq 96:1.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final page = _pages[_step];
    return Dialog(
      backgroundColor: AppColors.navy950,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.onNavyBorder),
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
                  TextButton(
                    onPressed: widget.onComplete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onNavyMuted,
                    ),
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                page.eyebrow,
                style: AppTextStyles.eyebrow(color: AppColors.gold300),
              ),
              const SizedBox(height: 8),
              Text(
                page.title,
                style: AppTextStyles.display(32, color: Colors.white, height: 1.12),
              ),
              const SizedBox(height: 12),
              Text(
                page.body,
                style: AppTextStyles.body(14.5, color: AppColors.onNavySoft),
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
                              ? AppColors.gold400
                              : Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_step < _pages.length - 1)
                    FilledButton(
                      onPressed: () => setState(() => _step += 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold400,
                        foregroundColor: AppColors.navy950,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Next'),
                    )
                  else
                    FilledButton(
                      onPressed: () {
                        widget.onComplete();
                        widget.onStartFirstQuestion();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold400,
                        foregroundColor: AppColors.navy950,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Start Question #1'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppConfig.subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(12.5, color: AppColors.onNavyMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
