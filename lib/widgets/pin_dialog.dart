import 'package:material_ui/material_ui.dart';

import '../services/pin_service.dart';

Future<String?> askForPin(
  BuildContext context, {
  required String title,
  String? message,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _PinDialog(title: title, message: message),
  );
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.title, this.message});

  final String title;
  final String? message;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String pin = _controller.text.trim();
    if (!PinService.isValidFormat(pin)) {
      setState(() => _error = 'Enter 4 digits');
      return;
    }
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.message != null) ...<Widget>[
            Text(widget.message!),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const Key('pinField'),
            controller: _controller,
            autofocus: true,
            obscureText: true,
            maxLength: 4,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 12),
            decoration: InputDecoration(counterText: '', errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('pinOkButton'),
          onPressed: _submit,
          child: const Text('OK'),
        ),
      ],
    );
  }
}
