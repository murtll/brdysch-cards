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
  Future<String?> Function(T result)? onSubmit,
  Listenable? clearErrorOn,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (ctx) {
      return _AppleFormSheetBody<T>(
        title: title,
        saveLabel: saveLabel,
        bodyBuilder: bodyBuilder,
        onSave: onSave,
        onSubmit: onSubmit,
        clearErrorOn: clearErrorOn,
      );
    },
  );
}

class _AppleFormSheetBody<T> extends StatefulWidget {
  const _AppleFormSheetBody({
    required this.title,
    required this.saveLabel,
    required this.bodyBuilder,
    required this.onSave,
    this.onSubmit,
    this.clearErrorOn,
  });

  final String title;
  final String saveLabel;
  final WidgetBuilder bodyBuilder;
  final T? Function() onSave;
  final Future<String?> Function(T result)? onSubmit;
  final Listenable? clearErrorOn;

  @override
  State<_AppleFormSheetBody<T>> createState() => _AppleFormSheetBodyState<T>();
}

class _AppleFormSheetBodyState<T> extends State<_AppleFormSheetBody<T>> {
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    widget.clearErrorOn?.addListener(_handleClearTrigger);
  }

  @override
  void didUpdateWidget(covariant _AppleFormSheetBody<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clearErrorOn != widget.clearErrorOn) {
      oldWidget.clearErrorOn?.removeListener(_handleClearTrigger);
      widget.clearErrorOn?.addListener(_handleClearTrigger);
    }
  }

  @override
  void dispose() {
    widget.clearErrorOn?.removeListener(_handleClearTrigger);
    super.dispose();
  }

  void _handleClearTrigger() {
    if (_errorText != null && mounted) {
      setState(() => _errorText = null);
    }
  }

  Future<void> _handleSave() async {
    if (_submitting) return;
    final result = widget.onSave();
    if (result == null) return;
    if (widget.onSubmit == null) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final err = await widget.onSubmit!(result);
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _errorText = err;
          _submitting = false;
        });
        return;
      }
      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                        onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                        child: Text('Cancel', style: TextStyle(fontSize: 15, color: c.inkMuted)),
                      ),
                      Expanded(
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        onPressed: _submitting ? null : _handleSave,
                        child: Text(
                          widget.saveLabel,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: c.line),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        child: _errorText == null
                            ? const SizedBox.shrink()
                            : Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: c.dangerSoft,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: c.danger.withValues(alpha: 0.4)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.circleAlert, size: 16, color: c.danger),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorText!,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: c.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      widget.bodyBuilder(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
