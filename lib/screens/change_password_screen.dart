import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../state/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/password_field.dart';
import '../widgets/password_strength_meter.dart';

/// Тохиргоо → Нууц үг солих. Одоогийн, шинэ, давтан нууц үгтэй форм.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentKey = GlobalKey<FormFieldState<String>>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  /// Серверээс ирсэн алдаа (одоогийн нууц үг буруу). Validator-оор харуулна.
  String? _currentError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _currentError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await auth.changePassword(_current.text, _next.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) {
      _currentError = 'Одоогийн нууц үг буруу байна';
      _formKey.currentState!.validate();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Нууц үг амжилттай солигдлоо')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Нууц үг солих')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PasswordField(
              controller: _current,
              label: 'Одоогийн нууц үг',
              autofillHints: const [AutofillHints.password],
              fieldKey: _currentKey,
              onChanged: (_) {
                if (_currentError != null) {
                  _currentError = null;
                  _currentKey.currentState?.validate();
                }
              },
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Одоогийн нууц үгээ оруулна уу';
                }
                return _currentError;
              },
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _next,
              label: 'Шинэ нууц үг',
              helperText: '8+ тэмдэгт, дор хаяж нэг үсэг ба нэг тоо',
              autofillHints: const [AutofillHints.newPassword],
              validator: (v) {
                final error = validateNewPassword(v);
                if (error != null) return error;
                if (v == _current.text) {
                  return 'Шинэ нууц үг одоогийнхоос өөр байх ёстой';
                }
                return null;
              },
            ),
            // Даалгавар 2: нууц үгийн хүч (сул / дунд / хүчтэй)
            PasswordStrengthMeter(controller: _next),
            const SizedBox(height: 12),
            PasswordField(
              controller: _confirm,
              label: 'Шинэ нууц үгээ давтах',
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  v != _next.text ? 'Нууц үг таарахгүй байна' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: 'Хадгалж байна',
                      ),
                    )
                  : const Text('Нууц үг солих'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Нууц үгийн хүчийг LinearProgressIndicator ба өнгөөр харуулна.
class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = passwordStrength(controller.text);
        final (value, color, label) = switch (s) {
          PasswordStrength.none => (0.0, Colors.grey, ''),
          PasswordStrength.weak => (0.33, Colors.red, 'Сул'),
          PasswordStrength.medium => (0.66, Colors.orange, 'Дунд'),
          PasswordStrength.strong => (1.0, Colors.green, 'Хүчтэй'),
        };
        if (s == PasswordStrength.none) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    color: color,
                    backgroundColor: color.withAlpha(40),
                    semanticsLabel: 'Нууц үгийн хүч',
                    semanticsValue: label,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(label,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }
}
