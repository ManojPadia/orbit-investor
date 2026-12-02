import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dev/dev_settings_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../application/login_controller.dart';
import '../application/session_controller.dart';
import '../domain/login_validators.dart';
import '../domain/session.dart';

/// SCR-01. Navigation after a successful login is done by the router's
/// auth redirect, which *replaces* the stack so Back cannot return here.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = ref.read(loginControllerProvider.notifier);
    if (ref.read(loginControllerProvider).isSubmitting) return;
    controller.dismissError();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final outcome = await controller.submit(
      username: _username.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (outcome == LoginOutcome.invalidCredentials) {
      // LGN-05: keep the username, clear the password.
      _password.clear();
      _passwordFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);
    final sessionExpired = switch (ref.watch(sessionControllerProvider)) {
      Unauthenticated(:final sessionExpired) => sessionExpired,
      Authenticated() => false,
    };
    final busy = state.isSubmitting;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // LGN-08: the form scrolls instead of overflowing when the
            // keyboard is open.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  // Errors appear on submit, then clear as soon as the user
                  // fixes the field.
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Brand(),
                      const SizedBox(height: 32),
                      Text(
                        'Welcome back',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Log in to track your mutual fund investments.',
                        style: text.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      if (state.errorMessage != null)
                        _Banner(
                          message: state.errorMessage!,
                          isError: true,
                        )
                      else if (sessionExpired)
                        const _Banner(
                          message:
                              'Your session has expired. Please log in again.',
                          isError: false,
                        ),
                      TextFormField(
                        key: const Key('login_username'),
                        controller: _username,
                        enabled: !busy,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: const [AutofillHints.username],
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            LoginValidators.usernameInputCap,
                          ),
                        ],
                        validator: LoginValidators.username,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('login_password'),
                        controller: _password,
                        focusNode: _passwordFocus,
                        enabled: !busy,
                        obscureText: state.obscurePassword,
                        autocorrect: false,
                        enableSuggestions: false,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            LoginValidators.passwordInputCap,
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            key: const Key('login_toggle_password'),
                            tooltip: state.obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              state.obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: ref
                                .read(loginControllerProvider.notifier)
                                .togglePasswordVisibility,
                          ),
                        ),
                        validator: LoginValidators.password,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('login_submit'),
                        onPressed: busy ? null : _submit,
                        child: busy
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                  semanticsLabel: 'Logging in',
                                ),
                              )
                            : const Text('Log in'),
                      ),
                      if (devToolsEnabled) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Demo: demo.investor / Demo@1234\n'
                          'Long-press the logo for developer settings.',
                          textAlign: TextAlign.center,
                          style: text.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onLongPress: () => showDevSettings(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, AppColors.blue],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.trending_up, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orbit Mutual Fund',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
              ),
              Text(
                'Investor',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.loss : AppColors.blue;
    return Container(
      key: const Key('login_banner'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(message, style: TextStyle(color: color)),
            ),
          ),
        ],
      ),
    );
  }
}
