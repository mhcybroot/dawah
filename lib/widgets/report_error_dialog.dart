import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../state/app_controller.dart';
import '../services/link_helper.dart';
import '../theme/app_theme.dart';

Future<void> showReportErrorDialog(
  BuildContext context, {
  required AppController controller,
  required String pageOrSlug,
}) async {
  final descCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  await showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      return AlertDialog(
        title: const Text('Report an error or broken link'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Page: $pageOrSlug',
                style: AppTextStyles.body(12.5, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'What looks wrong or unclear?',
                  hintText: 'Typo, broken citation link, or translation note...',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Your email (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final body = Uri.encodeComponent(
                'Page: $pageOrSlug\n\n${descCtrl.text.trim()}',
              );
              openExternalUrl(
                context,
                'mailto:${AppConfig.contactEmail}?subject=Error%20Report&body=$body',
              );
            },
            child: const Text('Email dawah@mhr.bd'),
          ),
          FilledButton(
            onPressed: () async {
              if (descCtrl.text.trim().isEmpty) return;
              await controller.submitErrorReport(
                pageOrSlug: pageOrSlug,
                description: descCtrl.text,
                contactEmail: emailCtrl.text,
              );
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Thank you — report saved for review.'),
                  ),
                );
              }
            },
            child: const Text('Submit report'),
          ),
        ],
      );
    },
  );
  descCtrl.dispose();
  emailCtrl.dispose();
}
