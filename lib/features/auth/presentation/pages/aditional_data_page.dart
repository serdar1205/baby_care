import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:baby_care/features/auth/presentation/pages/register.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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
  final TextEditingController _addressController = TextEditingController(
    text: ' ',
  );
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _youngestChildAgeController =
      TextEditingController(text: ' ');

  Gender? _gender = Gender.female;
  Pregnant? _pregnant = Pregnant.no;

  /// 0 = no children, 1..4 = count, 5 = 5+
  int? _selectedChildrenCount;

  /// User's date of birth; age is derived from this on submit.
  DateTime? _selectedBirthday;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _fullNameController,
      _addressController,
      _phoneController,
      _youngestChildAgeController,
    ]) {
      c.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _youngestChildAgeController.dispose();
    super.dispose();
  }

  bool _validate() => _formKey.currentState?.validate() ?? false;

  bool _isDisableBtn() {
    if (_selectedBirthday == null) return true;
    return false;
  }

  static int _ageFromBirthday(DateTime birthday) {
    final now = DateTime.now();
    int age = now.year - birthday.year;
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }
    return age;
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final initial =
        _selectedBirthday ?? now.subtract(const Duration(days: 365 * 25));
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _BirthdayPickerSheet(
        initial: initial,
        minimumDate: DateTime(now.year - 70, 1, 1),
        maximumDate: now,
      ),
    );
    if (picked != null && mounted) setState(() => _selectedBirthday = picked);
  }

  // String? _intValidator(
  //   String? v, {
  //   String? emptyMsg,
  //   int? min,
  //   int? max,
  //   required AppLocalizations l10n,
  // }) {
  //   if (v == null || v.trim().isEmpty) return emptyMsg;
  //   final n = int.tryParse(v.trim());
  //   if (n == null) return l10n.validation_enter_number;
  //   if (min != null && n < min) return l10n.validation_min_value(min);
  //   if (max != null && n > max) return l10n.validation_max_value(max);
  //   return null;
  // }

  void _submit() {
    if (!_validate()) return;

    final request = RegisterRequest(
      fullName: widget.draft.fullName,
      phone: widget.draft.phone,
      password: widget.draft.password,
      age: _ageFromBirthday(_selectedBirthday!),
      gender: _gender == Gender.male ? "male" : "female",
      location: _addressController.text.trim(),
      childrenCount: _selectedChildrenCount ?? 0,
      youngestChildAgeMonths:
          (_selectedChildrenCount != null && _selectedChildrenCount! > 0)
          ? _youngestChildAgeController.text.trim()
          : null,
      isPregnant: _pregnant == Pregnant.yes,
    );

    context.read<AuthBloc>().add(RegisterEvent(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SplashBackground(
        child: SafeArea(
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

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.additional_data_title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.additional_data_subtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          l10n.field_age,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 10),

                      FormField<DateTime>(
                        initialValue: _selectedBirthday,
                        validator: (v) {
                          if (v == null) return l10n.field_birthday_hint;
                          final age = _ageFromBirthday(v);
                          if (age < 10) return l10n.validation_min_value(10);
                          if (age > 70) return l10n.validation_max_value(70);
                          return null;
                        },
                        builder: (field) {
                          return InkWell(
                            onTap: () async {
                              await _pickBirthday();
                              field.didChange(_selectedBirthday);
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                // labelText: l10n.field_age,
                                // labelStyle: const TextStyle(
                                //   fontWeight: FontWeight.w700,
                                //   fontSize: 19,
                                //   color: AppColors.textPrimary,
                                // ),
                                prefixIcon: Icon(
                                  Icons.cake,
                                  color: AppColors.primary,
                                ),
                                errorText: field.errorText,
                              ),
                              child: Text(
                                _selectedBirthday != null
                                    ? DateFormat.yMMMd(
                                        'ru',
                                      ).format(_selectedBirthday!)
                                    : l10n.field_birthday_hint,
                                style: TextStyle(
                                  color: _selectedBirthday != null
                                      ? null
                                      : Theme.of(context).hintColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          l10n.field_gender,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _CardBlock(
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
                        Align(
                          alignment: Alignment.centerLeft,

                          child: Text(
                            l10n.field_pregnant,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 19,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.start,
                          ),
                        ),
                      if (_gender == Gender.female) const SizedBox(height: 10),
                      if (_gender == Gender.female)
                        _CardBlock(
                          child: Row(
                            children: [
                              Expanded(
                                child: _RadioTile<Pregnant>(
                                  value: Pregnant.yes,
                                  groupValue: _pregnant,
                                  title: l10n.field_yes,
                                  onChanged: (v) =>
                                      setState(() => _pregnant = v),
                                ),
                              ),
                              Expanded(
                                child: _RadioTile<Pregnant>(
                                  value: Pregnant.no,
                                  groupValue: _pregnant,
                                  title: l10n.field_no,
                                  onChanged: (v) =>
                                      setState(() => _pregnant = v),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          l10n.field_children_count,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        value: _selectedChildrenCount,
                        decoration: InputDecoration(
                          // labelText: l10n.field_children_count,
                          // labelStyle: const TextStyle(
                          //   fontWeight: FontWeight.w700,
                          //   fontSize: 19,
                          //   color: AppColors.textPrimary,
                          // ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.family_restroom,
                            color: AppColors.primary,
                          ),
                        ),
                        hint: Text(
                          l10n.field_children_count,
                          style: TextStyle(fontSize: 14),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(l10n.children_count_none),
                            ),
                          ),
                          const DropdownMenuItem(
                            value: 1,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('1'),
                            ),
                          ),
                          const DropdownMenuItem(
                            value: 2,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('2'),
                            ),
                          ),
                          const DropdownMenuItem(
                            value: 3,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('3'),
                            ),
                          ),
                          const DropdownMenuItem(
                            value: 4,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('4'),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 5,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(l10n.children_count_5_plus),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() {
                            _selectedChildrenCount = v;
                            if (v == null || v == 0) {
                              _youngestChildAgeController.clear();
                            }
                          });
                        },
                        validator: (v) => v == null ? null : null,
                      ),
                      if (_selectedChildrenCount != null &&
                          _selectedChildrenCount! > 0) ...[
                        const SizedBox(height: 18),
                        _TextField(
                          controller: _youngestChildAgeController,
                          // label: l10n.field_youngest_child_age,
                          prefixIcon: Icons.child_care,
                          keyboardType: TextInputType.text,
                          // validator: (v) => _intValidator(
                          //   v,
                          //   emptyMsg: null,
                          //   min: 0,
                          //   max: 216,
                          //   l10n: l10n,
                          // ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          l10n.field_address,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _TextField(
                        controller: _addressController,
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
                              context.go(AppRoutes.home);
                              context.push(AppRoutes.subscription);
                            } else {
                              context.go(AppRoutes.home);
                            }
                          }

                          if (state is AuthFailure) {
                            final l10n = AppLocalizations.of(context)!;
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
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.error_connection,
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
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _TextField({
    required this.controller,
    required this.prefixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 19,
          color: AppColors.textPrimary,
        ),
        prefixIcon: Icon(prefixIcon, color: AppColors.primary),
      ),
      validator: validator,
    );
  }
}

class _CardBlock extends StatelessWidget {
  final Widget child;

  const _CardBlock({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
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
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BirthdayPickerSheet extends StatefulWidget {
  const _BirthdayPickerSheet({
    required this.initial,
    required this.minimumDate,
    required this.maximumDate,
  });

  final DateTime initial;
  final DateTime minimumDate;
  final DateTime maximumDate;

  @override
  State<_BirthdayPickerSheet> createState() => _BirthdayPickerSheetState();
}

class _BirthdayPickerSheetState extends State<_BirthdayPickerSheet> {
  late DateTime _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 220,
              child: Localizations.override(
                context: context,
                locale: const Locale('ru'),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: widget.initial,
                  minimumDate: widget.minimumDate,
                  maximumDate: widget.maximumDate,
                  onDateTimeChanged: (d) => setState(() => _current = d),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_current),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.auth_continue,
                    style: const TextStyle(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
