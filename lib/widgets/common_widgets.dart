import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_strings.dart';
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
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * 0.24)),
      Paint()..color = AppColors.pine900,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, w - 2, h - 2),
        Radius.circular(w * 0.23),
      ),
      Paint()
        ..color = AppColors.sage400.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );
    // A real drawn arch with the sun rising inside it, over one horizon.
    final arch = Path()
      ..moveTo(w * 0.28, h * 0.78)
      ..lineTo(w * 0.28, h * 0.46)
      ..arcToPoint(Offset(w * 0.72, h * 0.46),
          radius: Radius.circular(w * 0.22))
      ..lineTo(w * 0.72, h * 0.78);
    canvas.drawPath(
      arch,
      Paint()
        ..color = AppColors.sage300
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.3,
        height: h * 0.3,
      ),
      3.14159265,
      3.14159265,
      true,
      Paint()..color = AppColors.sage300,
    );
    canvas.drawLine(
      Offset(w * 0.18, h * 0.78),
      Offset(w * 0.82, h * 0.78),
      Paint()
        ..color = AppColors.sage400
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Large drawn dawn motif: a tall arch, a rising sun with short rays and
/// two horizon lines. Pure vector, so it stays sharp at every size and
/// never looks like a stock photo. No person is depicted.
class DawnArchMotif extends StatelessWidget {
  const DawnArchMotif({super.key, this.height = 190});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(height * 0.95, height),
        painter: _DawnArchPainter(),
      ),
    );
  }
}

class _DawnArchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.86;
    final archPaint = Paint()
      ..color = AppColors.sage300.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final inset in [0.0, 14.0, 28.0]) {
      final left = w * 0.14 + inset;
      final right = w * 0.86 - inset;
      final top = h * 0.06 + inset * 0.7;
      final arch = Path()
        ..moveTo(left, horizonY)
        ..lineTo(left, top + (right - left) / 2)
        ..arcToPoint(
          Offset(right, top + (right - left) / 2),
          radius: Radius.circular((right - left) / 2),
        )
        ..lineTo(right, horizonY);
      canvas.drawPath(
        arch,
        Paint()
          ..color = AppColors.sage300
              .withValues(alpha: inset == 0 ? 0.9 : 0.38)
          ..style = PaintingStyle.stroke
          ..strokeWidth = inset == 0 ? 2.2 : 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
    final inner = Path()
      ..moveTo(w * 0.14, horizonY)
      ..lineTo(w * 0.14, h * 0.34)
      ..arcToPoint(Offset(w * 0.86, h * 0.34), radius: Radius.circular(w * 0.36))
      ..lineTo(w * 0.86, horizonY)
      ..close();
    // Layered dawn sky inside the arch: deep green at the top melting
    // into a warm ivory glow at the horizon, clipped to the arch shape.
    canvas.save();
    canvas.clipPath(inner);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF06231A), Color(0xFF0B2E23), Color(0xFF2A6347), Color(0xFFC9D8B8)],
          stops: [0.0, 0.55, 0.85, 1.0],
        ).createShader(Offset.zero & size),
    );
    // Eight-point star lattice, faint, like carved geometric screens.
    final lattice = Paint()
      ..color = AppColors.sage300.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 4; col++) {
        final c = Offset(w * (0.30 + col * 0.135), h * (0.16 + row * 0.13));
        final r = w * 0.045;
        for (final rot in [0.0, math.pi / 4]) {
          final star = Path();
          for (var i = 0; i < 4; i++) {
            final a = rot + i * math.pi / 2;
            final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
            i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
          }
          star.close();
          canvas.drawPath(star, lattice);
        }
      }
    }
    // Two soft hill silhouettes so the sun rises behind land, not a line.
    for (final (lift, alpha) in [(0.05, 0.35), (0.015, 0.55)]) {
      final hill = Path()
        ..moveTo(0, horizonY)
        ..quadraticBezierTo(w * 0.3, horizonY - h * lift, w * 0.55, horizonY - h * lift * 0.4)
        ..quadraticBezierTo(w * 0.8, horizonY - h * lift * 1.2, w, horizonY)
        ..close();
      canvas.drawPath(hill, Paint()..color = AppColors.pine950.withValues(alpha: alpha));
    }
    canvas.restore();
    canvas.drawLine(Offset(w * 0.04, horizonY), Offset(w * 0.96, horizonY), Paint()..color = AppColors.sage300.withValues(alpha: 0.55)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
    for (final o in [Offset(w*0.30,h*0.20),Offset(w*0.50,h*0.12),Offset(w*0.70,h*0.20),Offset(w*0.40,h*0.30),Offset(w*0.60,h*0.30)]) {
      canvas.drawCircle(o, 2.4, Paint()..color = AppColors.sage300.withValues(alpha: 0.8));
    }
    // Sun: a filled half disc sitting on the horizon, with short rays.
    final sunCenter = Offset(w * 0.5, horizonY);
    final sunR = w * 0.17;
    canvas.drawArc(
      Rect.fromCircle(center: sunCenter, radius: sunR),
      3.14159265,
      3.14159265,
      true,
      Paint()..color = AppColors.sage300,
    );
    canvas.drawCircle(sunCenter, sunR * 1.45, Paint()..color = AppColors.sage300.withValues(alpha: 0.16));
    canvas.drawLine(
      Offset(w * 0.04, horizonY),
      Offset(w * 0.96, horizonY),
      archPaint,
    );
    canvas.drawLine(
      Offset(w * 0.18, h * 0.94),
      Offset(w * 0.82, h * 0.94),
      Paint()
        ..color = AppColors.sage400.withValues(alpha: 0.55)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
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
    final fg = switch (tone) {
      BadgeTone.verified => AppColors.verifiedInk,
      BadgeTone.pending => AppColors.pendingInk,
      BadgeTone.draft => AppColors.draftInk,
      BadgeTone.accent => AppColors.adaptiveAccent(context),
    };
    return Text('●  $label', style: AppTextStyles.body(13, color: fg, weight: FontWeight.w700, height: 1.3));
  }
}

enum BadgeTone { verified, pending, draft, accent }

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
            22,
            color: AppColors.adaptiveAccent(context),
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.display(
              30,
              color: AppColors.adaptiveHeading(context),
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/// Premium footer. Email and Facebook only, no phone, address, location
/// or opening hours anywhere. The editor entry is one small quiet link
/// here, never in the public top navigation.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.pine950,
        border: Border(top: BorderSide(color: Color(0x38A9CBB4))),
      ),
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 26),
      child: ContentContainer(
        maxWidth: 960,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            const DawnLogoMark(size: 40),
            const SizedBox(height: 14),
            Text(
              AppStrings.t('hero_title'),
              textAlign: TextAlign.center,
              style: AppTextStyles.display(
                27,
                color: AppColors.onPine,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              AppStrings.t('one_question'),
              textAlign: TextAlign.center,
              style: AppTextStyles.body(14, color: AppColors.onPineSoft),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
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
                  onTap: () =>
                      openExternalUrl(context, AppConfig.facebookUrl),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(color: Color(0x26CDE3D2), height: 1),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  AppStrings.t('footer_line'),
                  style: AppTextStyles.body(
                    12.5,
                    color: AppColors.onPineMuted,
                  ),
                ),
                if (kIsWeb)
                  Semantics(
                    button: true,
                    label: AppStrings.t('admin_sign_in'),
                    child: InkWell(
                      onTap: () {
                        if (ModalRoute.of(context)?.settings.name !=
                            '/admin') {
                          Navigator.of(context).pushNamed('/admin');
                        }
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: Text(
                          AppStrings.t('nav_admin'),
                          style: AppTextStyles.body(
                            12,
                            color: AppColors.onPineMuted,
                            height: 1.3,
                          ).copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0x55CDE3D2),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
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
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.sage300),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.body(
                    13.5,
                    color: AppColors.sage300,
                    weight: FontWeight.w500,
                    height: 1.3,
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

/// Entry photo, bundled asset or remote URL, with a calm deep green
/// placeholder while it loads and nothing broken if it fails.
class EntryPhoto extends StatelessWidget {
  const EntryPhoto({
    super.key,
    required this.photo,
    required this.alt,
    this.aspectRatio = 1,
    this.borderRadius = 12,
    this.maxWidth = 380,
    this.alignment = Alignment.center,
  });

  final String photo;
  final String alt;
  final double aspectRatio;
  final double borderRadius;
  final double maxWidth;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final trimmed = photo.trim();
    final placeholder = ColoredBox(
      color: AppColors.pine900,
      child: Center(
        child: Icon(
          Icons.wb_twilight_rounded,
          color: AppColors.sage300,
          size: 34,
        ),
      ),
    );
    final image = trimmed.startsWith('assets/')
        ? Image.asset(
            trimmed,
            // Decode near display size, not full post size.
            // A 633 KB square post photo shown at 180 to 380
            // wide should not decode at full resolution.
            cacheWidth: (maxWidth * 2).round(),
            fit: BoxFit.contain,
            semanticLabel: alt.isEmpty ? null : alt,
            errorBuilder: (_, _, _) => placeholder,
          )
        : Image.network(
            trimmed,
            cacheWidth: (maxWidth * 2).round(),
            fit: BoxFit.contain,
            semanticLabel: alt.isEmpty ? null : alt,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : placeholder,
            errorBuilder: (_, _, _) => placeholder,
          );
    return Semantics(
      image: true,
      label: alt.isEmpty ? null : alt,
      // Square frame for square post photos. A 16:9 frame left
      // green side bars and made the photo look pasted in. The
      // frame is capped and centred so a square photo never
      // towers over the words under it, and contain still keeps
      // every baked-in word visible, never cropped.
      child: Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: ColoredBox(color: AppColors.pine950, child: image),
            ),
          ),
        ),
      ),
    );
  }
}
