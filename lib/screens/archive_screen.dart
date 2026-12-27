import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../data/curated_guides.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ayat_card.dart';
import '../widgets/common_widgets.dart';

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
  String _selectedTopic = 'all';
  String? _selectedCollection;
  bool _onlyBookmarked = false;
  bool _timelineView = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedTopic = 'all';
      _selectedCollection = null;
      _onlyBookmarked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = controller.entries.where((entry) {
      if (_onlyBookmarked && !controller.bookmarkedSlugs.contains(entry.slug)) {
        return false;
      }
      if (_selectedCollection != null) {
        final colSlugs = controller.bookmarkCollections[_selectedCollection!] ?? const [];
        if (!colSlugs.contains(entry.slug)) return false;
      }
      if (_selectedTopic != 'all' &&
          !entry.topics
              .map((t) => t.toLowerCase())
              .contains(_selectedTopic.toLowerCase())) {
        return false;
      }
      if (query.isNotEmpty && !entry.searchText.contains(query)) {
        return false;
      }
      return true;
    }).toList();

    final hasActiveFilters = query.isNotEmpty ||
        _selectedTopic != 'all' ||
        _onlyBookmarked ||
        _selectedCollection != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header band
          Container(
            padding: const EdgeInsets.symmetric(vertical: 42),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.navy950, AppColors.navy900],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0x33E0B366)),
              ),
            ),
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARCHIVE',
                    style: AppTextStyles.eyebrow(color: AppColors.gold300),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Every ayat, one step at a time',
                    style: AppTextStyles.display(
                      38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(
                      'Search by surah, ayat number, topic, or keyword. Entries are ordered by publication order during the ${AppConfig.openingPostsCount} thematic opening posts, followed by revelation order starting at ${AppConfig.firstRevelationRef}.',
                      style: AppTextStyles.body(
                        15,
                        color: AppColors.onNavySoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Controls & list
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 34),
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText:
                                'Search surah, ayat number, topic, or keyword',
                            hintText: 'Try: 52:35, At-Tur, worship, creator...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.inkMuted,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? TextButton.icon(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close_rounded, size: 16),
                                    label: const Text('Clear'),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'FILTER BY TOPIC',
                          style: AppTextStyles.body(
                            11,
                            color: AppColors.inkMuted,
                            weight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _TopicChip(
                              label: 'All topics',
                              selected: _selectedTopic == 'all' &&
                                  !_onlyBookmarked,
                              onTap: () => setState(() {
                                _selectedTopic = 'all';
                                _onlyBookmarked = false;
                              }),
                            ),
                            _TopicChip(
                              label: 'Saved (${controller.bookmarkCount})',
                              icon: Icons.bookmark_outline_rounded,
                              selected: _onlyBookmarked,
                              onTap: () => setState(() {
                                _onlyBookmarked = !_onlyBookmarked;
                              }),
                            ),
                            ...controller.topics.map(
                              (topic) => _TopicChip(
                                label: topic,
                                selected: _selectedTopic == topic,
                                onTap: () => setState(() {
                                  _selectedTopic =
                                      _selectedTopic == topic ? 'all' : topic;
                                }),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.bookmarkCollections.keys.map((col) {
                            final count =
                                (controller.bookmarkCollections[col] ?? const []).length;
                            return _TopicChip(
                              label: '$col ($count)',
                              icon: Icons.folder_outlined,
                              selected: _selectedCollection == col,
                              onTap: () => setState(() {
                                _selectedCollection =
                                    _selectedCollection == col ? null : col;
                              }),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Surah Introductions expandable panel
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    collapsedBackgroundColor: AppColors.surface,
                    backgroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    title: Text(
                      'Surah Introductions (${CuratedGuides.surahIntros.length} surahs)',
                      style: AppTextStyles.body(
                        14,
                        color: AppColors.navy900,
                        weight: FontWeight.w600,
                      ),
                    ),
                    children: CuratedGuides.surahIntros
                        .map(
                          (s) => ListTile(
                            title: Text(
                              'Surah ${s.surahNumber}: ${s.name} (${s.arabicName}) — "${s.meaning}"',
                              style: AppTextStyles.body(
                                14,
                                color: AppColors.navy900,
                                weight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4, bottom: 8),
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
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.paperWarm,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Note: 51:56 and 52:35 are thematic opening entries, so no exact individual-ayat revelation rank is assigned to them yet. Progress currently shows ${controller.seededOrLiveCount} of ${AppConfig.totalQuranAyat} ayat.',
                      style: AppTextStyles.body(
                        13,
                        color: AppColors.inkSoft,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Showing ${filtered.length} of ${controller.entries.length} ${controller.entries.length == 1 ? 'entry' : 'entries'}',
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.inkMuted,
                          weight: FontWeight.w500,
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (hasActiveFilters)
                            TextButton(
                              onPressed: _clearFilters,
                              child: const Text('Reset filters'),
                            ),
                          if (MediaQuery.textScalerOf(context).scale(1) >
                              1.3) ...[
                            ChoiceChip(
                              label: const Text('Cards'),
                              selected: !_timelineView,
                              onSelected: (_) =>
                                  setState(() => _timelineView = false),
                            ),
                            ChoiceChip(
                              label: const Text('Timeline'),
                              selected: _timelineView,
                              onSelected: (_) =>
                                  setState(() => _timelineView = true),
                            ),
                          ] else
                            SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                icon: Icon(Icons.grid_view_rounded, size: 16),
                                label: Text('Cards'),
                              ),
                              ButtonSegment(
                                value: true,
                                icon: Icon(Icons.timeline_rounded, size: 16),
                                label: Text('Timeline'),
                              ),
                            ],
                            selected: {_timelineView},
                            onSelectionChanged: (sel) =>
                                setState(() => _timelineView = sel.first),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (controller.isLoading && controller.entries.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const CircularProgressIndicator(
                            color: AppColors.gold600,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Loading ayat, please wait',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              15,
                              color: AppColors.inkSoft,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.borderStrong,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _onlyBookmarked
                                ? Icons.bookmark_border_rounded
                                : Icons.search_off_rounded,
                            size: 40,
                            color: AppColors.gold600,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _onlyBookmarked
                                ? 'No saved ayat yet'
                                : _selectedCollection != null
                                    ? 'This list is empty'
                                    : 'Nothing found',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.display(
                              26,
                              color: AppColors.navy900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _onlyBookmarked
                                ? 'Tap Save for later on any ayat. It will wait for you here.'
                                : _selectedCollection != null
                                    ? 'Save an ayat into this list. It will show here.'
                                    : query.isNotEmpty
                                        ? 'No ayat matches "${_searchController.text.trim()}". Check the spelling, or try a surah name or number like 52:35.'
                                        : 'No ayat under this topic yet. New ayat arrive one day at a time.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              14.5,
                              color: AppColors.inkMuted,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: const Text('Show all ayat'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(180, 48),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_timelineView)
                    Column(
                      children: [
                        ...filtered.map(
                          (entry) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: InkWell(
                              onTap: () => widget.onOpenAyat(entry),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    margin: const EdgeInsets.only(right: 14),
                                    decoration: const BoxDecoration(
                                      color: AppColors.gold500,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${entry.displayOrderLabel} · ${entry.reference} · ${entry.publishedDate}',
                                          style: AppTextStyles.body(
                                            12,
                                            color: AppColors.inkMuted,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          entry.step1Question.headline,
                                          style: AppTextStyles.display(
                                            22,
                                            color: AppColors.navy900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.paperWarm,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: AppColors.gold600,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Next milestone: Chronological revelation order begins at ${AppConfig.firstRevelationRef} after the ${AppConfig.openingPostsCount} thematic opening posts.',
                                  style: AppTextStyles.body(
                                    13.5,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...CuratedGuides.earlyRevelationSequence.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.navy900,
                                  child: Text(
                                    '${item.order}',
                                    style: AppTextStyles.body(
                                      13,
                                      color: AppColors.gold300,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.name} · ${item.surahRef} · ${item.period}',
                                        style: AppTextStyles.body(
                                          14,
                                          color: AppColors.navy900,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.note,
                                        style: AppTextStyles.body(
                                          13,
                                          color: AppColors.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const StatusBadge(
                                  label: 'Research pending',
                                  tone: BadgeTone.pending,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 700 ? 2 : 1;
                        final spacing = 18.0;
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

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: selected ? AppColors.gold300 : AppColors.inkSoft,
            ),
            const SizedBox(width: 5),
          ],
          Flexible(child: Text(label)),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.navy900,
      backgroundColor: AppColors.paper,
      side: BorderSide(
        color: selected ? AppColors.navy900 : AppColors.borderStrong,
      ),
      labelStyle: AppTextStyles.body(
        13,
        color: selected ? AppColors.gold300 : AppColors.inkSoft,
        weight: selected ? FontWeight.w600 : FontWeight.w500,
        height: 1.2,
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }
}
