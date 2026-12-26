import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/languages.dart';
import '../../theme/brdysch_theme.dart';

/// Apple-style labeled text input (static caption above a clean CupertinoTextField).
class AppleField extends StatelessWidget {
  const AppleField({
    super.key,
    required this.controller,
    required this.label,
    this.placeholder,
    this.autofocus = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.keyboardType,
    this.maxLines = 1,
    this.prefix,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? placeholder;
  final bool autofocus;
  final bool obscureText;
  final bool autocorrect;
  final TextInputType? keyboardType;
  final int maxLines;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkMuted),
          ),
          const SizedBox(height: 6),
        ],
        CupertinoTextField(
          controller: controller,
          autofocus: autofocus,
          obscureText: obscureText,
          autocorrect: autocorrect,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          placeholder: placeholder,
          placeholderStyle: TextStyle(fontSize: 14, color: c.inkFaint),
          style: TextStyle(fontSize: 14, color: c.ink),
          prefix: prefix,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          clearButtonMode: maxLines == 1 ? OverlayVisibilityMode.editing : OverlayVisibilityMode.never,
          decoration: BoxDecoration(
            color: c.surfaceSunken,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.line),
          ),
        ),
      ],
    );
  }
}

/// Apple-style tappable selector field (replaces Material DropdownButtonFormField).
class AppleSelectRow extends StatelessWidget {
  const AppleSelectRow({
    super.key,
    required this.label,
    required this.valueText,
    required this.onTap,
  });

  final String label;
  final String valueText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkMuted),
          ),
          const SizedBox(height: 6),
        ],
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: c.surfaceSunken,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valueText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: c.ink),
                  ),
                ),
                Icon(LucideIcons.chevronsUpDown, size: 14, color: c.inkMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens a clean iOS-style bottom sheet with Cancel / Save header and keyboard-safe padding.
Future<T?> showAppleFormSheet<T>({
  required BuildContext context,
  required String title,
  String saveLabel = 'Save',
  required WidgetBuilder bodyBuilder,
  required T? Function() onSave,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (ctx) {
      final c = ctx.bc;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Material(
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.lineStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text('Cancel', style: TextStyle(fontSize: 15, color: c.inkMuted)),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink),
                          ),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () {
                            final result = onSave();
                            if (result != null) Navigator.of(ctx).pop(result);
                          },
                          child: Text(
                            saveLabel,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.line),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: bodyBuilder(ctx),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Future<String?> showAppleLanguagePicker(BuildContext context, String currentCode) {
  return showCupertinoModalPopup<String>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: const Text('Deck pronunciation language'),
      message: const Text('Used when speaking words aloud'),
      actions: [
        for (final lang in kDeckLanguages)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(lang.code),
            child: Text(
              lang.code == currentCode ? '✓  ${lang.name}' : lang.name,
              style: TextStyle(
                fontWeight: lang.code == currentCode ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDefaultAction: true,
        onPressed: () => Navigator.of(ctx).pop(),
        child: const Text('Cancel'),
      ),
    ),
  );
}
