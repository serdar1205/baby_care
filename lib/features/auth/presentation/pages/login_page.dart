import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:baby_care/features/auth/presentation/pages/register.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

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

    _phoneController.addListener(_onTextChanged);
    _passwordController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onTextChanged);
    _passwordController.removeListener(_onTextChanged);
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _setCountryTM() {
    _phoneController.text = '+993 ';
    _phoneController.selection = TextSelection.collapsed(
      offset: _phoneController.text.length,
    );
  }

  // String? _phoneValidator(String? value) {
  //   if (value == null || value.trim().isEmpty) return 'Введите номер телефона';
  //
  //   final digits = value.replaceAll(RegExp(r'\D'), '');
  //   if (digits.length != 11) return 'Введите полный номер';
  //   if (!digits.startsWith('993')) return 'Неверный код страны';
  //
  //   return null;
  // }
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

  bool get _isButtonDisabled {
    final phoneDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    return phoneDigits.length != 11 || _passwordController.text.trim().isEmpty;
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');

    final req = LoginRequest(
      phone: digits,
      password: _passwordController.text.trim(),
    );

    context.read<AuthBloc>().add(
      LogInEvent(req),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(vertical: 30.0),
                    //   child: SvgPicture.asset(
                    //     ImageAssets.appIcon,
                    //     width: 170,
                    //     fit: BoxFit.contain,
                    //     alignment: Alignment.center,
                    //   ),
                    // ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Войти',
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
                        'Войдите в систему, чтобы продолжить работу',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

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

                    const SizedBox(height: 16),

                    PasswordField(
                      controller: _passwordController,
                      validator: _passwordValidator,
                    ),

                    const SizedBox(height: 22),

                    BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is Authenticated) {
                          context.go(AppRoutes.home);
                        }

                        if (state is AuthFailure) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.error)),
                          );
                        }

                        if (state is AuthConnectionError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Нет подключения к интернету')),
                          );
                        }
                      },
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;

                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: (_isButtonDisabled || isLoading) ? null : _submit,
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
                                : const Text(
                              'Войти',
                              style: TextStyle(
                                color: AppColors.textOnPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      },
                    ),


                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () => context.go(AppRoutes.register),
                      child: const Text(
                        'Регистрация',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



