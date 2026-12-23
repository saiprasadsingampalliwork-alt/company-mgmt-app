import 'package:flutter/material.dart';

import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../widgets/connects_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.admin,
    required this.onBack,
    required this.onSwitch,
  });

  final bool admin;
  final VoidCallback onBack;
  final VoidCallback onSwitch;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _userId;
  late final TextEditingController _password;
  bool _obscure = true;
  bool _busy = false;
  String? _userError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _userId = TextEditingController();
    _password = TextEditingController();
  }

  @override
  void dispose() {
    _userId.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = _userId.text.trim();
    final password = _password.text;
    setState(() {
      _userError = user.isEmpty
          ? (widget.admin ? 'Enter your email' : 'Enter your User ID')
          : null;
      _passwordError = password.isEmpty ? 'Enter your password' : null;
    });
    if (_userError != null || _passwordError != null) return;
    final localDemo = !widget.admin && password == 'welcome123';
    final useApi = !localDemo && (widget.admin ? user.contains('@') : true);
    if (!useApi) {
      AppScope.of(context)
          .signIn(admin: widget.admin, userId: user, password: password);
      return;
    }
    setState(() => _busy = true);
    final error = widget.admin
        ? await AppScope.of(context)
              .signInAdmin(email: user, password: password)
        : await AppScope.of(context)
              .signInStaff(userId: user, password: password);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _passwordError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    final short = MediaQuery.sizeOf(context).height < 700;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, short ? 8 : 28, 20, 16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: widget.onBack,
                icon: ConnectsIcon(Icons.arrow_back, color: colors.textPrimary),
              ),
            ),
            Center(
              child: _LogoMark(light: light, compact: short),
            ),
            const SizedBox(height: 14),
            Text(
              'CONNECTS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.admin ? 'Admin sign in' : 'Welcome Back',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.6,
                height: 1.15,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.admin
                  ? 'Manage all three companies from one place'
                  : 'Sign in to continue to your dashboard',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
            SizedBox(height: short ? 12 : 22),
            ConnectsCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConnectsTextField(
                    label: widget.admin ? 'Email' : 'User ID',
                    controller: _userId,
                    error: _userError,
                    onChanged: (_) => setState(() => _userError = null),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.admin
                        ? 'Use the admin User ID for Eswari Connects.'
                        : 'Your User ID was provided by your admin.',
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                  const SizedBox(height: 12),
                  ConnectsTextField(
                    label: 'Password',
                    controller: _password,
                    obscure: _obscure,
                    error: _passwordError,
                    onChanged: (_) => setState(() => _passwordError = null),
                    suffix: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: ConnectsIcon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConnectsButton(
                    label: _busy ? 'Signing in' : 'Sign In',
                    icon: Icons.arrow_forward,
                    iconAtEnd: true,
                    onPressed: _busy ? null : () => _submit(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!widget.admin)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConnectsIcon(Icons.info_outline, size: 16, color: colors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Need help logging in? Contact your admin to get your User ID and password.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: widget.onSwitch,
                child: Text(
                  widget.admin ? 'Staff / Manager sign in' : 'Admin sign in',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.light, required this.compact});

  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: light ? null : Border.all(color: colors.border),
        boxShadow: light
            ? const [
                BoxShadow(
                  color: Color(0x1414281E),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 10 : 16),
        child: ConnectsLogo(size: compact ? 28 : 36),
      ),
    );
  }
}
