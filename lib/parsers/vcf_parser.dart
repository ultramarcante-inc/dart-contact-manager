import '../models/contact.dart';
import 'phone.dart';

class VcfParser {
  static List<Contact> parse(String content, {String defaultCountryCode = '+258'}) {
    final unfolded = content.replaceAll(RegExp(r'\r?\n[ \t]'), '');
    final contacts = <Contact>[];
    String? fn, n;
    final phones = <String>[];
    final types = <String>[];
    // Alguns exports do Apple Contacts deixam de fora o BEGIN:VCARD inicial.
    final sourceLines = unfolded.split(RegExp(r'\r?\n'));
    final firstContentLine = sourceLines.map((line) => line.trim()).firstWhere(
      (line) => line.isNotEmpty,
      orElse: () => '',
    );
    var inside = firstContentLine.toUpperCase() != 'BEGIN:VCARD' &&
        sourceLines.any((line) => line.trim().toUpperCase() == 'END:VCARD');
    void finish() {
      final fallback = (n ?? '').split(';');
      final fullName = (fn?.trim().isNotEmpty ?? false)
          ? fn!.trim()
          : [if (fallback.length > 1) fallback[1], if (fallback.isNotEmpty) fallback[0]].where((s) => s.trim().isNotEmpty).join(' ').trim();
      final parts = fullName.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
      for (var i = 0; i < phones.length; i++) {
        contacts.add(Contact(name: parts.isEmpty ? '' : parts.first,
          surname: parts.skip(1).join(' '), phone: normalizePhone(phones[i], defaultCountryCode: defaultCountryCode),
          types: i < types.length && types[i].isNotEmpty ? types[i].split(',') : const ['CELL']));
      }
      if (phones.isEmpty && fullName.isNotEmpty) contacts.add(Contact(name: parts.first, surname: parts.skip(1).join(' '), phone: ''));
    }
    for (final rawLine in sourceLines) {
      final line = rawLine.trimRight();
      if (line.trim().toUpperCase() == 'BEGIN:VCARD') { inside = true; fn = null; n = null; phones.clear(); types.clear(); continue; }
      if (line.trim().toUpperCase() == 'END:VCARD') { if (inside) finish(); inside = false; fn = null; n = null; phones.clear(); types.clear(); continue; }
      if (!inside) continue;
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final header = line.substring(0, colon);
      // Suporta propriedades de grupo do Apple Contacts, como item1.TEL.
      final property = header.split(';').first.split('.').last.toUpperCase();
      final value = _unescape(line.substring(colon + 1).trim());
      if (property == 'FN') fn = value;
      if (property == 'N') n = value;
      if (property == 'TEL' && value.isNotEmpty) {
        phones.add(value);
        types.add(header.split(';').skip(1).where((p) => p.toLowerCase().startsWith('type=')).map((p) => p.substring(5)).join(','));
      }
    }
    return contacts;
  }

  static String _unescape(String value) => value.replaceAll(r'\n', '\n').replaceAll(r'\N', '\n').replaceAll(r'\,', ',').replaceAll(r'\;', ';').replaceAll(r'\\', r'\');
}
