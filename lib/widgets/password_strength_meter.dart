import 'package:flutter/material.dart';

import '../utils/validators.dart';

/// Нууц үгийн хүчийг LinearProgressIndicator ба өнгөөр (сул / дунд / хүчтэй)
/// харуулна.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = passwordStrength(controller.text);
        if (s == PasswordStrength.none) return const SizedBox.shrink();
        final (value, color, label) = switch (s) {
          PasswordStrength.weak => (0.33, Colors.red, 'Сул'),
          PasswordStrength.medium => (0.66, Colors.orange, 'Дунд'),
          _ => (1.0, Colors.green, 'Хүчтэй'),
        };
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