import 'package:flutter/material.dart';

class CustomConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final Color? confirmColor;

  const CustomConfirmationDialog({
    Key? key,
    required this.title,
    required this.content,
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Delete',
    required this.onConfirm,
    this.confirmColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(cancelLabel, style: TextStyle(color: Theme.of(context).disabledColor)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          style: confirmColor != null
              ? ElevatedButton.styleFrom(backgroundColor: confirmColor, foregroundColor: Colors.white)
              : null,
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
