import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../state/app_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_editor_screen.dart';

/// Web-only admin entry gate protected by Appwrite Auth + admin role label.
class AdminGateScreen extends StatefulWidget {
  const AdminGateScreen({
    super.key,
    required this.controller,
    required this.onExitAdmin,
  });

  final AppController controller;
  final VoidCallback onExitAdmin;

  @override
  State<AdminGateScreen> createState() => _AdminGateScreenState();
}

class _AdminGateScreenState extends State<AdminGateScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;
  String? _authError;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && !widget.controller.isAdminChecked) {
      widget.controller.checkAdminSession();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _authError = 'Enter both email and password.');
      return;
    }
    setState(() {
      _submitting = true;
      _authError = null;
    });
    try {
      await widget.controller.signInAdmin(email: email, password: password);
    } catch (e) {
      setState(() => _authError = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hard guard: admin UI must never render on mobile/native builds.
    if (!kIsWeb) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: ContentContainer(
          maxWidth: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Web-only admin workspace',
                textAlign: TextAlign.center,
                style: AppTextStyles.display(28, color: AppColors.pine900),
              ),
              const SizedBox(height: 10),
              Text(
                'Daily ayat editing and publishing are available only in the web build.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body(15, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: widget.onExitAdmin,
                child: const Text('Back to reader page'),
              ),
            ],
          ),
        ),
      );
    }

    if (!AppConfig.useAppwrite) {
      return SingleChildScrollView(
        child: Column(
          children: [
            _AdminHeader(
              title: 'Editor Portal (Web Only)',
              subtitle: 'Sign in to edit, web only',
              onExit: widget.onExitAdmin,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 42),
              child: ContentContainer(
                maxWidth: 680,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusBadge(
                        label: 'Local seed preview mode',
                        tone: BadgeTone.pending,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Connect Appwrite to unlock admin publishing',
                        style: AppTextStyles.display(
                          30,
                          color: AppColors.pine900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'This build is running safely from local seed entries (51:56 and 52:35). No credentials or API keys are stored in the repository. To enable Appwrite Auth, database publishing, and Storage photo uploads, rebuild the Docker image with these values set, or set them locally:',
                        style: AppTextStyles.body(15, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.pine950,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const SelectableText(
                          'APPWRITE_ENDPOINT=<your-appwrite-endpoint>\n'
                          'APPWRITE_PROJECT_ID=<your-project-id>\n'
                          'APPWRITE_DATABASE_ID=dawah_db\n'
                          'APPWRITE_AYAT_COLLECTION_ID=ayat_entries\n'
                          'APPWRITE_TAFSIR_COLLECTION_ID=tafsir_citations\n'
                          'APPWRITE_TOPICS_COLLECTION_ID=topics\n'
                          'APPWRITE_BUCKET_ID=ayat_photos\n'
                          'APPWRITE_ADMIN_LABEL=admin',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: AppColors.sage300,
                            height: 1.55,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Once connected, only Appwrite Auth users carrying the "${AppConfig.appwriteAdminLabel}" label can sign in and edit entries. Readers continue to browse published ayat freely.',
                        style: AppTextStyles.body(
                          14,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 22),
                      OutlinedButton.icon(
                        onPressed: widget.onExitAdmin,
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: const Text('Back to reader'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SiteFooter(),
          ],
        ),
      );
    }

    if (widget.controller.isAdminSignedIn) {
      return AdminEditorScreen(
        controller: widget.controller,
        onExitAdmin: widget.onExitAdmin,
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _AdminHeader(
            title: 'Editor Sign In',
            subtitle:
                'Only the admin can open this page. Sign in below.',
            onExit: widget.onExitAdmin,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: ContentContainer(
              maxWidth: 460,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Admin Sign In',
                      style: AppTextStyles.display(28, color: AppColors.pine900),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Type your admin email and password, then tap Sign in. Readers do not need this page.',
                      style: AppTextStyles.body(14, color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Admin email',
                      style: AppTextStyles.body(
                        13.5,
                        color: AppColors.pine900,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Password',
                      style: AppTextStyles.body(
                        13.5,
                        color: AppColors.pine900,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _signIn(),
                      decoration: const InputDecoration(
                        helperText: 'Only you should know this password.',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                    ),
                    if (_authError != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _authError!,
                        style: AppTextStyles.body(
                          13.5,
                          color: const Color(0xFF9C2F2F),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _submitting ? null : _signIn,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pine900,
                        foregroundColor: AppColors.onPine,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const StadiumBorder(),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onPine,
                              ),
                            )
                          : const Text('Sign in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({
    required this.title,
    required this.subtitle,
    required this.onExit,
  });

  final String title;
  final String subtitle;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.pine950, AppColors.pine900],
        ),
        border: Border(
          bottom: BorderSide(color: Color(0x33A9CBB4)),
        ),
      ),
      child: ContentContainer(
        maxWidth: 960,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WEB ADMIN',
                    style: AppTextStyles.eyebrow(color: AppColors.sage300),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: AppTextStyles.display(34, color: AppColors.onPine),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.body(14, color: AppColors.onPineMuted),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: onExit,
              style: TextButton.styleFrom(foregroundColor: AppColors.sage300),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Back to reader'),
            ),
          ],
        ),
      ),
    );
  }
}
