import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/curated_strings.dart';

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
      color: AppColors.adaptiveSurface(context),
      borderRadius: BorderRadius.circular(12),
      child: Semantics(
        button: true,
        explicitChildNodes: true,
        label:
            '${AppStrings.t('card_read_semantics', {'surah': entry.surahName, 'ref': entry.shortRef})} '
            '${CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline)}',
        child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.adaptiveBorder(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if ((entry.facebook.photo ?? '').trim().isNotEmpty) ...[
                EntryPhoto(
                  photo: entry.facebook.photo!,
                  alt: entry.facebook.photoAlt,
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          entry.localizedOrderLabel,
                          style: AppTextStyles.body(
                            12.5,
                            color: AppColors.adaptiveInkSoft(context),
                            weight: FontWeight.w600,
                            letterSpacing: 0.1,
                            height: 1.2,
                          ),
                        ),
                        if (isRead)
                          StatusBadge(
                            label: AppStrings.t('you_read_this'),
                            tone: BadgeTone.accent,
                          ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: isBookmarked ? AppStrings.t('saved_later') : AppStrings.t('save_later'),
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
                          ? AppColors.adaptiveAccent(context)
                          : AppColors.adaptiveInkMuted(context),
                      size: 19,
                    ),
                    label: Text(
                      isBookmarked ? AppStrings.t('saved') : AppStrings.t('save'),
                      style: AppTextStyles.body(
                        12.5,
                        color: isBookmarked
                            ? AppColors.adaptiveAccent(context)
                            : AppColors.adaptiveInkMuted(context),
                        weight: FontWeight.w600,
                      ),
                    ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                CuratedStrings.t('entry.${entry.slug}.headline', entry.step1Question.headline),
                style: AppTextStyles.display(
                  24,
                  color: AppColors.adaptiveHeading(context),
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
                    color: AppColors.adaptiveHeading(context),
                    height: 1.9,
                  ),
                ),
              ),
              Divider(height: 18, color: AppColors.adaptiveBorder(context)),
              Text(
                '“${AppStrings.ayatTranslation(entry.slug)?.text ?? entry.step2Ayat.translation}”',
                style: AppTextStyles.body(
                  14.5,
                  color: AppColors.adaptiveInkSoft(context),
                  style: FontStyle.italic,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    '${AppStrings.t('surah_word')} ${entry.surahName} ${entry.shortRef} · ${AppStrings.topicLabel(entry.topic)}',
                    style: AppTextStyles.body(
                      13.5,
                      color: AppColors.adaptiveInk(context),
                      weight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 3,
                    children: [
                      Text(
                        AppStrings.t('card_read_steps'),
                        style: AppTextStyles.body(
                          13,
                          color: AppColors.adaptiveHeading(context),
                          weight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.adaptiveAccent(context),
                      ),
                    ],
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
