import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../state/auth_controller.dart';
import '../../state/settings_provider.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  Future<void> _showPinDialog(
    BuildContext context,
    WidgetRef ref,
    AuthRole role,
    String title,
  ) async {
    final controller = TextEditingController();
    final newPin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: const InputDecoration(hintText: '4-digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.length == 4 && int.tryParse(val) != null) {
                Navigator.of(ctx).pop(val);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newPin != null) {
      await ref.read(authProvider.notifier).changePin(role, newPin);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title updated')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final s = AppStrings.of(appLang);

    final comingSoonItems = [
      'Manage chants',
      'Manage flows',
      'Mark timings',
      'Audio files',
      'Reset progress',
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: 16,
          ),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.text,
                    minimumSize: const Size(
                      AppSpacing.minTapTarget,
                      AppSpacing.minTapTarget,
                    ),
                    side: BorderSide(color: colors.border),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.get('adminPanel'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.key_outlined, color: colors.icon),
                    title: Text(s.get('changePins')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPinDialog(
                      context,
                      ref,
                      AuthRole.admin,
                      s.get('changePins'),
                    ),
                  ),
                  Divider(height: 1, color: colors.border),
                  ListTile(
                    leading: Icon(Icons.lock_reset_outlined, color: colors.icon),
                    title: Text(s.get('resetUserPin')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPinDialog(
                      context,
                      ref,
                      AuthRole.user,
                      s.get('resetUserPin'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < comingSoonItems.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: colors.border),
                    ListTile(
                      enabled: false,
                      title: Text(comingSoonItems[i]),
                      trailing: Text(
                        s.get('comingSoon'),
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
