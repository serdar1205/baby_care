import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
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

    for (final c in [_fullNameController, _phoneController, _passwordController]) {
      c.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    for (final c in [_fullNameController, _phoneController, _passwordController]) {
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
    final phoneDigits =
    _phoneController.text.replaceAll(RegExp(r'\D'), '');

    return _fullNameController.text.trim().isEmpty ||
        phoneDigits.length != 11 ||
        _passwordController.text.trim().length < 6;
  }


  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final digits =
    _phoneController.text.replaceAll(RegExp(r'\D'), '');

    final draft = RegisterDraft(
      fullName: _fullNameController.text.trim(),
      phone: digits,
      password: _passwordController.text.trim(),
    );

    context.push(
      AppRoutes.additionalDataPage,
      extra: draft,
    );
  }



  // Validators
  String? _fullNameValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите имя и фамилию';
    if (v.trim().length < 3) return 'Слишком короткое имя';
    return null;
  }

  String? _phoneValidator(String? value) {
    if (value == null) return 'Введите номер телефона';

    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length != 11) {
      return 'Введите полный номер';
    }

    if (!digits.startsWith('993')) {
      return 'Неверный код страны';
    }

    return null;
  }


  String? _passwordValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите пароль';
    if (v.trim().length < 6) return 'Минимум 6 символов';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: SizedBox(
                    height: 62,
                    child: Center(
                      child: Text(
                        'Bäbejigmiň idegi',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Регистрация',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Заполните данные, чтобы продолжить',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // ФИО
                CustomTextField(
                  controller: _fullNameController,
                  label: 'Имя и фамилия',
                  prefixIcon: Icons.person,
                  validator: _fullNameValidator,
                ),
                const SizedBox(height: 16),

                // Телефон TM
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [_phoneFormatter],
                  decoration: const InputDecoration(
                    labelText: 'Телефон',
                    prefixIcon: Icon(Icons.phone, color: AppColors.primary),
                  ),
                  validator: _phoneValidator,
                  onTap: () {
                    // защищаем "+993 " от удаления
                    if (_phoneController.text.trim().isEmpty || _phoneController.text == '+993') {
                      _setCountryTM();
                    }
                    if (_phoneController.selection.baseOffset < 5) {
                      _phoneController.selection = TextSelection.collapsed(
                        offset: _phoneController.text.length,
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Пароль (show/hide)
                PasswordField(
                  controller: _passwordController,
                  validator: _passwordValidator,
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isButtonDisabled ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.buttonDisabled,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Продолжить',
                      style: TextStyle(
                        color: AppColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const _SignInPrompt(),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class RegisterDraft {
  final String fullName;
  final String phone;
  final String password;

  RegisterDraft({
    required this.fullName,
    required this.phone,
    required this.password,
  });
}


class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const PasswordField({super.key,
    required this.controller,
    this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.text,
      obscureText: _obscured,
      decoration: InputDecoration(
        labelText: 'Пароль',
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
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'У вас уже есть аккаунт? ',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        GestureDetector(
          onTap: () => context.go(AppRoutes.login),
          child: const Text(
            'Войти',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 14,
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


