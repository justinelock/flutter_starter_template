import '../../../l10n/generated/app_localizations.dart';

/// 把校验器和 Mock 抛出的英文原文映射成当前语言文案。
String localizedAuthError(String message, AppLocalizations l10n) {
  if (message == 'Email is required') return l10n.emailRequired;
  if (message == 'Enter a valid email') return l10n.emailInvalid;
  if (message == 'Password is required') return l10n.passwordRequired;
  if (message == 'Password must be at least 6 characters') {
    return l10n.passwordMinLength;
  }
  if (message == 'Invalid credentials') return l10n.invalidCredentials;
  return l10n.genericError;
}
