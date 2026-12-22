import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/locale_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/platform_back_button.dart';

/// Settings screen: System/Light/Dark theme, 5 Indian languages, sync & logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final localeCtrl = Get.find<LocaleController>();
    final syncCtrl = Get.find<SyncController>();
    final authCtrl = Get.find<AuthController>();
    final theme = Theme.of(context);
    final b = theme.brightness;

    return Scaffold(
      appBar: AppBar(
        leading: const PlatformBackButton(),
        title: Text(TrKeys.settings.tr),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(TrKeys.theme.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Card(
              child: Obx(
                () => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    children:
                        <(ThemeMode, String)>[
                          (ThemeMode.system, TrKeys.themeSystem.tr),
                          (ThemeMode.light, TrKeys.themeLight.tr),
                          (ThemeMode.dark, TrKeys.themeDark.tr),
                        ].map((entry) {
                          final (mode, label) = entry;
                          return ChoiceChip(
                            label: Text(label),
                            selected: themeCtrl.themeMode.value == mode,
                            onSelected: (_) => themeCtrl.setMode(mode),
                          );
                        }).toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(TrKeys.language.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Card(
              child: Obx(
                () => Column(
                  children: AppTranslations.supported.map((lang) {
                    final selected = localeCtrl.localeCode.value == lang.code;
                    return ListTile(
                      title: Text(lang.nativeLabel),
                      subtitle: Text(lang.englishLabel),
                      trailing: selected
                          ? HugeIcon(
                              icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                              color: AppColors.successFor(b),
                              size: 20,
                            )
                          : null,
                      onTap: () => localeCtrl.setLocale(lang.code),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: Text(TrKeys.syncNow.tr),
                subtitle: Text(AppConfig.apiBaseUrl),
                trailing: Obx(
                  () => Text(
                    '${syncCtrl.pendingCount.value}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: () => syncCtrl.syncNow(force: true),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                final hasPending = syncCtrl.pendingCount.value > 0;
                if (hasPending) {
                  final ok = await ConfirmDialog.show(
                    context,
                    message: TrKeys.pendingLogoutWarn.tr,
                    confirmLabel: TrKeys.logout.tr,
                    isDestructive: true,
                  );
                  if (!ok) return;
                }
                await authCtrl.signOut();
              },
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedLogout01,
                color: AppColors.dangerFor(b),
                size: 18,
              ),
              label: Text(
                TrKeys.logout.tr,
                style: TextStyle(color: AppColors.dangerFor(b)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
