/// Kumpulan validator form.
class Validators {
  Validators._();

  static String? required(String? v, {String field = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$field wajib diisi';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final re = RegExp(r'^[\w.\-]+@[\w\-]+\.[\w.\-]+$');
    if (!re.hasMatch(v.trim())) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? v, {int min = 6}) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < min) return 'Password minimal $min karakter';
    return null;
  }

  static String? Function(String?) confirm(String Function() other) {
    return (v) {
      if (v != other()) return 'Konfirmasi password tidak sama';
      return null;
    };
  }
}
