// lib/utils/validators.dart

/// Нууц үгийн үндсэн шаардлага: 8+ тэмдэгт, дор хаяж нэг үсэг ба нэг тоо.
String? validateNewPassword(String? v) {
  final p = v ?? '';
  if (p.length < 8) return 'Хамгийн багадаа 8 тэмдэгт';
  if (!RegExp(r'\d').hasMatch(p)) return 'Дор хаяж нэг тоо оруулна уу';
  // \p{L} — дурын хэлний үсэг (латин, кирилл ...)
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(p)) {
    return 'Дор хаяж нэг үсэг оруулна уу';
  }
  if (p.contains(' ')) return 'Хоосон зай оруулж болохгүй';
  return null;
}

// ---------- Даалгавар 2: нууц үгийн хүч ----------

enum PasswordStrength { none, weak, medium, strong }

/// Оноо (0–5): урт ≥ 8, урт ≥ 12, том+жижиг үсэг, тоо, тусгай тэмдэгт.
PasswordStrength passwordStrength(String p) {
  if (p.isEmpty) return PasswordStrength.none;
  var score = 0;
  if (p.length >= 8) score++;
  if (p.length >= 12) score++;
  if (RegExp(r'\p{Ll}', unicode: true).hasMatch(p) &&
      RegExp(r'\p{Lu}', unicode: true).hasMatch(p)) {
    score++;
  }
  if (RegExp(r'\d').hasMatch(p)) score++;
  if (RegExp(r'[^\p{L}\d\s]', unicode: true).hasMatch(p)) score++;
  if (score <= 2) return PasswordStrength.weak;
  if (score == 3) return PasswordStrength.medium;
  return PasswordStrength.strong;
}
