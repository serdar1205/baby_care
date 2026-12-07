import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/language_toggle.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/auth/presentation/auth_navigation.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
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
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onTextChanged);
    _phoneController.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _setCountryTM() {
    _phoneController.text = '+993 ';
    _phoneController.selection = TextSelection.collapsed(
      offset: _phoneController.text.length,
    );
  }

  String? _phoneValidator(String? value, AppLocalizations l10n) {
    if (value == null) return l10n.auth_enter_phone;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 11) return l10n.auth_enter_full_phone;
    if (!digits.startsWith('993')) return l10n.auth_invalid_country_code;
    return null;
  }

  bool get _isButtonDisabled {
    final phoneDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    return phoneDigits.length != 11;
  }

  String get _e164Phone {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    return '+$digits';
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    context.read<AuthBloc>().add(RequestOtpEvent(_e164Phone));
  }

  void _openOtp(OtpSent state) {
    final uri = Uri(
      path: AppRoutes.otp,
      queryParameters: {
        'phone': state.phone,
        'delivery': state.delivery,
        if (state.deliveryMessage != null && state.deliveryMessage!.isNotEmpty)
          'message': state.deliveryMessage,
      },
    );
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () {
              if (!context.mounted) return;
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.auth_login,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.auth_otp_phone_subtitle,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.profile_language,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const LanguageToggle(),
                            const SizedBox(height: 28),
                            TextFormField(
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
                                if (_phoneController.text.trim().isEmpty ||
                                    _phoneController.text == '+993') {
                                  _setCountryTM();
                                }
                                if (_phoneController.selection.baseOffset < 5) {
                                  _phoneController.selection =
                                      TextSelection.collapsed(
                                        offset: _phoneController.text.length,
                                      );
                                }
                              },
                            ),
                            const SizedBox(height: 22),
                            BlocConsumer<AuthBloc, AuthState>(
                              listener: (context, state) {
                                if (state is Authenticated &&
                                    ModalRoute.of(context)?.isCurrent == true) {
                                  goAfterOtpAuth(context, state);
                                }
                                if (state is OtpSent &&
                                    ModalRoute.of(context)?.isCurrent == true) {
                                  _openOtp(state);
                                }
                                if (state is AuthFailure) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        l10n.authFailureMessage(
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
                                      content: Text(l10n.error_connection),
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
                                      disabledBackgroundColor:
                                          AppColors.buttonDisabled,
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
                                            l10n.auth_send_code,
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
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
