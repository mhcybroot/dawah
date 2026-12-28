import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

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
        title: Text(AppStrings.t('report_title')),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Thank you for helping us. Write what looks wrong. '
                'We will check it with the sources.',
                style: AppTextStyles.body(13.5, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 8),
              Text(
                'Page: $pageOrSlug',
                style: AppTextStyles.body(13.5, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'What looks wrong?',
                  hintText: 'For example, a wrong word or a link that does not open',
                  helperText: 'Please write this part. It helps us fix it.',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Your email, only if you want a reply',
                  helperText: 'You may leave this empty.',
                ),
              ),
            ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(AppStrings.t('close')),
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
            child: Text(AppStrings.t('send_email')),
          ),
          FilledButton(
            onPressed: () async {
              if (descCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                  const SnackBar(
                    content: Text(AppStrings.t('report_write_first')),
                  ),
                );
                return;
              }
              await controller.submitErrorReport(
                pageOrSlug: pageOrSlug,
                description: descCtrl.text,
                contactEmail: emailCtrl.text,
              );
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(AppStrings.t('report_thanks')),
                  ),
                );
              }
            },
            child: Text(AppStrings.t('send')),
          ),
        ],
      );
    },
  );
  descCtrl.dispose();
  emailCtrl.dispose();
}
