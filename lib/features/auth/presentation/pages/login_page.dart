import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/design/app_spacing.dart';
import '../../../../app/environment/env_provider.dart';
import '../../../../app/localization/l10n_extensions.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/theme/typography_extensions.dart';
import '../../../../core/messaging/app_messenger.dart';
import '../../../../core/messaging/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/page_container.dart';
import '../auth_error_text.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // mock 登录接受任意合法邮箱；预填文档里的演示账号，避免每次手输。
    if (ref.read(envConfigProvider).enableMock) {
      _email.text = 'demo@example.com';
      _password.text = '123456';
    }
    // 带 autofillHints 的输入框在 Android 上会被系统自动聚焦并弹出键盘。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .login(_email.text.trim(), _password.text);
    if (!mounted) return;
    TextInput.finishAutofillContext(shouldSave: success);

    ref.read(appMessengerProvider).show(
          success ? context.l10n.loginSuccess : context.l10n.loginFailed,
          type: success ? AppSnackBarType.success : AppSnackBarType.error,
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    return AppGlassScaffold(
      backgroundGradient: context.gradients.auth,
      body: PageContainer(
        maxWidth: 420,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AppLogo(size: 88)),
                const SizedBox(height: AppSpacing.xl),
                AppGlassCard(
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthTextField(
                          controller: _email,
                          label: l10n.emailLabel,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final error = Validators.email(value ?? '');
                            return error == null
                                ? null
                                : localizedAuthError(error, l10n);
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AuthTextField(
                          controller: _password,
                          label: l10n.passwordLabel,
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          validator: (value) {
                            final error = Validators.password(value ?? '');
                            return error == null
                                ? null
                                : localizedAuthError(error, l10n);
                          },
                        ),
                        if (auth.errorMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            localizedAuthError(auth.errorMessage!, l10n),
                            textAlign: TextAlign.center,
                            style: context.typography.errorText,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        AuthSubmitButton(
                          label: l10n.login,
                          loading: auth.loading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.register),
                          child: Text(l10n.createAccountAction),
                        ),
                      ],
                    ),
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
}
