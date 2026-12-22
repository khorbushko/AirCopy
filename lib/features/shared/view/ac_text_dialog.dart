import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:flutter/material.dart';

/// Asks for one line of text. [parse] turns it into the result, or returns
/// `null` to show [errorText] instead.
final class ACTextDialog<T extends Object> extends StatefulWidget {
  const ACTextDialog({
    super.key,
    required this.title,
    required this.confirmTitle,
    required this.parse,
    this.hint,
    this.initialText = '',
    this.errorText,
    this.maxLength,
  });

  final String title;
  final String? hint;
  final String confirmTitle;
  final String initialText;
  final String? errorText;
  final int? maxLength;
  final T? Function(String text) parse;

  @override
  State<ACTextDialog<T>> createState() => _ACTextDialogState<T>();
}

final class _ACTextDialogState<T extends Object>
    extends State<ACTextDialog<T>> {
  late final _controller = TextEditingController(text: widget.initialText);
  bool _isInvalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint;
    return AlertDialog(
      backgroundColor: context.theme.appColors.background,
      title: Text(widget.title, style: const TextStyle(fontSize: 18)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint != null) ...[Text(hint), const SizedBox(height: 12)],
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: widget.maxLength,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: _isInvalid ? widget.errorText : null,
              errorMaxLines: 2,
            ),
            onChanged: (_) {
              if (_isInvalid) {
                setState(() => _isInvalid = false);
              }
            },
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('common.cancel')),
        ),
        TextButton(onPressed: _confirm, child: Text(widget.confirmTitle)),
      ],
    );
  }

  void _confirm() {
    final result = widget.parse(_controller.text);
    if (result == null) {
      setState(() => _isInvalid = true);
    } else {
      Navigator.of(context).pop(result);
    }
  }
}
