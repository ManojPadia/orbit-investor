import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/dev/dev_tools.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../domain/entities/session.dart';
import '../login_validation_messages.dart';
import '../providers/login_controller.dart';
import '../providers/session_controller.dart';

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

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // LGN-08: the form scrolls instead of overflowing when the
            // keyboard is open.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxxl,
              vertical: AppSpacing.huge,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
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
                      const SizedBox(height: AppSpacing.huge),
                      Text(
                        AppStrings.loginTitle,
                        style: AppTextStyles.headline,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppStrings.loginSubtitle,
                        style: AppTextStyles.bodySecondary,
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      if (state.errorMessage != null)
                        _Banner(
                          message: state.errorMessage!,
                          isError: true,
                        )
                      else if (sessionExpired)
                        const _Banner(
                          message: AppStrings.errorSessionExpired,
                          isError: false,
                        ),
                      TextFormField(
                        key: AppKeys.loginUsername,
                        controller: _username,
                        enabled: !busy,
                        decoration: const InputDecoration(
                          labelText: AppStrings.usernameLabel,
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: const [AutofillHints.username],
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            AppConstants.usernameInputCap,
                          ),
                        ],
                        validator: LoginFormValidators.username,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      TextFormField(
                        key: AppKeys.loginPassword,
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
                            AppConstants.passwordInputCap,
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: AppStrings.passwordLabel,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            key: AppKeys.loginTogglePassword,
                            tooltip: state.obscurePassword
                                ? AppStrings.showPassword
                                : AppStrings.hidePassword,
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
                        validator: LoginFormValidators.password,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      FilledButton(
                        key: AppKeys.loginSubmit,
                        onPressed: busy ? null : _submit,
                        child: busy
                            ? const SizedBox(
                                height: AppSizes.inlineSpinner,
                                width: AppSizes.inlineSpinner,
                                child: CircularProgressIndicator(
                                  strokeWidth: AppSizes.inlineSpinnerStroke,
                                  color: AppColors.onNavy,
                                  semanticsLabel: AppStrings.loggingIn,
                                ),
                              )
                            : const Text(AppStrings.loginButton),
                      ),
                      if (devToolsEnabled) ...[
                        const SizedBox(height: AppSpacing.xxxl),
                        Text(
                          AppStrings.loginDemoHint,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.captionSecondary,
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

class _Brand extends ConsumerWidget {
  const _Brand();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        GestureDetector(
          onLongPress: () => ref.read(devToolsLauncherProvider)(context),
          child: Container(
            width: AppSizes.brandLogo,
            height: AppSizes.brandLogo,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, AppColors.blue],
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Icon(Icons.trending_up, color: AppColors.onNavy),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.brandName,
                style: AppTextStyles.brand,
              ),
              Text(
                AppStrings.brandTagline,
                style: AppTextStyles.captionSecondary,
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
      key: AppKeys.loginBanner,
      margin: const EdgeInsets.only(bottom: AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppOpacity.subtleTint),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: AppOpacity.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: color,
            size: AppSizes.iconMd,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: AppTextStyles.body.copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
