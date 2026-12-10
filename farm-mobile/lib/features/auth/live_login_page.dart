import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/auth_repository.dart';
import '../../shared/widgets/farmz_brand.dart';
import '../../shared/widgets/personal_details_fields.dart';

class LiveLoginPage extends StatefulWidget {
  const LiveLoginPage({
    super.key,
    required this.auth,
    required this.onAuthenticated,
  });
  final AuthRepository auth;
  final ValueChanged<String> onAuthenticated;

  @override
  State<LiveLoginPage> createState() => _LiveLoginPageState();
}

class _LiveLoginPageState extends State<LiveLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  PersonalDetails _details = (fullName: '', dateOfBirth: null, sex: null);

  bool _busy = false;
  bool _registering = false;
  bool _showPassword = false;
  bool _showConfirmation = false;
  String? _role;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    final role = _role;
    if (_registering) {
      final password = _password.text;
      final error = _details.fullName.trim().isEmpty
          ? 'Enter your full name.'
          : password.length < 8 || password.length > 72
          ? 'Use 8 to 72 characters for your password.'
          : _confirmation.text.isEmpty
          ? 'Confirm your password.'
          : _confirmation.text != password
          ? 'Passwords do not match.'
          : role == null
          ? 'Choose Buyer or Farmer to continue.'
          : null;
      if (error != null) {
        setState(() => _error = error);
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final password = _password.text;
      final response = _registering
          ? await widget.auth.register(
              email,
              password,
              role!,
              fullName: _details.fullName.trim(),
              dateOfBirth: _details.dateOfBirth,
              sex: _details.sex,
            )
          : await widget.auth.login(email, password);
      if (mounted) widget.onAuthenticated(response['role'] as String);
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(
        () => _error = error.response?.statusCode == 401
            ? 'Email or password is incorrect.'
            : data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to complete the request. Check your details or try again.',
      );
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback toggle,
    ValueChanged<String>? onSubmitted,
  }) => TextField(
    controller: controller,
    enabled: !_busy,
    obscureText: !visible,
    onSubmitted: onSubmitted,
    textInputAction: onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    decoration: InputDecoration(
      labelText: context.tr(label),
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: context.tr(visible ? 'Hide password' : 'Show password'),
        icon: Icon(
          visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        onPressed: toggle,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FarmZCover(
                photo: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/farmz-mark.png',
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              FarmZBrand.name,
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const _AuthLanguageButton(),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      context.tr(FarmZBrand.tagline),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(context.tr('Buy and sell fresh Cambodian produce.')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(context.tr('Sign in')),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(context.tr('Register')),
                          ),
                        ],
                        selected: {_registering},
                        onSelectionChanged: _busy
                            ? null
                            : (selection) => setState(() {
                                _registering = selection.single;
                                _error = null;
                                _showPassword = false;
                                _showConfirmation = false;
                                _confirmation.clear();
                                _role = null;
                              }),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr(
                          _registering
                              ? 'Create your account'
                              : 'Sign in to your account',
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (_registering) ...[
                        FullNameField(
                          value: _details.fullName,
                          enabled: !_busy,
                          onChanged: (name) => setState(() {
                            _details = (
                              fullName: name,
                              dateOfBirth: _details.dateOfBirth,
                              sex: _details.sex,
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                      ],
                      TextField(
                        controller: _email,
                        enabled: !_busy,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: context.tr('Email'),
                          prefixIcon: const Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _passwordField(
                        controller: _password,
                        label: 'Password',
                        visible: _showPassword,
                        toggle: () =>
                            setState(() => _showPassword = !_showPassword),
                        onSubmitted: _registering ? null : (_) => _login(),
                      ),
                      if (_registering) ...[
                        const SizedBox(height: 12),
                        _passwordField(
                          controller: _confirmation,
                          label: 'Confirm password',
                          visible: _showConfirmation,
                          toggle: () => setState(
                            () => _showConfirmation = !_showConfirmation,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OptionalPersonalDetailsFields(
                          details: _details,
                          enabled: !_busy,
                          onChanged: (details) =>
                              setState(() => _details = details),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          context.tr('Choose your account type'),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        for (final (role, label, detail, icon) in const [
                          (
                            'BUYER',
                            'Buyer',
                            'Browse produce and place orders.',
                            Icons.shopping_basket_outlined,
                          ),
                          (
                            'FARMER',
                            'Farmer',
                            'List produce and manage orders.',
                            Icons.eco_outlined,
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _RoleOption(
                              label: context.tr(label),
                              detail: context.tr(detail),
                              icon: icon,
                              selected: _role == role,
                              onTap: _busy
                                  ? null
                                  : () => setState(() {
                                      _role = role;
                                      _error = null;
                                    }),
                            ),
                          ),
                      ],
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            context.tr(_error!),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy ? null : _login,
                          child: _busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _registering
                                      ? context.tr('Create account')
                                      : context.tr('Sign in'),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AuthLanguageButton extends StatelessWidget {
  const _AuthLanguageButton();

  @override
  Widget build(BuildContext context) {
    final language = FarmLanguage.of(context);
    final next = language.selected == FarmLocale.english
        ? FarmLocale.khmer
        : FarmLocale.english;
    return Tooltip(
      message: context.tr('Language'),
      child: FilledButton.tonal(
        onPressed: () => language.controller.select(next),
        child: Text(next.label),
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.detail,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Card(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon),
          title: Text(label),
          subtitle: Text(detail),
          trailing: Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
          ),
        ),
      ),
    );
  }
}
