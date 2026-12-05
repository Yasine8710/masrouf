import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth.dart';

/// Email + password log in, with a switch to sign up. The router leaves
/// this screen by itself once a user is signed in.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authApiProvider);
    final email = _email.text.trim();
    setState(() => _busy = true);
    try {
      if (!_signUp) {
        await auth.signIn(email, _password.text);
      } else if (!await auth.signUp(
        email: email,
        password: _password.text,
        name: _name.text.trim(),
        locale: Localizations.localeOf(context).languageCode,
      )) {
        messenger.showSnackBar(SnackBar(content: Text(l.checkEmail)));
        if (mounted) setState(() => _signUp = false);
      }
    } on AuthException {
      // shortcut: one message per mode, network errors included; map
      // AuthException.code once users report confusing cases.
      messenger.showSnackBar(
        SnackBar(content: Text(_signUp ? l.signUpFailed : l.loginFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = _signUp ? l.signUp : l.logIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: Sheet(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.lg),
              if (_signUp) ...[
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: l.yourName),
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) =>
                      v!.trim().isEmpty ? l.yourNameRequired : null,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l.email),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: (v) =>
                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                    ? null
                    : l.emailInvalid,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(
                  labelText: l.password,
                  helperText: _signUp ? l.passwordRule : null,
                ),
                obscureText: true,
                autofillHints: [
                  _signUp ? AutofillHints.newPassword : AutofillHints.password,
                ],
                validator: (v) => _signUp
                    ? (strongPassword(v!) ? null : l.passwordRule)
                    : (v!.isEmpty ? l.passwordRequired : null),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(title),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _signUp = !_signUp),
                child: Text(_signUp ? l.haveAccount : l.noAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
