import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:password_wallet/services/auth_service.dart';
import 'package:password_wallet/services/biometric_service.dart';
import 'package:password_wallet/services/lock_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = GetIt.I<AuthService>();
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    _animateIn();
    _initApp();
  }

  Future<void> _animateIn() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    setState(() => _opacity = 1.0);
  }

  Future<void> _initApp() async {
    await Future.delayed(const Duration(milliseconds: 800));

    final biometricService = GetIt.I<BiometricService>();
    final lockService = GetIt.I<LockService>();

    final hasPassword = await _authService.hasMasterPassword();
    if (!mounted) return;

    if (!hasPassword) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/master-password', (route) => false);
      return;
    }

    final supported = await biometricService.canUseBiometrics();
    final enabled = await _authService.isBiometricEnabled();

    if (enabled && supported) {
      final success = await lockService.tryBiometricUnlock(context);
      if (!mounted) return;

      if (success) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/home', (route) => false);
        return;
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 800),
              opacity: _opacity,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.16),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(
                        'assets/icon/icon.png',
                        width: 136,
                        height: 136,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Password Wallet',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text.rich(
                    TextSpan(
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        letterSpacing: -0.8,
                      ),
                      children: [
                        const TextSpan(text: 'Your passwords.\n'),
                        TextSpan(
                          text: 'Your rules.',
                          style: TextStyle(color: colors.primary),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 300,
                    child: Text(
                      'Private by design. Kept on your device.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 34),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
