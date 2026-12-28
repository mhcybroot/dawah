import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

import '../config/app_config.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Displays all 6,236 Quran ayat as stars in a calm night sky.
/// Bright ivory = published/read, soft sage = published/unread, dim = upcoming.
/// Respects reduced-motion (`MediaQuery.disableAnimationsOf(context)`).
class GalaxyProgressScreen extends StatefulWidget {
  const GalaxyProgressScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GalaxyProgressScreen> createState() => _GalaxyProgressScreenState();
}

class _GalaxyProgressScreenState extends State<GalaxyProgressScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  String? _selectedLegendKey;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final publishedCount = widget.controller.publishedCount;
    final readCount = widget.controller.readCount;
    final loadingCounts = widget.controller.isLoading && widget.controller.entries.isEmpty;
    final remainingCount =
        (AppConfig.totalQuranAyat - publishedCount).clamp(0, AppConfig.totalQuranAyat);

    final legendInfo = switch (_selectedLegendKey) {
      'read' =>
        'Bright stars are ayat you have read. You have read $readCount so far.',
      'published' =>
        'Bright stars are ayat ready to read now. $publishedCount of 6,236 ayat are ready.',
      'dim' =>
        'Small dim stars are ayat coming later. $remainingCount ayat are still to come, one each day.',
      _ =>
        'Tap a button below. It will tell you what the stars mean.',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.t('all_6236')),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.pine950,
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: ContentContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Our long journey',
                      style: AppTextStyles.eyebrow(color: AppColors.sage300),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Every ayat is one star',
                      style: AppTextStyles.display(32, color: AppColors.onPine),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The Quran has 6,236 ayat. One new ayat comes each day. When it is ready, its star lights up.',
                      style: AppTextStyles.body(14.5, color: AppColors.onPineSoft),
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Container(
                        height: 320,
                        decoration: BoxDecoration(
                          color: const Color(0xFF041A12),
                          border: Border.all(color: AppColors.onPineBorder),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Semantics(
                          label:
                              loadingCounts ? 'Star picture loading. ' : 'Star picture. $publishedCount ayat are ready to read. '
                              'You have read $readCount. $remainingCount ayat are coming later.',
                          child: AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _GalaxyPainter(
                                totalStars: AppConfig.totalQuranAyat,
                                publishedCount: publishedCount,
                                readCount: readCount,
                                pulse: reduceMotion ? 0.5 : _pulseCtrl.value,
                              ),
                              size: Size.infinite,
                            );
                          },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Interactive Tap Legend
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _LegendChip(
                          color: AppColors.sage300,
                          label: loadingCounts ? 'You read' : 'You read ($readCount)',
                          selected: _selectedLegendKey == 'read',
                          onTap: () => setState(() {
                            _selectedLegendKey =
                                _selectedLegendKey == 'read' ? null : 'read';
                          }),
                        ),
                        _LegendChip(
                          color: AppColors.sage500,
                          label: loadingCounts ? 'Ready to read' : 'Ready to read ($publishedCount)',
                          selected: _selectedLegendKey == 'published',
                          onTap: () => setState(() {
                            _selectedLegendKey =
                                _selectedLegendKey == 'published'
                                    ? null
                                    : 'published';
                          }),
                        ),
                        _LegendChip(
                          color: AppColors.onPine.withValues(alpha: 0.28),
                          label: 'Coming later ($remainingCount)',
                          selected: _selectedLegendKey == 'dim',
                          onTap: () => setState(() {
                            _selectedLegendKey =
                                _selectedLegendKey == 'dim' ? null : 'dim';
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pine900,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: AppColors.onPineBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.sage300,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              legendInfo,
                              style: AppTextStyles.body(
                                13.5,
                                color: AppColors.onPineSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: AppColors.pine900,
      selectedColor: AppColors.pine800,
      side: BorderSide(
        color: selected ? AppColors.sage300 : AppColors.onPineBorder,
      ),
      avatar: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      label: Text(
        label,
        style: AppTextStyles.body(
          13,
          color: selected ? AppColors.sage300 : AppColors.onPineSoft,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GalaxyPainter extends CustomPainter {
  _GalaxyPainter({
    required this.totalStars,
    required this.publishedCount,
    required this.readCount,
    required this.pulse,
  });

  final int totalStars;
  final int publishedCount;
  final int readCount;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final dimPaint = Paint()..color = AppColors.onPine.withValues(alpha: 0.16);
    final publishedPaint = Paint()..color = AppColors.sage500;
    final readPaint = Paint()
      ..color = AppColors.sage300.withValues(alpha: 0.8 + 0.2 * pulse);
    final glowPaint = Paint()
      ..color = AppColors.sage300.withValues(alpha: 0.25 + 0.15 * pulse);

    // Deterministic spiral-galaxy distribution for all 6,236 stars.
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = math.min(size.width, size.height) * 0.46;
    const goldenAngle = 2.399963229728653;

    for (var i = 0; i < totalStars; i++) {
      final t = (i + 1) / totalStars;
      final r = math.sqrt(t) * maxR;
      final angle = i * goldenAngle;
      final x = cx + r * math.cos(angle) * (size.width / size.height).clamp(1.0, 1.8);
      final y = cy + r * math.sin(angle);

      if (x < 4 || x > size.width - 4 || y < 4 || y > size.height - 4) {
        continue;
      }

      if (i < readCount) {
        canvas.drawCircle(Offset(x, y), 5.5, glowPaint);
        canvas.drawCircle(Offset(x, y), 2.8, readPaint);
      } else if (i < publishedCount) {
        canvas.drawCircle(Offset(x, y), 4.5, glowPaint);
        canvas.drawCircle(Offset(x, y), 2.4, publishedPaint);
      } else {
        canvas.drawCircle(Offset(x, y), 0.9, dimPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GalaxyPainter oldDelegate) {
    return oldDelegate.publishedCount != publishedCount ||
        oldDelegate.readCount != readCount ||
        oldDelegate.pulse != pulse;
  }
}
