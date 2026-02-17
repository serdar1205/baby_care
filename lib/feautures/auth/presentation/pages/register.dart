import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum Gender { male, female }

enum Pregnant { yes, no }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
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
    if (_fullNameController.text.trim().isEmpty) return true;
    if (_phoneController.text.trim().isEmpty) return true;
    if (_ageController.text.trim().isEmpty) return true;
    return false;
  }

  String? _requiredText(String? v, {String message = 'Обязательное поле'}) {
    if (v == null || v.trim().isEmpty) return message;
    return null;
  }

  String? _intValidator(String? v, {String? emptyMsg, int? min, int? max}) {
    if (v == null || v.trim().isEmpty)
      return emptyMsg; // allow optional if emptyMsg == null
    final n = int.tryParse(v.trim());
    if (n == null) return 'Введите число';
    if (min != null && n < min) return 'Минимум $min';
    if (max != null && n > max) return 'Максимум $max';
    return null;
  }

  String? _phoneValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите телефон';
    // Простая проверка: цифры, +, пробел, -, ()
    final cleaned = v.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length < 8) return 'Некорректный номер';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = false;//_isDisableBtn();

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
                            'Bäbejigmiň idegi',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Регистрация',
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
                        'Заполните данные, чтобы продолжить',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    _TextField(
                      controller: _fullNameController,
                      label: 'Имя и фамилия',
                      prefixIcon: Icons.person,
                      validator: (v) =>
                          _requiredText(v, message: 'Введите имя и фамилию'),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _TextField(
                            controller: _ageController,
                            label: 'Возраст',
                            prefixIcon: Icons.cake,
                            keyboardType: TextInputType.number,
                            validator: (v) => _intValidator(
                              v,
                              emptyMsg: 'Введите возраст',
                              min: 10,
                              max: 70,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TextField(
                            controller: _phoneController,
                            label: 'Телефон',
                            prefixIcon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            validator: _phoneValidator,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _TextField(
                      controller: _addressController,
                      label: 'Адрес',
                      prefixIcon: Icons.location_on,
                      validator: (v) {
                        // можно сделать обязательным — если нужно, замените на required
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _TextField(
                            controller: _childrenCountController,
                            label: 'Сколько детей',
                            prefixIcon: Icons.family_restroom,
                            keyboardType: TextInputType.number,
                            validator: (v) => _intValidator(
                              v,
                              emptyMsg: null,
                              min: 0,
                              max: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TextField(
                            controller: _youngestChildAgeController,
                            label: 'Возраст младшего',
                            prefixIcon: Icons.child_care,
                            keyboardType: TextInputType.number,
                            validator: (v) => _intValidator(
                              v,
                              emptyMsg: null,
                              min: 0,
                              max: 216,
                            ),
                            //  helperText: 'в месяцах (0–216)',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    _CardBlock(
                      title: 'Пол',
                      child: Row(
                        children: [
                          Expanded(
                            child: _RadioTile<Gender>(
                              value: Gender.female,
                              groupValue: _gender,
                              title: 'Женский',
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ),
                          Expanded(
                            child: _RadioTile<Gender>(
                              value: Gender.male,
                              groupValue: _gender,
                              title: 'Мужской',
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _CardBlock(
                      title: 'Вы беременны?',
                      child: Row(
                        children: [
                          Expanded(
                            child: _RadioTile<Pregnant>(
                              value: Pregnant.yes,
                              groupValue: _pregnant,
                              title: 'Да',
                              onChanged: (v) => setState(() => _pregnant = v),
                            ),
                          ),
                          Expanded(
                            child: _RadioTile<Pregnant>(
                              value: Pregnant.no,
                              groupValue: _pregnant,
                              title: 'Нет',
                              onChanged: (v) => setState(() => _pregnant = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isDisabled
                            ? null
                            : () {
                          context.go(AppRoutes.home);

                          if (_validate()) {
                                  // TODO: отправка на API
                                  // final payload = {
                                  //   "fullName": _fullNameController.text.trim(),
                                  //   "age": int.parse(_ageController.text.trim()),
                                  //   "address": _addressController.text.trim(),
                                  //   "phone": _phoneController.text.trim(),
                                  //   "childrenCount": int.tryParse(_childrenCountController.text.trim()) ?? 0,
                                  //   "youngestChildAgeMonths": int.tryParse(_youngestChildAgeController.text.trim()),
                                  //   "gender": _gender == Gender.male ? "male" : "female",
                                  //   "pregnant": _pregnant == Pregnant.yes,
                                  // };
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.buttonDisabled,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Создать аккаунт',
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
          onTap: () {
            // TODO: navigate to login
            context.go(AppRoutes.login);
          },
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
