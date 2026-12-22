import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/network/network_mode.dart';
import '../../core/theme/app_colors.dart';

/// Minimalist capsule selector for Auto / Online / Offline / Flaky sync tests.
class NetworkSimulatorBar extends StatelessWidget {
  const NetworkSimulatorBar({
    required this.currentMode,
    required this.onSelect,
    super.key,
  });

  final NetworkMode currentMode;
  final ValueChanged<NetworkMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final neutralActive = theme.colorScheme.onSurface;
    final modes = <(NetworkMode, String, Color)>[
      (NetworkMode.auto, TrKeys.netAuto.tr, neutralActive),
      (NetworkMode.online, TrKeys.netOnline.tr, AppColors.successFor(b)),
      (NetworkMode.offline, TrKeys.netOffline.tr, AppColors.dangerFor(b)),
      (NetworkMode.flaky, TrKeys.netFlaky.tr, AppColors.warningFor(b)),
    ];

    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: modes.map((entry) {
          final (mode, label, color) = entry;
          final selected = currentMode == mode;
          return Expanded(
            child: InkWell(
              onTap: () => onSelect(mode),
              borderRadius: BorderRadius.circular(100),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? color.withValues(alpha: 0.14) : null,
                  borderRadius: BorderRadius.circular(100),
                  border: selected
                      ? Border.all(color: color.withValues(alpha: 0.35))
                      : null,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.0,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? color
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
