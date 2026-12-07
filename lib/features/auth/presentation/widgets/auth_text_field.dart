import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../../app/design/app_spacing.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/theme/typography_extensions.dart';

/// 认证表单输入框：样式来自 [AppTypographyTokens]，触摸无彩色光晕。
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final typography = context.typography;

    return FormField<String>(
      initialValue: controller.text,
      validator: validator,
      builder: (field) {
        final input = obscureText
            ? GlassPasswordField(
                controller: controller,
                placeholder: label,
                placeholderStyle: typography.inputPlaceholder,
                textStyle: typography.inputText,
                onChanged: field.didChange,
                onSubmitted: onSubmitted,
                textInputAction: textInputAction,
                autofillHints: autofillHints,
                settings: glass.surfaceSettings,
                interactionBehavior: GlassInteractionBehavior.scaleOnly,
              )
            : GlassTextField(
                controller: controller,
                placeholder: label,
                placeholderStyle: typography.inputPlaceholder,
                textStyle: typography.inputText,
                keyboardType: keyboardType ?? TextInputType.text,
                textInputAction: textInputAction,
                autofillHints: autofillHints,
                onSubmitted: onSubmitted,
                onChanged: field.didChange,
                settings: glass.surfaceSettings,
                interactionBehavior: GlassInteractionBehavior.scaleOnly,
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            input,
            if (field.errorText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(field.errorText!, style: typography.errorText),
            ],
          ],
        );
      },
    );
  }
}
