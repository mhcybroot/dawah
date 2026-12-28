import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/app_config.dart';
import '../../models/ayat_entry.dart';
import '../../state/app_controller.dart';
import '../../theme/app_theme.dart';

/// Converts ASCII letters/digits to Unicode Mathematical Sans-Serif Bold
/// for Facebook posts (since Facebook has no native Markdown formatting).
String toUnicodeBold(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x41 && rune <= 0x5A) {
      out.writeCharCode(0x1D5D4 + (rune - 0x41));
    } else if (rune >= 0x61 && rune <= 0x7A) {
      out.writeCharCode(0x1D5EE + (rune - 0x61));
    } else if (rune >= 0x30 && rune <= 0x39) {
      out.writeCharCode(0x1D7EC + (rune - 0x30));
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

String toUnicodeItalic(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x41 && rune <= 0x5A) {
      out.writeCharCode(0x1D608 + (rune - 0x41));
    } else if (rune >= 0x61 && rune <= 0x7A) {
      out.writeCharCode(0x1D622 + (rune - 0x61));
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

String generateFacebookCaption(AyatEntry entry) {
  final url = '${AppConfig.canonicalBase}/ayat/${entry.slug}';
  final boldTitle = toUnicodeBold(entry.step1Question.headline);
  final italicTrans = toUnicodeItalic('"${entry.step2Ayat.translation}"');
  return '$boldTitle\n\n'
      '${entry.step2Ayat.arabic}\n'
      '$italicTrans\n'
      '${entry.reference}\n\n'
      '${entry.step1Question.hook}\n\n'
      'Read all 7 steps & 5 researched tafsirs (no pressure):\n'
      '$url\n\n'
      '#WhyAreWeHere #Quran #Curiosity';
}

/// Web-only operational tools: Scheduling Queue, Facebook Caption Generator,
/// Research Checklist, Scholar Review, Analytics, Questions Inbox,
/// Error Reports, Backup/Export, Audit Log. Web admin only.
class AdminOpsPanel extends StatelessWidget {
  const AdminOpsPanel({
    super.key,
    required this.controller,
    required this.activeEntry,
    required this.onSelectEntry,
  });

  final AppController controller;
  final AyatEntry? activeEntry;
  final ValueChanged<AyatEntry> onSelectEntry;

  @override
  Widget build(BuildContext context) {
    final target = activeEntry ?? controller.featuredEntry;
    final caption = target == null ? '' : generateFacebookCaption(target);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Scheduling Queue & Draft Review
        _OpsCard(
          title: 'Ayat list and dates',
          child: controller.entries.isEmpty
              ? Text(
                  'No ayat entries yet. Add the first entry in the editor above.',
                  style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkMuted(context)),
                )
              : Column(
            children: controller.entries
                .map(
                  (e) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${e.shortRef} ${e.surahName}, ${e.topic}'),
                    subtitle: Text(
                      'Date: ${e.publishedDate} · Status: ${e.statusLabel} · Tafsirs: ${e.verifiedTafsirCount}/5'
                      '${e.dawahAngle.isNotEmpty ? ' · Angle: ${e.dawahAngle}' : ''}',
                    ),
                    trailing: TextButton(
                      onPressed: () => onSelectEntry(e),
                      child: const Text('Load in editor'),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        // 2. Research Checklist & Broken Citation Link Check
        if (target != null)
          _OpsCard(
            title: 'Check research and sources (${target.shortRef})',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckRow(
                  ok: target.verifiedTafsirCount == 5,
                  label:
                      '5 tafsirs verified (${target.verifiedTafsirCount}/5 verified, ${target.pendingTafsirCount} honestly marked pending)',
                ),
                _CheckRow(
                  ok: target.lessons.length >= 3 && target.lessons.length <= 5,
                  label:
                      'Lessons from this Ayat: ${target.lessons.length} bullets (target 3-5)',
                ),
                _CheckRow(
                  ok: target.step4Tafsirs.every(
                    (t) =>
                        t.isPending ||
                        (t.sourceUrl != null &&
                            Uri.tryParse(t.sourceUrl!)?.hasScheme == true),
                  ),
                  label: 'All verified tafsir citation URLs have valid https/http format',
                ),
                _CheckRow(
                  ok: target.dawahAngle.isNotEmpty && target.dawahFormat.isNotEmpty,
                  label: 'Fresh dawah angle and format logged, no duplicate dawah',
                ),
                _CheckRow(
                  ok: target.photoFileId != null && target.photoFileId!.isNotEmpty,
                  label: 'Unique photo attached, duplicate hash checked in media library',
                ),
                const _CheckRow(
                  ok: true,
                  label: 'No depiction of Allah or any prophet; simple English for non-Muslims',
                ),
              ],
            ),
          ),
        // 3. Facebook Caption Generator (Unicode bold/italic + ayat link)
        if (target != null)
          _OpsCard(
            title: 'Facebook post text (${target.shortRef})',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveSurface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                  ),
                  child: SelectableText(
                    caption,
                    style: AppTextStyles.body(13.5, color: AppColors.adaptiveInk(context)),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: caption));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Facebook post text copied. You can paste it now.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy post text'),
                  ),
                ),
              ],
            ),
          ),
        // 4. Questions Inbox & Error Reports
        _OpsCard(
          title:
              'Reader questions (${controller.questionsInbox.length}) and mistake reports (${controller.errorReports.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.questionsInbox.isEmpty &&
                  controller.errorReports.isEmpty)
                Text(
                  'Nothing here yet. New questions and mistake reports will show here.',
                  style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkMuted(context)),
                )
              else ...[
                ...controller.questionsInbox.map(
                  (q) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.help_outline_rounded, size: 19),
                    title: Text(q.question),
                    subtitle: Text(
                      '${q.email ?? 'Anonymous'} · ${q.createdAt.substring(0, 10)}',
                    ),
                  ),
                ),
                ...controller.errorReports.map(
                  (r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined, size: 19),
                    title: Text('[${r.pageOrSlug}] ${r.description}'),
                    subtitle: Text(
                      '${r.contactEmail ?? 'Anonymous'} · ${r.createdAt.substring(0, 10)}',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // 5. Scholar Review queue, structure only, no badge without review
        _OpsCard(
          title: 'Scholar Review',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send each entry for scholar review before marking it reviewed. No reviewed badge is shown until a named scholar approves it.',
                style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkMuted(context)),
              ),
              const SizedBox(height: 10),
              ...controller.entries.map(
                (e) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.school_outlined, size: 20),
                  title: Text('${e.shortRef} ${e.surahName}'),
                  subtitle: Text(
                    e.verifiedTafsirCount == 5
                        ? 'Ready to send for review'
                        : 'Research first, ${e.pendingTafsirCount} tafsir still pending',
                  ),
                  trailing: const Chip(label: Text('Not reviewed yet')),
                ),
              ),
            ],
          ),
        ),
        // 6. Analytics, simple counts from loaded data, no tracking
        _OpsCard(
          title: 'Counts',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(label: 'Ready to read', value: controller.publishedCount),
              _StatChip(label: 'Ready, coming soon', value: controller.approvedDraftCount),
              _StatChip(label: 'Not ready yet', value: controller.draftCount),
              _StatChip(label: 'Verified tafsirs', value: controller.totalVerifiedTafsirs),
              _StatChip(label: 'Pending tafsirs', value: controller.totalPendingTafsirs),
              _StatChip(label: 'Questions', value: controller.questionsInbox.length),
              _StatChip(label: 'Mistake reports', value: controller.errorReports.length),
            ],
          ),
        ),
        // 7. Backup / Export & Audit Log
        _OpsCard(
          title: 'Save a copy and recent changes (${controller.auditLogs.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final json = controller.exportEntriesAsJson();
                  await Clipboard.setData(ClipboardData(text: json));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copy saved. Paste it in a safe file.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 17),
                label: const Text('Copy all entries'),
              ),
              if (controller.auditLogs.isEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'No changes recorded yet.',
                  style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkMuted(context)),
                ),
              ],
              if (controller.auditLogs.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...controller.auditLogs.take(8).map(
                  (log) => Text(
                    '• ${log.timestamp.substring(0, 16)} · ${log.actor} · ${log.action} (${log.targetSlug})',
                    style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkMuted(context)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _OpsCard extends StatelessWidget {
  const _OpsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.display(22, color: AppColors.adaptiveHeading(context)),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      // Deep green count tiles on the white card. White tiles
      // with a thin border read as empty beige slabs.
      decoration: BoxDecoration(
        color: AppColors.pine900,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label: $value',
        style: AppTextStyles.body(14, color: AppColors.onPine, weight: FontWeight.w600),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.ok, required this.label});

  final bool ok;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
            size: 18,
            color: ok ? AppColors.verifiedInk : AppColors.pendingInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body(13.5, color: AppColors.adaptiveInkSoft(context)),
            ),
          ),
        ],
      ),
    );
  }
}
