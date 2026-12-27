import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../models/ayat_entry.dart';

/// Opens external verified citations, Facebook links, and the project email safely.
Future<void> openExternalUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null) {
    _showSnack(context, 'Invalid link.');
    return;
  }
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _showSnack(context, 'Could not open link: $rawUrl');
    }
  } catch (_) {
    if (context.mounted) {
      _showSnack(context, 'Could not open link: $rawUrl');
    }
  }
}

/// Copies a clean shareable ayat card + canonical link to the clipboard.
Future<void> shareAyatCard(BuildContext context, AyatEntry entry) async {
  final url = '${AppConfig.canonicalBase}/ayat/${entry.slug}';
  final text = '${entry.step1Question.headline}\n\n'
      '${entry.step2Ayat.arabic}\n'
      '“${entry.step2Ayat.translation}”\n'
      ',  ${entry.reference}\n\n'
      'Read all 7 steps & 5 tafsirs: $url';
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    _showSnack(
      context,
      'Ayat card & link copied ($url).',
    );
  }
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
