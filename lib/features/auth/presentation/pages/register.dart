import 'package:baby_care/core/constants/payment_availability.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/core/utils/open_url.dart';
import 'package:baby_care/features/auth/application/registration_profile.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  final _youngestChildAgeController = TextEditingController();
  int? _childrenCount;
  String? _gender;
  bool? _isPregnant;
  var _submitted = false;

  @override
  void initState() {
    super.initState();
    _fullNameController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _fullNameController.removeListener(_onTextChanged);
    _fullNameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _youngestChildAgeController.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  bool get _isButtonDisabled => _fullNameController.text.trim().length < 3;

  String? _fullNameValidator(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.auth_enter_full_name;
    if (value.trim().length < 3) return l10n.validation_name_too_short;
    return null;
  }

  Future<void> _openLandingThenHome(BuildContext context) async {
    final opened = await openSubscriptionLanding(context);
    if (!context.mounted || !opened) return;
    context.go(AppRoutes.home);
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    _submitted = true;
    final cubit = context.read<ProfileCubit>();
    await cubit.completeRegistration(
      registrationUserFromForm(
        fullName: _fullNameController.text,
        ageText: _ageController.text,
        location: _locationController.text,
        gender: _gender,
        childrenCount: _childrenCount,
        youngestChildAgeMonths: _youngestChildAgeController.text,
        isPregnant: _isPregnant,
      ),
    );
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
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 35, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _BrandTitle(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.fill_information,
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
                        l10n.auth_fill_info_subtitle,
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
                    child: TextFormField(
                      controller: _fullNameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.field_full_name,
                        prefixIcon: const Icon(
                          Icons.person,
                          color: AppColors.primary,
                        ),
                      ),
                      validator: (value) => _fullNameValidator(value, l10n),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.field_age,
                        prefixIcon: const Icon(
                          Icons.cake,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: l10n.field_address,
                        prefixIcon: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<int>(
                      initialValue: _childrenCount,
                      decoration: InputDecoration(
                        labelText: l10n.field_children_count,
                        prefixIcon: const Icon(
                          Icons.family_restroom,
                          color: AppColors.primary,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(l10n.children_count_none),
                        ),
                        for (var i = 1; i <= 4; i++)
                          DropdownMenuItem(value: i, child: Text('$i')),
                        DropdownMenuItem(
                          value: 5,
                          child: Text(l10n.children_count_5_plus),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _childrenCount = value);
                      },
                    ),
                  ),
                  if (_childrenCount != null && _childrenCount! > 0) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextFormField(
                        controller: _youngestChildAgeController,
                        decoration: InputDecoration(
                          labelText: l10n.field_youngest_child_age,
                          prefixIcon: const Icon(
                            Icons.child_care,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _ChoiceCard(
                      title: l10n.field_gender,
                      child: RadioGroup<String>(
                        groupValue: _gender,
                        onChanged: (value) {
                          setState(() {
                            _gender = value;
                            if (_gender != 'female') _isPregnant = null;
                          });
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: RadioListTile<String>(
                                title: Text(l10n.field_male),
                                value: 'male',
                                activeColor: AppColors.primary,
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                title: Text(l10n.field_female),
                                value: 'female',
                                activeColor: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_gender == 'female') ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _ChoiceCard(
                        title: l10n.field_pregnant,
                        child: RadioGroup<bool>(
                          groupValue: _isPregnant,
                          onChanged: (value) {
                            setState(() => _isPregnant = value);
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: Text(l10n.field_yes),
                                  value: true,
                                  activeColor: AppColors.primary,
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: Text(l10n.field_no),
                                  value: false,
                                  activeColor: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: BlocConsumer<ProfileCubit, ProfileState>(
                      listener: (context, state) {
                        if (!_submitted) return;
                        if (state is ProfileLoaded) {
                          _submitted = false;
                          if (!PaymentAvailability.isPurchaseUiAllowed) {
                            context.go(AppRoutes.home);
                          } else {
                            _openLandingThenHome(context);
                          }
                        }
                        if (state is ProfileError) {
                          _submitted = false;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.errorForType(state.errorType)),
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        final isLoading = state is ProfileLoading;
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
                                    l10n.auth_continue,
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

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        children: [
          TextSpan(
            text: 'Balam ',
            style: TextStyle(color: AppColors.primaryDark),
          ),
          TextSpan(
            text: 'care',
            style: TextStyle(color: AppColors.accentPink),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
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
