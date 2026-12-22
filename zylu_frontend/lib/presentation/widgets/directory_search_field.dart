import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/theme/app_text_styles.dart';

/// Fixed-height, InputDecorator-free search field so the icon, hint text,
/// written text, and cursor are mathematically centered on both iOS & Android.
class DirectorySearchField extends StatefulWidget {
  const DirectorySearchField({
    required this.hintText,
    required this.onChanged,
    super.key,
  });

  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  State<DirectorySearchField> createState() => _DirectorySearchFieldState();
}

class _DirectorySearchFieldState extends State<DirectorySearchField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final borderColor = _focused ? scheme.primary : scheme.outline;
    final hintColor =
        theme.inputDecorationTheme.hintStyle?.color ?? scheme.onSurfaceVariant;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focusNode.requestFocus(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: _focused ? 1.4 : 1.0),
        ),
        child: Row(
          children: <Widget>[
            HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: scheme.onSurfaceVariant,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3.5),
                child: TextField(
                  focusNode: _focusNode,
                  onChanged: widget.onChanged,
                  textAlignVertical: TextAlignVertical.center,
                  style: AppTextStyles.inputText.copyWith(
                    color: scheme.onSurface,
                  ),
                  strutStyle: AppTextStyles.inputStrut,
                  cursorHeight: AppTextStyles.inputCursorHeight,
                  cursorColor: scheme.primary,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    isDense: true,
                    constraints: const BoxConstraints(),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: widget.hintText,
                    hintStyle: AppTextStyles.inputText.copyWith(
                      color: hintColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
