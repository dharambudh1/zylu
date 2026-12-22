import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Clean search field modeled on FieldSync's `VisitsFilterBar`, using native
/// Flutter `TextField` metrics and a built-in clear button.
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
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subtleText = Theme.of(context).colorScheme.onSurfaceVariant;

    return TextField(
      controller: _controller,
      textAlignVertical: TextAlignVertical.center,
      onChanged: (value) {
        setState(() {});
        widget.onChanged(value);
      },
      decoration: InputDecoration(
        hintText: widget.hintText,
        isDense: true,
        constraints: const BoxConstraints(minHeight: 48, maxHeight: 48),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 48,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 48,
        ),
        prefixIcon: Center(
          widthFactor: 1,
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            color: subtleText,
            size: 16,
          ),
        ),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  widget.onChanged('');
                },
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedCancel01,
                  color: subtleText,
                  size: 16,
                ),
              )
            : null,
      ),
    );
  }
}
