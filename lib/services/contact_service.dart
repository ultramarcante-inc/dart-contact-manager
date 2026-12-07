import 'dart:convert';
import 'dart:io';

import '../models/contact.dart';
import '../parsers/phone.dart';
import '../parsers/vcf_parser.dart';

class ContactService {
  Future<List<Contact>> readJson(String path) async {
    final decoded = jsonDecode(await File(path).readAsString());
    if (decoded is! List) throw const FormatException('O JSON deve conter uma lista de contactos.');
    return decoded.map((item) {
      if (item is! Map) throw const FormatException('Cada contacto JSON deve ser um objeto.');
      return Contact.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<List<Contact>> readVcf(String path, {String countryCode = '+258'}) async =>
      VcfParser.parse(await File(path).readAsString(), defaultCountryCode: countryCode);

  List<Contact> deduplicate(List<Contact> contacts, {String countryCode = '+258', bool mergeDifferentNames = false}) {
    final result = <Contact>[];
    final indexByPhone = <String, int>{};
    for (final contact in contacts) {
      final key = canonicalPhone(contact.phone, defaultCountryCode: countryCode);
      if (key.isEmpty || contact.phone.trim().isEmpty) { result.add(contact); continue; }
      final existingIndex = indexByPhone[key];
      if (existingIndex == null) { indexByPhone[key] = result.length; result.add(contact); continue; }
      if (mergeDifferentNames) {
        final existing = result[existingIndex];
        if (existing.fullName.isEmpty && contact.fullName.isNotEmpty) result[existingIndex] = contact;
      }
    }
    return result;
  }

  Map<String, List<Contact>> findDuplicates(List<Contact> contacts, {String countryCode = '+258'}) {
    final grouped = <String, List<Contact>>{};
    for (final contact in contacts) {
      final key = canonicalPhone(contact.phone, defaultCountryCode: countryCode);
      if (key.isNotEmpty && contact.phone.trim().isNotEmpty) grouped.putIfAbsent(key, () => []).add(contact);
    }
    return Map.fromEntries(grouped.entries.where((entry) => entry.value.length > 1));
  }

  List<Contact> compareLists(List<Contact> listA, List<Contact> listB, {
    required String mode,
    String countryCode = '+258',
  }) {
    final keysA = listA.map((c) => canonicalPhone(c.phone, defaultCountryCode: countryCode)).toSet();
    final keysB = listB.map((c) => canonicalPhone(c.phone, defaultCountryCode: countryCode)).toSet();
    bool hasPhone(Contact c) => c.phone.trim().isNotEmpty;
    final selected = <Contact>[];
    if (mode == 'a') {
      selected.addAll(listA.where((c) => hasPhone(c) && !keysB.contains(canonicalPhone(c.phone, defaultCountryCode: countryCode))));
    } else if (mode == 'b') {
      selected.addAll(listB.where((c) => hasPhone(c) && !keysA.contains(canonicalPhone(c.phone, defaultCountryCode: countryCode))));
    } else if (mode == 'union') {
      selected.addAll(listA.where(hasPhone));
      selected.addAll(listB.where((c) => hasPhone(c) && !keysA.contains(canonicalPhone(c.phone, defaultCountryCode: countryCode))));
    } else {
      throw ArgumentError.value(mode, 'mode', 'Use a, b ou union.');
    }
    return deduplicate(selected, countryCode: countryCode);
  }

  Future<void> writeVcf(String path, List<Contact> contacts, {String suffix = ''}) async {
    final out = StringBuffer();
    for (final contact in contacts) {
      final baseName = contact.fullName.isEmpty ? 'Sem Nome' : contact.fullName;
      final name = '$baseName${suffix.isEmpty ? '' : ' $suffix'}';
      final nameParts = name.split(RegExp(r'\s+'));
      out.writeln('BEGIN:VCARD\r');
      out.writeln('VERSION:3.0\r');
      out.writeln('N:${_escape(nameParts.skip(1).join(' '))};${_escape(nameParts.first)};;;\r');
      out.writeln('FN:${_escape(name)}\r');
      if (contact.phone.isNotEmpty) {
        final types = contact.types.isEmpty ? 'CELL' : contact.types.join(',');
        out.writeln('TEL;TYPE=$types:${_escape(contact.phone)}\r');
      }
      out.writeln('END:VCARD\r');
    }
    await File(path).writeAsString(out.toString());
  }

  String _escape(String value) => value.replaceAll(r'\', r'\\').replaceAll(';', r'\;').replaceAll(',', r'\,').replaceAll('\n', r'\n');
}
