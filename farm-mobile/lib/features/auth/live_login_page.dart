import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/auth_repository.dart';
import '../../shared/widgets/farmz_brand.dart';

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

  bool _busy = false;
  bool _registering = false;
  String _role = 'BUYER';
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final password = _password.text;
      final response = _registering
          ? await widget.auth.register(email, password, _role)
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('FarmZ • LIVE'),
      actions: const [FarmLanguageMenu()],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FarmZMarketBanner(),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _registering
                            ? context.tr('Create your account')
                            : context.tr('Sign in to your account'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: context.tr('Email'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        onSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: context.tr('Password'),
                        ),
                      ),
                      if (_registering) const SizedBox(height: 12),
                      if (_registering)
                        DropdownButtonFormField<String>(
                          initialValue: _role,
                          decoration: InputDecoration(
                            labelText: context.tr('Account type'),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'BUYER',
                              child: Text(context.tr('Buyer')),
                            ),
                            DropdownMenuItem(
                              value: 'FARMER',
                              child: Text(context.tr('Farmer')),
                            ),
                          ],
                          onChanged: _busy
                              ? null
                              : (value) => setState(() => _role = value!),
                        ),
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
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _registering = !_registering;
                                _error = null;
                              }),
                        child: Text(
                          _registering
                              ? context.tr('Back to sign in')
                              : context.tr('Create an account'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          context.tr('LIVE MODE'),
                          textAlign: TextAlign.center,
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
