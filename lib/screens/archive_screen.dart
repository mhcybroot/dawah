import 'package:flutter/material.dart';

import '../data/curated_guides.dart';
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
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARCHIVE',
                    style: AppTextStyles.eyebrow(color: AppColors.sage300),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Every ayat, one step at a time',
                    style: AppTextStyles.display(
                      40,
                      color: AppColors.onPine,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Search by surah, number or word, then read in '
                    '7 calm steps.',
                    style:
                        AppTextStyles.body(15, color: AppColors.onPineSoft),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: ContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Search',
                      hintText: 'Try: 52:35, At-Tur, worship, creator',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.inkMuted,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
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
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('All ayat'),
                        selected: !_onlySaved,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _onlySaved = false),
                      ),
                      ChoiceChip(
                        label: Text('Saved (${controller.bookmarkCount})'),
                        avatar: const Icon(
                          Icons.bookmark_outline_rounded,
                          size: 16,
                        ),
                        selected: _onlySaved,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _onlySaved = true),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        filtered.length == 1
                            ? '1 ayat'
                            : '${filtered.length} ayat',
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.inkMuted,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.isLoading && controller.entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(36),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: AppColors.sage600),
                          SizedBox(height: 16),
                          Text('Loading ayat, please wait'),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _onlySaved
                                ? Icons.bookmark_border_rounded
                                : Icons.search_off_rounded,
                            size: 40,
                            color: AppColors.sage600,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _onlySaved
                                ? 'No saved ayat yet'
                                : 'Nothing found',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.display(
                              26,
                              color: AppColors.pine900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _onlySaved
                                ? 'Tap Save on any ayat. It will wait for '
                                    'you here.'
                                : 'No ayat matches your search yet. Try a '
                                    'surah name or a number like 52:35.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              14.5,
                              color: AppColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 18),
                          OutlinedButton.icon(
                            onPressed: _showAll,
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: const Text('Show all ayat'),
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
                        final cols = constraints.maxWidth >= 700 ? 2 : 1;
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
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 18),
                    collapsedBackgroundColor: AppColors.surface,
                    backgroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    leading: const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.sage600,
                    ),
                    title: Text(
                      'About each surah, in simple words',
                      style: AppTextStyles.body(
                        15,
                        color: AppColors.pine900,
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
                              'Surah ${s.surahNumber}: ${s.name} '
                              '(${s.arabicName}), "${s.meaning}"',
                              style: AppTextStyles.body(
                                14.5,
                                color: AppColors.pine900,
                                weight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${s.period}\n${s.summary}',
                                style: AppTextStyles.body(
                                  13.5,
                                  color: AppColors.inkSoft,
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
