import 'package:flutter/material.dart';

import '../data/curated_guides.dart';
import '../l10n/app_strings.dart';
import '../l10n/curated_strings.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ayat_card.dart';
import '../widgets/common_widgets.dart';

/// Simple archive: search, your saved ayat, and the list. Nothing else
/// stands between a curious reader and the next ayat.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({
    super.key,
    required this.controller,
    required this.onOpenAyat,
  });

  final AppController controller;
  final ValueChanged<AyatEntry> onOpenAyat;

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _onlySaved = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAll() {
    setState(() {
      _searchController.clear();
      _onlySaved = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = controller.entries.where((entry) {
      if (_onlySaved && !controller.bookmarkedSlugs.contains(entry.slug)) {
        return false;
      }
      return query.isEmpty || entry.searchText.contains(query);
    }).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 34),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.pine950, AppColors.pine900],
              ),
              border: Border(bottom: BorderSide(color: Color(0x33A9CBB4))),
            ),
            child: ContentContainer(
              maxWidth: 1040,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
Text(
                    AppStrings.t('archive_title'),
                    style: AppTextStyles.display(
                      40,
                      color: AppColors.onPine,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t('archive_sub'),
                    style:
                        AppTextStyles.body(15, color: AppColors.onPineSoft),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ContentContainer(
              maxWidth: 1040,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: AppStrings.t('search_ayat'),
                      hintText: '52:35, At-Tur, worship, creator',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.adaptiveInkMuted(context),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: AppStrings.t('clear_search'),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded, size: 19),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(value: false, label: Text(AppStrings.t('all_ayat'))),
                          ButtonSegment(value: true, label: Text(controller.isLoading && controller.entries.isEmpty ? AppStrings.t('saved') : '${AppStrings.t('saved')} (${controller.bookmarkCount})')),
                        ],
                        selected: {_onlySaved},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) => setState(() => _onlySaved = v.first),
                      ),
                      Text(
                        controller.isLoading && controller.entries.isEmpty ? AppStrings.t('loading_ayat_short') : filtered.length == 1 ? AppStrings.t('one_ayat_count') : AppStrings.t('ayat_count', {'count': filtered.length}),
                        style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.isLoading && controller.entries.isEmpty)
                    Semantics(
                      label: AppStrings.t('loading_ayat_short'),
                      child: Column(children: [
                        for (int i = 0; i < 2; i++) ...[
                          Container(height: 118, decoration: BoxDecoration(color: AppColors.adaptiveSurface(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.adaptiveBorder(context)))),
                          const SizedBox(height: 14),
                        ],
                        Text(AppStrings.t('loading_wait'), style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(context), weight: FontWeight.w600)),
                      ]),
                    )
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveSurface(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.adaptiveBorder(context)),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _onlySaved
                                ? Icons.bookmark_border_rounded
                                : Icons.search_off_rounded,
                            size: 40,
                            color: AppColors.adaptiveAccent(context),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _onlySaved
                                ? AppStrings.t('no_saved_ayat')
                                : AppStrings.t('nothing_found'),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.display(
                              26,
                              color: AppColors.adaptiveHeading(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _onlySaved
                                ? AppStrings.t('saved_empty_body')
                                : AppStrings.t('search_empty_body'),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              14.5,
                              color: AppColors.adaptiveInkMuted(context),
                            ),
                          ),
                          const SizedBox(height: 18),
                          OutlinedButton.icon(
                            onPressed: _showAll,
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: Text(AppStrings.t('show_all_ayat')),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(180, 48),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 760 ? 2 : 1;
                        const spacing = 18.0;
                        final itemWidth =
                            (constraints.maxWidth - spacing * (cols - 1)) /
                                cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: filtered
                              .map(
                                (entry) => SizedBox(
                                  width: itemWidth,
                                  child: AyatCard(
                                    entry: entry,
                                    isBookmarked: controller.bookmarkedSlugs
                                        .contains(entry.slug),
                                    isRead: controller.readSlugs
                                        .contains(entry.slug),
                                    onToggleBookmark: () =>
                                        controller.toggleBookmark(entry.slug),
                                    onOpen: () => widget.onOpenAyat(entry),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(color: AppColors.pine900, borderRadius: BorderRadius.circular(14)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(AppStrings.t('archive_how_title'), style: AppTextStyles.display(26, color: AppColors.onPine, weight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(AppStrings.t('archive_how_body'), style: AppTextStyles.body(15, color: AppColors.onPineSoft)),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 18),
                    collapsedBackgroundColor: AppColors.adaptiveSurface(context),
                    backgroundColor: AppColors.adaptiveSurface(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: AppColors.adaptiveBorder(context)),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: AppColors.adaptiveBorder(context)),
                    ),
                    leading: Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.adaptiveAccent(context),
                    ),
                    title: Text(
                      AppStrings.t('surah_about_heading'),
                      style: AppTextStyles.body(
                        15,
                        color: AppColors.adaptiveHeading(context),
                        weight: FontWeight.w600,
                      ),
                    ),
                    children: CuratedGuides.surahIntros
                        .map(
                          (s) => ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 6,
                            ),
                            title: Text(
                              '${AppStrings.t('surah_word')} ${s.surahNumber}: ${s.name} '
                              '(${s.arabicName}) · ${CuratedStrings.t('surah.${s.surahNumber}.meaning', s.meaning)}',
                              style: AppTextStyles.body(
                                14.5,
                                color: AppColors.adaptiveHeading(context),
                                weight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${CuratedStrings.t('surah.${s.surahNumber}.period', s.period)}\n${CuratedStrings.t('surah.${s.surahNumber}.summary', s.summary)}',
                                style: AppTextStyles.body(
                                  13.5,
                                  color: AppColors.adaptiveInkSoft(context),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}
