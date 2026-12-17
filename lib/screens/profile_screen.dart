import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../providers/theme_provider.dart';
import '../services/pin_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/pin_dialog.dart';
import '../widgets/section_title.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadPinState();
  }

  Future<void> _loadPinState() async {
    final bool hasPin = await context.read<PinService>().hasPin();
    if (mounted) setState(() => _hasPin = hasPin);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<bool> _checkPin() async {
    final PinService pins = context.read<PinService>();
    if (!await pins.hasPin()) return true;
    if (!mounted) return false;
    final String? pin = await askForPin(
      context,
      title: 'Enter your PIN',
      message: 'Your profile is protected with a PIN.',
    );
    if (pin == null) return false;
    if (await pins.verifyPin(pin)) return true;
    _showMessage('Wrong PIN');
    return false;
  }

  Future<void> _editName() async {
    if (!await _checkPin() || !mounted) return;
    final ThemeProvider settings = context.read<ThemeProvider>();
    final String? name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(initial: settings.user.name),
    );
    if (name == null) return;
    await settings.updateName(name);
    _showMessage('Name saved');
  }

  Future<void> _setPin() async {
    final PinService pins = context.read<PinService>();
    final String? first = await askForPin(
      context,
      title: 'New PIN',
      message: 'Choose 4 digits to protect your profile.',
    );
    if (first == null || !mounted) return;
    final String? second = await askForPin(context, title: 'Repeat the PIN');
    if (second == null) return;
    if (first != second) {
      _showMessage('The PINs do not match');
      return;
    }
    await pins.savePin(first);
    await _loadPinState();
    _showMessage('PIN saved in secure storage');
  }

  Future<void> _removePin() async {
    if (!await _checkPin()) return;
    if (!mounted) return;
    await context.read<PinService>().removePin();
    await _loadPinState();
    _showMessage('PIN removed');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ThemeProvider settings = context.watch<ThemeProvider>();
    final User user = settings.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    child: Text(
                      user.initials,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name.isEmpty ? 'Add your name' : user.name,
                    key: const Key('profileName'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('editNameButton'),
                    onPressed: _editName,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit name'),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle(title: 'Settings'),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  key: const Key('darkModeSwitch'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  value: settings.isDark,
                  onChanged: (bool value) =>
                      context.read<ThemeProvider>().setDarkMode(value),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Profile PIN'),
                  subtitle: Text(_hasPin ? 'On' : 'Off'),
                  trailing: TextButton(
                    key: const Key('pinButton'),
                    onPressed: _hasPin ? _removePin : _setPin,
                    child: Text(_hasPin ? 'Remove' : 'Set PIN'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${AppConstants.appName} ${AppConstants.appVersion} · '
            'all data is stored on this device',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your name'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('nameField'),
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your name'),
          validator: (String? v) => Validators.requiredText(v, field: 'Name'),
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('saveNameButton'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
