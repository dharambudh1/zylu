import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Explicit AppBar back button so iOS (no hardware back button) and Android
/// (Gesture / 2-button / 3-button nav) always expose a crisp pop control.
class PlatformBackButton extends StatelessWidget {
  const PlatformBackButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    if (!canPop && onPressed == null) return const SizedBox.shrink();

    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: HugeIcon(
        icon: HugeIcons.strokeRoundedArrowLeft01,
        color: Theme.of(context).colorScheme.onSurface,
        size: 22,
      ),
    );
  }
}
