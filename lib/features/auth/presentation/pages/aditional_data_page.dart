import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/features/auth/presentation/pages/register.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum Gender { male, female }

enum Pregnant { yes, no }

class AdditionalDataPage extends StatefulWidget {
  const AdditionalDataPage({
    super.key,
    required this.draft,
    this.navigateToSubscriptionOnSuccess = false,
  });
  final RegisterDraft draft;
  final bool navigateToSubscriptionOnSuccess;

  @override
  State<AdditionalDataPage> createState() => _AdditionalDataPageState();
}

class _AdditionalDataPageState extends State<AdditionalDataPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _childrenCountController =
      TextEditingController();
  final TextEditingController _youngestChildAgeController =
      TextEditingController();

  Gender? _gender = Gender.female;
  Pregnant? _pregnant = Pregnant.no;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _fullNameController,
      _ageController,
      _addressController,
      _phoneController,
      _childrenCountController,
      _youngestChildAgeController,
    ]) {
      c.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _childrenCountController.dispose();
    _youngestChildAgeController.dispose();
    super.dispose();
  }

  bool _validate() => _formKey.currentState?.validate() ?? false;

  bool _isDisableBtn() {
    // обязательные (минимум): ФИО + телефон + возраст
    if (_ageController.text.trim().isEmpty) return true;
    return false;
  }

  String? _intValidator(
    String? v, {
    String? emptyMsg,
    int? min,
    int? max,
    required AppLocalizations l10n,
  }) {
    if (v == null || v.trim().isEmpty) return emptyMsg;
    final n = int.tryParse(v.trim());
    if (n == null) return l10n.validation_enter_number;
    if (min != null && n < min) return l10n.validation_min_value(min);
    if (max != null && n > max) return l10n.validation_max_value(max);
    return null;
  }

  void _submit() {
    if (!_validate()) return;

    final request = RegisterRequest(
      fullName: widget.draft.fullName,
      phone: widget.draft.phone,
      password: widget.draft.password,
      age: int.parse(_ageController.text.trim()),
      gender: _gender == Gender.male ? "male" : "female",
      location: _addressController.text.trim(),
      childrenCount: int.tryParse(_childrenCountController.text.trim()) ?? 0,
      youngestChildAgeMonths:
          int.tryParse(_youngestChildAgeController.text.trim()) ?? 0,
      isPregnant: _pregnant == Pregnant.yes,
    );

    context.read<AuthBloc>().add(RegisterEvent(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30.0),
                      child: SizedBox(
                        height: 62,
                        child: Center(
                          child: Text(
                            l10n.app_name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.additional_data_title,
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.additional_data_subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    _TextField(
                      controller: _ageController,
                      label: l10n.field_age,
                      prefixIcon: Icons.cake,
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(
                        v,
                        emptyMsg: l10n.field_age_empty_message,
                        min: 10,
                        max: 70,
                        l10n: l10n,
                      ),
                    ),

                    const SizedBox(height: 16),
                    _CardBlock(
                      title: l10n.field_gender,
                      child: Row(
                        children: [
                          Expanded(
                            child: _RadioTile<Gender>(
                              value: Gender.female,
                              groupValue: _gender,
                              title: l10n.field_female,
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ),
                          Expanded(
                            child: _RadioTile<Gender>(
                              value: Gender.male,
                              groupValue: _gender,
                              title: l10n.field_male,
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_gender == Gender.female) const SizedBox(height: 12),
                    if (_gender == Gender.female)
                      _CardBlock(
                        title: l10n.field_pregnant,
                        child: Row(
                          children: [
                            Expanded(
                              child: _RadioTile<Pregnant>(
                                value: Pregnant.yes,
                                groupValue: _pregnant,
                                title: l10n.field_yes,
                                onChanged: (v) => setState(() => _pregnant = v),
                              ),
                            ),
                            Expanded(
                              child: _RadioTile<Pregnant>(
                                value: Pregnant.no,
                                groupValue: _pregnant,
                                title: l10n.field_no,
                                onChanged: (v) => setState(() => _pregnant = v),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),
                    _TextField(
                      controller: _childrenCountController,
                      label: l10n.field_children_count,
                      prefixIcon: Icons.family_restroom,
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(
                        v,
                        emptyMsg: null,
                        min: 0,
                        max: 10,
                        l10n: l10n,
                      ),
                    ),
                    const SizedBox(height: 18),

                    _TextField(
                      controller: _youngestChildAgeController,
                      label: l10n.field_youngest_child_age,
                      prefixIcon: Icons.child_care,
                      keyboardType: TextInputType.number,
                      validator: (v) => _intValidator(
                        v,
                        emptyMsg: null,
                        min: 0,
                        max: 216,
                        l10n: l10n,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _TextField(
                      controller: _addressController,
                      label: l10n.field_address,
                      prefixIcon: Icons.location_on,
                      validator: (v) {
                        // можно сделать обязательным — если нужно, замените на required
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is Authenticated) {
                          if (widget.navigateToSubscriptionOnSuccess) {
                            context.go(AppRoutes.subscription);
                          } else {
                            context.go(AppRoutes.home);
                          }
                        }

                        if (state is AuthFailure) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(context)!.error_message,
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
                            onPressed: (_isDisableBtn() || isLoading)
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

                    const SizedBox(height: 16),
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

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final String? helperText;
  final String? Function(String?)? validator;

  const _TextField({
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

class _CardBlock extends StatelessWidget {
  final String title;
  final Widget child;

  const _CardBlock({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _RadioTile<T> extends StatelessWidget {
  final T value;
  final T? groupValue;
  final String title;
  final ValueChanged<T?> onChanged;

  const _RadioTile({
    required this.value,
    required this.groupValue,
    required this.title,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(value),
      child: Row(
        children: [
          Radio<T>(
            value: value,
            groupValue: groupValue,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
