import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late final MaskTextInputFormatter _phoneFormatter;

  @override
  void initState() {
    super.initState();

    _phoneFormatter = MaskTextInputFormatter(
      mask: '+993 ## ## ## ##',
      filter: {'#': RegExp(r'\d')},
    );

    _setCountryTM();

    for (final c in [
      _fullNameController,
      _phoneController,
      _passwordController,
    ]) {
      c.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _fullNameController,
      _phoneController,
      _passwordController,
    ]) {
      c.removeListener(_onTextChanged);
      c.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _setCountryTM() {
    _phoneController.text = '+993 ';
    _phoneController.selection = TextSelection.collapsed(
      offset: _phoneController.text.length,
    );
  }

  bool get _isButtonDisabled {
    final phoneDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');

    return _fullNameController.text.trim().isEmpty ||
        phoneDigits.length != 11 ||
        _passwordController.text.trim().length < 6;
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    final allDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');

    final request = RegisterRequest(
      fullName: _fullNameController.text.trim(),
      phone: allDigits,
      password: _passwordController.text.trim(),
    );

    context.read<AuthBloc>().add(RegisterEvent(request: request));
  }

  String? _fullNameValidator(String? v, AppLocalizations l10n) {
    if (v == null || v.trim().isEmpty) return l10n.auth_enter_full_name;
    if (v.trim().length < 3) return l10n.validation_name_too_short;
    return null;
  }

  String? _phoneValidator(String? value, AppLocalizations l10n) {
    if (value == null) return l10n.auth_enter_phone;

    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length != 11) {
      return l10n.auth_enter_full_phone;
    }

    if (!digits.startsWith('993')) {
      return l10n.auth_invalid_country_code;
    }

    return null;
  }

  String? _passwordValidator(String? v, AppLocalizations l10n) {
    if (v == null || v.trim().isEmpty) return l10n.auth_enter_password;
    if (v.trim().length < 6) {
      return l10n.auth_password_six_digits;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SplashBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(vertical: 30),
                  //   child: SizedBox(
                  //     height: 62,
                  //     child: Center(
                  //       child: Text(
                  //         l10n.app_name,
                  //         style: Theme.of(context).textTheme.titleLarge,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                            return;
                          }
                          context.go(AppRoutes.home);
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 35),
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: 'Bäbejigimiň ',
                                style: TextStyle(color: AppColors.primaryDark),
                              ),
                              TextSpan(
                                text: 'idegi',
                                style: TextStyle(color: AppColors.accentPink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.auth_register,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.auth_register_subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomTextField(
                      controller: _fullNameController,
                      label: l10n.field_full_name,
                      prefixIcon: Icons.person,
                      validator: (v) => _fullNameValidator(v, l10n),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [_phoneFormatter],
                      decoration: InputDecoration(
                        labelText: l10n.field_phone,
                        prefixIcon: const Icon(
                          Icons.phone,
                          color: AppColors.primary,
                        ),
                      ),
                      validator: (v) => _phoneValidator(v, l10n),
                      onTap: () {
                        // защищаем "+993 " от удаления
                        if (_phoneController.text.trim().isEmpty ||
                            _phoneController.text == '+993') {
                          _setCountryTM();
                        }
                        if (_phoneController.selection.baseOffset < 5) {
                          _phoneController.selection = TextSelection.collapsed(
                            offset: _phoneController.text.length,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.auth_create_password,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.auth_password_six_digits,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: PasswordField(
                      controller: _passwordController,
                      validator: (v) => _passwordValidator(v, l10n),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is Authenticated) {
                          context.go(AppRoutes.subscriptionPayment);
                        }
                        if (state is AuthFailure) {
                          final l10nListener = AppLocalizations.of(context)!;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10nListener.authFailureMessage(
                                  errorType: state.errorType,
                                  detailMessage: state.message,
                                ),
                              ),
                            ),
                          );
                        }
                        if (state is AuthConnectionError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(context)!.error_connection,
                              ),
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;
                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: (_isButtonDisabled || isLoading)
                                ? null
                                : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              disabledBackgroundColor: AppColors.buttonDisabled,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    l10n.auth_create_account,
                                    style: const TextStyle(
                                      color: AppColors.textOnPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SignInPrompt(l10n: l10n),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const PasswordField({super.key, required this.controller, this.validator});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.text,
      obscureText: _obscured,
      decoration: InputDecoration(
        labelText: l10n.field_password,
        prefixIcon: const Icon(Icons.lock, color: AppColors.primary),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscured = !_obscured),
          icon: Icon(
            _obscured ? Icons.visibility_off : Icons.visibility,
            color: AppColors.primary,
          ),
        ),
      ),
      validator: widget.validator,
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.auth_already_have_account,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: 5),
        GestureDetector(
          onTap: () => context.go(AppRoutes.login),
          child: Text(
            l10n.auth_login,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final String? helperText;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.keyboardType,
    this.helperText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixIcon: Icon(prefixIcon, color: AppColors.primary),
      ),
      validator: validator,
    );
  }
}
