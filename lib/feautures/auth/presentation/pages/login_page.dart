import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isVisible = true;
  bool remember = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool validate() {
    bool isValid = _formKey.currentState?.validate() ?? false;

    return isValid;
  }

  @override
  void initState() {
    super.initState();

    _emailController.addListener(_onTextChanged);
    _passwordController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool isDisableBtn() {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      return true;
    } else {
      return false;
    }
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30.0),
                      child:
                      SvgPicture.asset(
                        ImageAssets.appIcon,
                        width: 170,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      )

                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Войти',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Войдите в систему, чтобы продолжить работу',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    _EmailField(controller: _emailController),
                    const SizedBox(height: 16),
                    _PasswordField(controller: _passwordController),
                    const SizedBox(height: 16),
                    const SizedBox(height: 20),
                    // BlocConsumer<AuthBloc, AuthState>(
                    //   listener: (context, state) {
                    //     if (state is Authenticated) {
                    //       toastification.show(
                    //         context: context,
                    //         title: Text(AppStrings.loggedSuccessfully),
                    //         type: ToastificationType.success,
                    //         icon: const Icon(Icons.check_rounded),
                    //         autoCloseDuration: const Duration(seconds: 3),
                    //       );
                    //       context.read<CurrentCompanyCubit>().loadCompany();
                    //
                    //       context.go(AppRoutes.orderPage);
                    //     } else if (state is AuthConnectionError) {
                    //       toastification.show(
                    //         context: context,
                    //         title: Text(AppStrings.noInternet),
                    //         type: ToastificationType.error,
                    //         icon: const Icon(Icons.close_rounded),
                    //         autoCloseDuration: const Duration(seconds: 5),
                    //       );
                    //     } else if (state is AuthFailure) {
                    //       toastification.show(
                    //         context: context,
                    //         title: Text(state.error),
                    //         type: ToastificationType.error,
                    //         icon: const Icon(Icons.close_rounded),
                    //         autoCloseDuration: const Duration(seconds: 5),
                    //       );
                    //     }
                    //   },
                    //   builder: (context, state) {
                    //     print('state -- $state');
                    //     return MainButton(
                    //       buttonTile: AppStrings.login,
                    //       onPressed: () {
                    //         final email = _emailController.text;
                    //         final password = _passwordController.text;
                    //
                    //         if (validate()) {
                    //           context.read<AuthBloc>().add(
                    //             LogInEvent(
                    //               LoginParams(email: email, password: password),
                    //               remember,
                    //             ),
                    //           );
                    //         }
                    //       },
                    //
                    //       isDisable: isDisableBtn(),
                    //       isLoading: state is AuthLoading,
                    //     );
                    //   },
                    // ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        // TODO: navigate to login
                        context.go(AppRoutes.register);
                      },
                      child: const Text(
                        'Registerasiya',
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

class _EmailField extends StatelessWidget {
  final TextEditingController controller;

  const _EmailField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: 'Введите ваш email',
        prefixIcon: const Icon(Icons.email, color: AppColors.primary),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Пожалуйста, введите ваш email';
        }
        final emailRegExp = RegExp(
          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$',
        );
        if (!emailRegExp.hasMatch(value)) {
          return 'Пожалуйста, введите корректный email';
        }
        return null;
      },
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;

  const _PasswordField({required this.controller});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _isObscured,
      decoration: InputDecoration(
        labelText: 'Введите пароль',
        prefixIcon: const Icon(Icons.lock, color: AppColors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            _isObscured ? Icons.visibility_off : Icons.visibility,
            color: AppColors.primary,
          ),
          onPressed: () {
            setState(() {
              _isObscured = !_isObscured;
            });
          },
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Пожалуйста, введите пароль';
        }
        if (value.length < 6) {
          return 'Пароль должен быть не менее 6 символов';
        }
        return null;
      },
    );
  }
}

