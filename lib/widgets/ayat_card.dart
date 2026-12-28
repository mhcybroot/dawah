import 'package:flutter/material.dart';

import '../models/ayat_entry.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class AyatCard extends StatelessWidget {
  const AyatCard({
    super.key,
    required this.entry,
    required this.onOpen,
    required this.isBookmarked,
    required this.isRead,
    required this.onToggleBookmark,
  });

  final AyatEntry entry;
  final VoidCallback onOpen;
  final bool isBookmarked;
  final bool isRead;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: Semantics(
        button: true,
        explicitChildNodes: true,
        label:
            'Read ${entry.surahName} ${entry.shortRef} in 7 easy steps. '
            '${entry.step1Question.headline}',
        child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D06231A),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          entry.displayOrderLabel.toUpperCase(),
                          style: AppTextStyles.body(
                            11,
                            color: AppColors.inkMuted,
                            weight: FontWeight.w600,
                            letterSpacing: 0.9,
                            height: 1.2,
                          ),
                        ),
                        StatusBadge(
                          label: entry.isPublished
                              ? 'Ready to read'
                              : entry.isApprovedDraft
                                  ? 'Coming 28 Dec'
                                  : 'Not ready yet',
                          tone: entry.isPublished
                              ? BadgeTone.verified
                              : BadgeTone.draft,
                        ),
                        if (isRead)
                          const StatusBadge(
                            label: 'You read this',
                            tone: BadgeTone.accent,
                          ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: isBookmarked ? 'Saved for later' : 'Save for later',
                    child: TextButton.icon(
                    onPressed: onToggleBookmark,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: const Size(44, 36),
                    ),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked
                          ? AppColors.sage600
                          : AppColors.inkMuted,
                      size: 19,
                    ),
                    label: Text(
                      isBookmarked ? 'Saved' : 'Save',
                      style: AppTextStyles.body(
                        12.5,
                        color: isBookmarked
                            ? AppColors.sage700
                            : AppColors.inkMuted,
                        weight: FontWeight.w600,
                      ),
                    ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.step1Question.headline,
                style: AppTextStyles.display(
                  24,
                  color: AppColors.pine900,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  entry.step2Ayat.arabic,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabic(
                    22,
                    color: AppColors.pine950,
                    height: 1.9,
                  ),
                ),
              ),
              const Divider(height: 22, color: AppColors.border),
              Text(
                '“${entry.step2Ayat.translation}”',
                style: AppTextStyles.body(
                  14.5,
                  color: AppColors.inkSoft,
                  style: FontStyle.italic,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${entry.surahName} ${entry.shortRef} · ${entry.topic}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        12.5,
                        color: AppColors.inkMuted,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                        'Read in 7 easy steps',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(
                          13,
                          color: AppColors.pine800,
                          weight: FontWeight.w600,
                        ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.sage600,
                      ),
                    ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
