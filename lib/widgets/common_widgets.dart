import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/link_helper.dart';
import '../theme/app_theme.dart';

/// Minimalist geometric dawn-horizon emblem (no depiction of any person, prophet, or God).
class DawnLogoMark extends StatelessWidget {
  const DawnLogoMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _DawnLogoPainter(),
      ),
    );
  }
}

class _DawnLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()..color = AppColors.navy900;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(w * 0.24),
      ),
      bgPaint,
    );

    final borderPaint = Paint()
      ..color = AppColors.gold400.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, w - 2, h - 2),
        Radius.circular(w * 0.23),
      ),
      borderPaint,
    );

    final horizonPaint = Paint()
      ..color = AppColors.gold400.withValues(alpha: 0.65)
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.2, h * 0.72),
      Offset(w * 0.8, h * 0.72),
      horizonPaint,
    );

    final arcPaint = Paint()
      ..color = AppColors.gold300
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.72),
        width: w * 0.44,
        height: h * 0.44,
      ),
      3.14159265,
      3.14159265,
      false,
      arcPaint,
    );

    final starPath = Path()
      ..moveTo(w * 0.5, h * 0.22)
      ..lineTo(w * 0.538, h * 0.315)
      ..lineTo(w * 0.635, h * 0.35)
      ..lineTo(w * 0.538, h * 0.385)
      ..lineTo(w * 0.5, h * 0.48)
      ..lineTo(w * 0.462, h * 0.385)
      ..lineTo(w * 0.365, h * 0.35)
      ..lineTo(w * 0.462, h * 0.315)
      ..close();
    canvas.drawPath(starPath, Paint()..color = AppColors.gold300);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
  });

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.verified => (AppColors.verifiedBg, AppColors.verifiedInk),
      BadgeTone.pending => (AppColors.pendingBg, AppColors.pendingInk),
      BadgeTone.draft => (AppColors.draftBg, AppColors.draftInk),
      BadgeTone.gold => (AppColors.goldTint, AppColors.gold700),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.body(
          11.5,
          color: fg,
          weight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

enum BadgeTone { verified, pending, draft, gold }

class ContentContainer extends StatelessWidget {
  const ContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 1120,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class StepSectionHeading extends StatelessWidget {
  const StepSectionHeading({
    super.key,
    required this.number,
    required this.title,
  });

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // No fixed width, so the step number is never cut off
        // at the biggest reading size.
        Text(
          '0$number',
          style: AppTextStyles.display(
            26,
            color: AppColors.adaptiveGold(context),
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.display(
              36,
              color: AppColors.adaptiveHeading(context),
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/// Strict project footer: email + Facebook link ONLY.
/// No phone, address, location, or opening hours anywhere.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.navy950,
        border: Border(
          top: BorderSide(color: Color(0x38E0B366)),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 10,
        children: [
          _FooterLink(
            label: AppConfig.contactEmail,
            icon: Icons.mail_outline_rounded,
            onTap: () => openExternalUrl(
              context,
              'mailto:${AppConfig.contactEmail}',
            ),
          ),
          _FooterLink(
            label: 'Facebook: ${AppConfig.facebookHandle}',
            icon: Icons.open_in_new_rounded,
            onTap: () => openExternalUrl(context, AppConfig.facebookUrl),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.gold300),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
              label,
              style: AppTextStyles.body(
                14,
                color: AppColors.gold300,
                weight: FontWeight.w500,
                height: 1.3,
              ).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: const Color(0x55F2D599),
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
