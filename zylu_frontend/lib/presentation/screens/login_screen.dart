import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../controllers/auth_controller.dart';

/// Sanctum sign-in screen styled with the ionio.ai ink/gold capsule palette.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailCtrl = TextEditingController(
    text: AppConstants.demoEmailHint,
  );
  final TextEditingController _passwordCtrl = TextEditingController(
    text: AppConstants.demoPasswordHint,
  );
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final theme = Theme.of(context);
    final b = theme.brightness;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.ionioGold.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.ionioGold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const HugeIcon(
                      icon: HugeIcons.strokeRoundedUserGroup,
                      color: AppColors.ionioGold,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    TrKeys.appName.tr,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TrKeys.tagline.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: <Widget>[
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textAlignVertical: TextAlignVertical.center,
                            style: AppTextStyles.inputText,
                            strutStyle: AppTextStyles.inputStrut,
                            cursorHeight: AppTextStyles.inputCursorHeight,
                            decoration: InputDecoration(
                              labelText: TrKeys.email.tr,
                              prefixIcon: Center(
                                widthFactor: 1,
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedMail01,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: _obscure,
                            textAlignVertical: TextAlignVertical.center,
                            style: AppTextStyles.inputText,
                            strutStyle: AppTextStyles.inputStrut,
                            cursorHeight: AppTextStyles.inputCursorHeight,
                            decoration: InputDecoration(
                              labelText: TrKeys.password.tr,
                              prefixIcon: Center(
                                widthFactor: 1,
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedLockPassword,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 18,
                                ),
                              ),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: HugeIcon(
                                  icon: _obscure
                                      ? HugeIcons.strokeRoundedView
                                      : HugeIcons.strokeRoundedViewOff,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          Obx(() {
                            if (auth.errorMessage.value.isEmpty) {
                              return const SizedBox(height: 18);
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                auth.errorMessage.value,
                                style: TextStyle(
                                  color: AppColors.dangerFor(b),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }),
                          Obx(
                            () => SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: auth.isLoading.value
                                    ? null
                                    : () => auth.signIn(
                                        email: _emailCtrl.text,
                                        password: _passwordCtrl.text,
                                      ),
                                child: auth.isLoading.value
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(TrKeys.login.tr),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            TrKeys.demoHint.tr,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
