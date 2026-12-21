class Validators {
  static final _tgPhone = RegExp(r'^[97]\d{7}$');

  static String? validatePhone(String? raw) {
    if (raw == null || raw.isEmpty) return 'Numéro requis';
    var cleaned = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.startsWith('228')) cleaned = cleaned.substring(3);
    if (!_tgPhone.hasMatch(cleaned)) {
      return 'Numéro togolais invalide (8 chiffres commençant par 7 ou 9)';
    }
    return null;
  }

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) return 'Email requis';
    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(email)) {
      return 'Email invalide';
    }
    return null;
  }
}
