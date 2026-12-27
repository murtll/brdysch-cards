import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/remote/api_client.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../../utils/web_redirect.dart';
import '../widgets/apple_ui.dart';
import '../widgets/brdysch_logo.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  late final TextEditingController _idUrlCtrl;
  late final TextEditingController _appUrlCtrl;
  late final TextEditingController _googleClientCtrl;

  bool _isRegister = false;
  bool _needsVerification = false;
  bool _busy = false;
  bool _showServerSettings = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _idUrlCtrl = TextEditingController(text: widget.controller.idBaseUrl);
    _appUrlCtrl = TextEditingController(text: widget.controller.appBaseUrl);
    _googleClientCtrl = TextEditingController(text: widget.controller.googleServerClientId);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    _codeCtrl.dispose();
    _idUrlCtrl.dispose();
    _appUrlCtrl.dispose();
    _googleClientCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveServerUrlsIfChanged() async {
    await widget.controller.updateServerSettings(
      idUrl: _idUrlCtrl.text,
      appUrl: _appUrlCtrl.text,
      googleClientId: _googleClientCtrl.text,
    );
  }

  Future<void> _webSso({bool register = false}) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await _saveServerUrlsIfChanged();
      redirectBrowserTo(widget.controller.buildWebSsoUrl(register: register));
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Could not open Brdysch ID: $e';
        });
      }
    }
  }

  Future<void> _checkWebSession() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await _saveServerUrlsIfChanged();
      final ok = await widget.controller.refreshWebSession();
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _info = 'No active Brdysch ID session found yet.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await _saveServerUrlsIfChanged();
      final email = _emailCtrl.text.trim();
      if (_needsVerification) {
        await widget.controller.verifyEmail(email, _codeCtrl.text.trim());
        if (mounted) Navigator.of(context).pop(true);
        return;
      }
      if (_isRegister) {
        await widget.controller.register(email, _nameCtrl.text.trim(), _passwordCtrl.text);
        setState(() {
          _needsVerification = true;
          _info = 'Verification code sent to $email';
        });
      } else {
        await widget.controller.loginWithPassword(email, _passwordCtrl.text);
        if (mounted) Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (e.code == 'email_not_verified') {
        setState(() {
          _needsVerification = true;
          _info = 'Enter the 6-digit verification code sent to your email.';
        });
      } else {
        setState(() => _error = e.message);
      }
    } catch (e, st) {
      debugPrint('Auth error: $e\n$st');
      setState(() => _error = 'Auth error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await _saveServerUrlsIfChanged();
      await widget.controller.signInWithGoogle();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (e.code != 'cancelled') setState(() => _error = e.message);
    } catch (e, st) {
      debugPrint('Google auth error: $e\n$st');
      setState(() => _error = 'Google sign-in failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brdysch ID', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BrdyschLogo(height: 20),
                        const SizedBox(width: 10),
                        Text(
                          _needsVerification
                              ? 'Verify email'
                              : _isRegister
                                  ? 'Create Brdysch ID'
                                  : 'Sign in with Brdysch ID',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sync your personal decks and receive words from your Brdysch boards.',
                      style: TextStyle(fontSize: 12, color: c.inkMuted),
                    ),
                    const SizedBox(height: 16),
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.dangerSoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.danger.withValues(alpha: 0.4)),
                        ),
                        child: Text(_error!, style: TextStyle(fontSize: 12, color: c.danger)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_info != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_info!, style: TextStyle(fontSize: 12, color: c.accentInk)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (kIsWeb) ...[
                      FilledButton.icon(
                        onPressed: _busy ? null : () => _webSso(),
                        icon: const Icon(LucideIcons.logIn, size: 16),
                        label: const Text('Continue with Brdysch ID'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _busy ? null : () => _webSso(register: true),
                        child: const Text('Create Brdysch ID account'),
                      ),
                      const SizedBox(height: 6),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        onPressed: _busy ? null : _checkWebSession,
                        child: Text(
                          _busy ? 'Checking session...' : 'Already signed in? Check session',
                          style: TextStyle(fontSize: 13, color: c.accent),
                        ),
                      ),
                    ] else if (_needsVerification) ...[
                      AppleField(
                        controller: _codeCtrl,
                        label: '6-digit code',
                        placeholder: '123456',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy ? 'Verifying...' : 'Verify & sign in'),
                      ),
                      const SizedBox(height: 8),
                      CupertinoButton(
                        onPressed: _busy
                            ? null
                            : () async {
                                try {
                                  await widget.controller.resendVerification(_emailCtrl.text.trim());
                                  setState(() => _info = 'A new code was sent.');
                                } catch (e) {
                                  setState(() => _error = e.toString());
                                }
                              },
                        child: const Text('Resend code', style: TextStyle(fontSize: 13)),
                      ),
                    ] else ...[
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _signInWithGoogle,
                        icon: const Icon(LucideIcons.logIn, size: 16),
                        label: const Text('Continue with Google'),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: Divider(color: c.line)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('or', style: TextStyle(fontSize: 11, color: c.inkFaint)),
                          ),
                          Expanded(child: Divider(color: c.line)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_isRegister) ...[
                        AppleField(controller: _nameCtrl, label: 'Name', placeholder: 'Your name'),
                        const SizedBox(height: 12),
                      ],
                      AppleField(
                        controller: _emailCtrl,
                        label: 'Email',
                        placeholder: 'name@example.com',
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                      ),
                      const SizedBox(height: 12),
                      AppleField(
                        controller: _passwordCtrl,
                        label: 'Password',
                        placeholder: '••••••••',
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy
                            ? 'Please wait...'
                            : _isRegister
                                ? 'Create account'
                                : 'Sign in'),
                      ),
                      const SizedBox(height: 6),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                  _isRegister = !_isRegister;
                                  _error = null;
                                }),
                        child: Text(
                          _isRegister ? 'Already have a Brdysch ID? Sign in' : 'New to Brdysch? Create account',
                          style: TextStyle(fontSize: 13, color: c.accent),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      onPressed: () => setState(() => _showServerSettings = !_showServerSettings),
                      child: Row(
                        children: [
                          Icon(LucideIcons.server, size: 13, color: c.inkMuted),
                          const SizedBox(width: 6),
                          Text('Server settings', style: TextStyle(fontSize: 12, color: c.inkMuted)),
                          const Spacer(),
                          Icon(
                            _showServerSettings ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                            size: 14,
                            color: c.inkMuted,
                          ),
                        ],
                      ),
                    ),
                    if (_showServerSettings) ...[
                      const SizedBox(height: 8),
                      AppleField(controller: _idUrlCtrl, label: 'Brdysch ID URL', autocorrect: false),
                      const SizedBox(height: 10),
                      AppleField(controller: _appUrlCtrl, label: 'Brdysch Cards API URL', autocorrect: false),
                      if (!kIsWeb) ...[
                        const SizedBox(height: 10),
                        AppleField(
                          controller: _googleClientCtrl,
                          label: 'Google Server Client ID (optional)',
                          autocorrect: false,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
