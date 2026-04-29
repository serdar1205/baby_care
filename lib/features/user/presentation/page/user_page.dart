import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  bool _isEditing = false;
  bool _isSaving = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _childrenCountController =
      TextEditingController();
  final TextEditingController _youngestChildAgeController =
      TextEditingController();

  String? _gender;
  bool? _isPregnant;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().load();
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _ageController.dispose();
    _childrenCountController.dispose();
    _youngestChildAgeController.dispose();
    super.dispose();
  }

  void _startEditing(UserModel user) {
    _fullNameController.text = user.fullName ?? '';
    _phoneController.text = user.phone ?? '';
    _emailController.text = user.email ?? '';
    _locationController.text = user.location ?? '';
    _ageController.text = user.age?.toString() ?? '';
    _childrenCountController.text = user.childrenCount?.toString() ?? '';
    _youngestChildAgeController.text = user.youngestChildAgeMonths ?? '';
    _gender = user.gender;
    _isPregnant = user.isPregnant;
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    setState(() => _isEditing = false);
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

  UserModel _buildUserFromForm(UserModel current) {
    final age = int.tryParse(_ageController.text.trim());
    final childrenCount = int.tryParse(_childrenCountController.text.trim());
    final youngestText = _youngestChildAgeController.text.trim();
    final youngest = youngestText.isEmpty ? null : youngestText;

    return current.copyWith(
      fullName: _fullNameController.text.trim().isEmpty
          ? null
          : _fullNameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      age: age,
      gender: _gender,
      childrenCount: childrenCount,
      youngestChildAgeMonths: (childrenCount != null && childrenCount > 0)
          ? (youngest ?? '')
          : '',
      isPregnant: _gender == 'female' ? _isPregnant : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileError) {
          _isSaving = false;
          final msg = state.errorType != null
              ? l10n.errorForType(state.errorType)
              : l10n.error_load_profile;

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        }

        if (state is ProfileLoaded &&
            !state.isUpdating &&
            _isSaving &&
            mounted) {
          _isSaving = false;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.profile_updated)));
          setState(() => _isEditing = false);
        }
      },
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () async {
            context.read<ProfileCubit>().load();
          },
          child: SplashBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.user_page_title),
                actions: [
                  if (state is ProfileLoaded && !_isEditing)
                    TextButton(
                      onPressed: () => _startEditing(state.user),
                      child: Text(l10n.edit),
                    ),
                ],
              ),
              body: _body(context, state),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ProfileState state) {
    if (state is ProfileLoading || state is ProfileInitial) {
      return const ShimmerProfilePlaceholder();
    }

    if (state is ProfileLoaded) {
      final u = state.user;
      final l10n = AppLocalizations.of(context)!;

      if (_isEditing) {
        return _buildEditForm(context, u, l10n, state.isUpdating);
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            children: [
              _InfoRow(l10n.user_full_name, u.fullName ?? l10n.user_dash),
              _InfoRow(l10n.user_phone, u.phone ?? l10n.user_dash),
              _InfoRow(l10n.user_email, u.email ?? l10n.user_dash),
              _InfoRow(l10n.user_address, u.location ?? l10n.user_dash),
              _InfoRow(l10n.field_age, u.age?.toString() ?? l10n.user_dash),
              _InfoRow(
                l10n.user_children,
                u.childrenCount?.toString() ?? l10n.user_dash,
              ),
              _InfoRow(
                l10n.user_youngest_age,
                (u.youngestChildAgeMonths != null &&
                        u.youngestChildAgeMonths!.isNotEmpty)
                    ? u.youngestChildAgeMonths!
                    : l10n.user_dash,
              ),
              _InfoRow(l10n.user_gender, _genderText(l10n, u.gender)),
              if (u.gender == 'female')
                _InfoRow(
                  l10n.user_pregnant,
                  u.isPregnant == null
                      ? l10n.user_dash
                      : (u.isPregnant! ? l10n.field_yes : l10n.field_no),
                ),
            ],
          ),
        ],
      );
    }

    if (state is ProfileError) {
      final l10n = AppLocalizations.of(context)!;
      final text = state.errorType != null
          ? l10n.errorForType(state.errorType)
          : l10n.error_load_profile;
      return Center(child: Text(text));
    }

    return const SizedBox.shrink();
  }

  Widget _buildEditForm(
    BuildContext context,
    UserModel user,
    AppLocalizations l10n,
    bool isUpdating,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _fullNameController,
              decoration: InputDecoration(
                labelText: l10n.field_full_name,
                prefixIcon: const Icon(Icons.person, color: AppColors.primary),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l10n.validation_name_too_short;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: l10n.user_phone,
                prefixIcon: const Icon(Icons.phone, color: AppColors.primary),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l10n.validation_phone_required;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: l10n.user_email,
                prefixIcon: const Icon(Icons.email, color: AppColors.primary),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: l10n.user_address,
                prefixIcon: const Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ageController,
              decoration: InputDecoration(
                labelText: l10n.field_age,
                prefixIcon: const Icon(Icons.cake, color: AppColors.primary),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => _intValidator(
                v,
                emptyMsg: l10n.field_age_empty_message,
                min: 10,
                max: 100,
                l10n: l10n,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _childrenCountController,
              decoration: InputDecoration(
                labelText: l10n.user_children,
                prefixIcon: const Icon(
                  Icons.family_restroom,
                  color: AppColors.primary,
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  _intValidator(v, emptyMsg: null, min: 0, max: 20, l10n: l10n),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _youngestChildAgeController,
              decoration: InputDecoration(
                labelText: l10n.user_youngest_age,
                prefixIcon: const Icon(
                  Icons.child_care,
                  color: AppColors.primary,
                ),
              ),
              keyboardType: TextInputType.text,
              // validator: (v) {
              //   final count = int.tryParse(
              //     _childrenCountController.text.trim(),
              //   );
              //   if (count == null || count == 0) return null;
              //
              //   return _intValidator(
              //     v,
              //     emptyMsg: null,
              //     min: 0,
              //     max: 216,
              //     l10n: l10n,
              //   );
              // },
            ),
            const SizedBox(height: 16),
            _card(
              children: [
                Text(
                  l10n.field_gender,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(l10n.field_male),
                        value: 'male',
                        groupValue: _gender,
                        onChanged: (v) => setState(() => _gender = v),
                        activeColor: AppColors.primary,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(l10n.field_female),
                        value: 'female',
                        groupValue: _gender,
                        onChanged: (v) => setState(() => _gender = v),
                        activeColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (_gender == 'female') ...[
              const SizedBox(height: 12),
              _card(
                children: [
                  Text(
                    l10n.field_pregnant,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: Text(l10n.field_yes),
                          value: true,
                          groupValue: _isPregnant,
                          onChanged: (v) => setState(() => _isPregnant = v),
                          activeColor: AppColors.primary,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: Text(l10n.field_no),
                          value: false,
                          groupValue: _isPregnant,
                          onChanged: (v) => setState(() => _isPregnant = v),
                          activeColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isUpdating ? null : _cancelEditing,
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: isUpdating
                        ? null
                        : () {
                            if (_formKey.currentState?.validate() ?? false) {
                              final updated = _buildUserFromForm(user);
                              _isSaving = true;
                              context.read<ProfileCubit>().updateProfile(
                                updated,
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.save,
                            style: const TextStyle(
                              color: AppColors.textOnPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _genderText(AppLocalizations l10n, String? gender) {
    switch (gender) {
      case 'male':
        return l10n.field_male;
      case 'female':
        return l10n.field_female;
      default:
        return l10n.user_dash;
    }
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
