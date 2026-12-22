import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';

/// Dedicated loading, error (with retry), and empty states for the directory.
class DirectoryStateView extends StatelessWidget {
  const DirectoryStateView({
    required this.isLoading,
    required this.errorMessage,
    required this.isTrash,
    required this.onRetry,
    super.key,
  });

  final bool isLoading;
  final String errorMessage;
  final bool isTrash;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;

    if (isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
              const SizedBox(height: 12),
              Text(
                TrKeys.statusSyncing.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      final danger = AppColors.dangerFor(b);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              HugeIcon(
                icon: HugeIcons.strokeRoundedAlert02,
                color: danger,
                size: 28,
              ),
              const SizedBox(height: 10),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: danger),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedRefresh,
                  color: theme.colorScheme.onSurface,
                  size: 16,
                ),
                label: Text(TrKeys.retry.tr),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            HugeIcon(
              icon: isTrash
                  ? HugeIcons.strokeRoundedDelete02
                  : HugeIcons.strokeRoundedUserGroup,
              color: theme.colorScheme.onSurfaceVariant,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              (isTrash ? TrKeys.noTrash : TrKeys.noEmployees).tr,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
