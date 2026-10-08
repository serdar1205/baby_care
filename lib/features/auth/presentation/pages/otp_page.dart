import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/auth/presentation/auth_navigation.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({
    super.key,
    required this.phone,
    required this.delivery,
    this.deliveryMessage,
  });

  final String phone;
  final String delivery;
  final String? deliveryMessage;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  static const _codeLength = 4;

  final _codeController = TextEditingController();
  late String _delivery;
  late String? _deliveryMessage;

  @override
  void initState() {
    super.initState();
    _delivery = widget.delivery;
    _deliveryMessage = widget.deliveryMessage;
    _codeController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool get _canVerify => _codeController.text.length == _codeLength;

  void _verify() {
    if (!_canVerify) return;
    context.read<AuthBloc>().add(
      VerifyOtpEvent(phone: widget.phone, code: _codeController.text),
    );
  }

  void _resend() {
    context.read<AuthBloc>().add(RequestOtpEvent(widget.phone));
  }

  String _manualText(AppLocalizations l10n) {
    final message = _deliveryMessage;
    if (message != null && message.isNotEmpty) return message;
    return l10n.auth_otp_delivery_manual;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SplashBackground(
        child: SafeArea(
          child: AutofillGroup(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is Authenticated) {
                    goAfterOtpAuth(context, state);
                  }
                  if (state is OtpSent) {
                    setState(() {
                      _delivery = state.delivery;
                      _deliveryMessage = state.deliveryMessage;
                    });
                    if (state.isManual) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_manualText(l10n))),
                      );
                    }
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
                      SnackBar(content: Text(l10n.error_connection)),
                    );
                  }
                },
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton(
                                onPressed: () => context.pop(),
                                icon: const Icon(Icons.arrow_back),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.auth_otp_title,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.auth_otp_subtitle,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.phone,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_delivery == 'manual') ...[
                                const SizedBox(height: 16),
                                Text(
                                  _manualText(l10n),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 32),
                              TextField(
                                controller: _codeController,
                                keyboardType: TextInputType.number,
                                maxLength: _codeLength,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: InputDecoration(
                                  labelText: l10n.auth_otp_hint,
                                  counterText: '',
                                ),
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: (!_canVerify || isLoading)
                                      ? null
                                      : _verify,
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
                                          l10n.auth_otp_verify,
                                          style: const TextStyle(
                                            color: AppColors.textOnPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Center(
                                child: TextButton(
                                  onPressed: isLoading ? null : _resend,
                                  child: Text(l10n.auth_otp_resend),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
