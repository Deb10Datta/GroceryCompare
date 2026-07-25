// Contact-detail validators shared by onboarding and the account screen.

final _emailPattern = RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$');

/// Quirky error for a bad email, or null when it's valid. Empty fields get
/// no error text (the submit button already refuses to budge), so the form
/// doesn't yell at people before they've even started typing.
String? emailError(String value) {
  final v = value.trim();
  if (v.isEmpty) return null;
  if (!v.contains('@')) {
    return "That email is missing its @ — the little swirl is kind of the whole point 🌀";
  }
  if (!_emailPattern.hasMatch(v)) {
    return 'Hmm, that email looks fishy 🐟 Try something like you@somewhere.com';
  }
  return null;
}

/// Quirky error for a phone number that isn't 10 digits, or null when valid.
/// Accepts an optional +91 / 0 prefix and ignores spaces and dashes.
String? phoneError(String value) {
  var digits = value.trim().replaceAll(RegExp(r'[\s-]'), '');
  if (digits.isEmpty) return null;
  if (digits.startsWith('+91')) digits = digits.substring(3);
  if (digits.length == 11 && digits.startsWith('0')) digits = digits.substring(1);
  if (RegExp(r'[^\d]').hasMatch(digits)) {
    return 'Phone numbers are a digits-only club 🕶️ — no letters allowed past the bouncer';
  }
  if (digits.length < 10) {
    return 'Only ${digits.length} digit${digits.length == 1 ? '' : 's'}? Even carrier pigeons need 10 to find you 🐦';
  }
  if (digits.length > 10) {
    return "That's ${digits.length} digits — a phone number and a half! Keep it to 10 ✂️";
  }
  return null;
}
