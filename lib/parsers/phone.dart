String normalizePhone(String raw, {String defaultCountryCode = '+258'}) {
  final value = raw.trim();
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return value;
  if (value.startsWith('+')) return '+$digits';
  final country = defaultCountryCode.replaceAll(RegExp(r'[^0-9]'), '');
  if (country.isNotEmpty && digits.startsWith(country) && digits.length > 9) return '+$digits';
  return '+$country$digits';
}

String canonicalPhone(String raw, {String defaultCountryCode = '+258'}) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  final country = defaultCountryCode.replaceAll(RegExp(r'[^0-9]'), '');
  return country.isNotEmpty && digits.startsWith(country) && digits.length > 9 ? digits : '$country$digits';
}
