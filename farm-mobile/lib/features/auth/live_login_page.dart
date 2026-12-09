import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';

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
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.auth.login(
        _email.text.trim(),
        _password.text,
      );
      final role =
          (response['role'] ??
                  response['user']?['role'] ??
                  response['userRole'])
              ?.toString();
      if (role == null || role.isEmpty) {
        throw const FormatException('Login response has no authenticated role');
      }
      widget.onAuthenticated(role);
    } on DioException catch (error) {
      setState(
        () => _error = error.response?.statusCode == 401
            ? 'Email or password is incorrect.'
            : 'Unable to connect to the service.',
      );
    } on FormatException catch (_) {
      setState(
        () => _error = 'Login response is missing the authenticated role.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AgriLink • LIVE')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sign in to your account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                onSubmitted: (_) => _login(),
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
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
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign in'),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  'LIVE MODE • Connected to configured API',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
