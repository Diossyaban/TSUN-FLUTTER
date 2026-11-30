import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_effects.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/input_glass.dart';
import '../../../core/widgets/primary_button.dart';
import 'auth_controller.dart';
import 'widgets/brand_lockup.dart';

/// §4.2 — visual language of `login.html`, process of `login.php`.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      await showAppDialog(
        context,
        title: 'Login Failed',
        message: 'Masukkan alamat email yang valid.',
        isError: true,
      );
      return;
    }
    if (_password.text.isEmpty) {
      await showAppDialog(
        context,
        title: 'Login Failed',
        message: 'Password tidak boleh kosong.',
        isError: true,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .login(email: email, password: _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      context.go('/dashboard');
      return;
    }
    final message =
        ref.read(authControllerProvider).error ?? 'Invalid email or password.';
    await showAppDialog(
      context,
      title: 'Login Failed',
      message: message,
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -160,
              left: -150,
              child: RepaintBoundary(
                child: _LoginOrb(size: 420, color: AppColors.plumAlpha(0.18)),
              ),
            ),
            Positioned(
              bottom: -180,
              right: -150,
              child: RepaintBoundary(
                child: _LoginOrb(size: 440, color: AppColors.plumAlpha(0.22)),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + insets * 0.2),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(30, 40, 30, 30),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(38),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0x8CFFFFFF), Color(0x26FFFFFF)],
                        ),
                        border: Border.all(color: AppColors.borderStrong),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const BrandLockup(
                            subtitleColor: Color(0xFF6E6872),
                          ),
                          const SizedBox(height: 32),
                          InputGlass(
                            controller: _email,
                            hint: 'Email',
                            icon: FontAwesomeIcons.envelope,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            onSubmitted: (_) => _passwordFocus.requestFocus(),
                            fill: const Color(0x40FFFFFF),
                          ),
                          const SizedBox(height: 14),
                          InputGlass(
                            controller: _password,
                            hint: 'Password',
                            icon: FontAwesomeIcons.lock,
                            obscureText: _obscure,
                            focusNode: _passwordFocus,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => _submit(),
                            fill: const Color(0x40FFFFFF),
                            suffix: IconButton(
                              splashRadius: 18,
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                                color: const Color(0xFF857D8B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          PrimaryButton(
                            label: 'Login',
                            icon: FontAwesomeIcons.rightToBracket,
                            height: 58,
                            radius: 22,
                            loading: _loading,
                            textStyle: AppText.buttonLogin,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 26),
                          Text(
                            AppConfig.company,
                            textAlign: TextAlign.center,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: const Color(0xFF7B7382),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConfig.appVersion,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: const Color(0xFF7B7382),
                            ),
                          ),
                          if (AppConfig.demoMode) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Mode demo — identitas mengikuti email yang dimasukkan.',
                              textAlign: TextAlign.center,
                              style: AppText.caption.copyWith(
                                fontSize: 11,
                                color: const Color(0xFF8B8590),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginOrb extends StatelessWidget {
  const _LoginOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(
        sigmaX: AppEffects.orbSigma(70),
        sigmaY: AppEffects.orbSigma(70),
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
