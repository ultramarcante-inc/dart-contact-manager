import 'dart:io';
import 'dart:convert';
import 'models/contact.dart';
import 'services/contact_service.dart';

class ContactCli {
  final ContactService service;
  ContactCli(this.service);

  Future<void> run() async {
    stdout.writeln('\n=== Gestor de Contactos ===');
    stdout.writeln('1. Importar JSON e exportar para VCF');
    stdout.writeln('2. Ler VCF e ver duplicados');
    stdout.writeln('3. Remover duplicados de VCF e guardar');
    stdout.writeln('4. Converter VCF para JSON');
    stdout.writeln('5. Comparar duas listas e exportar resultado');
    stdout.writeln('0. Sair');
    stdout.write('Opção: ');
    final choice = stdin.readLineSync()?.trim();
    if (choice == '0' || choice == null) return;
    try {
      if (choice == '1') {
        final input = _ask('Ficheiro JSON'); final output = _ask('Ficheiro VCF de saída');
        final suffix = _ask('Sufixo para os nomes (opcional; Enter para nenhum)');
        final contacts = await service.readJson(input); await service.writeVcf(output, contacts, suffix: suffix);
        stdout.writeln('${contacts.length} contactos exportados.');
      } else if (choice == '5') {
        final pathA = _normalizePath(_ask('Ficheiro da lista A (JSON ou VCF)'));
        final pathB = _normalizePath(_ask('Ficheiro da lista B (JSON ou VCF)'));
        stdout.writeln('a. Números únicos da lista A');
        stdout.writeln('b. Números únicos da lista B');
        stdout.writeln('u. União das duas listas');
        final mode = _ask('Escolha (a/b/u)').toLowerCase();
        final listA = await _readContacts(pathA, 'lista A');
        final listB = await _readContacts(pathB, 'lista B');
        final result = service.compareLists(listA, listB, mode: mode == 'u' ? 'union' : mode);
        final output = _ask('Ficheiro VCF de saída');
        await service.writeVcf(output, result);
        stdout.writeln('${result.length} contactos guardados.');
      } else if (choice == '2' || choice == '3' || choice == '4') {
        final input = _ask('Ficheiro VCF'); final contacts = await service.readVcf(input);
        if (choice == '2') {
          final duplicates = service.findDuplicates(contacts);
          if (duplicates.isEmpty) stdout.writeln('Não foram encontrados duplicados.');
          duplicates.forEach((phone, rows) => stdout.writeln('$phone: ${rows.map((c) => c.fullName).join(' | ')}'));
        } else if (choice == '3') {
          final output = _ask('Ficheiro VCF de saída');
          final clean = service.deduplicate(contacts); await service.writeVcf(output, clean);
          stdout.writeln('${contacts.length - clean.length} duplicados removidos.');
        } else {
          final output = _ask('Ficheiro JSON de saída');
          await File(output).writeAsString(const JsonEncoder.withIndent('  ').convert(contacts.map((c) => c.toJson()).toList()));
          stdout.writeln('${contacts.length} contactos exportados.');
        }
      } else { stdout.writeln('Opção inválida.'); }
    } on FileSystemException catch (e) { stderr.writeln('Erro ao aceder ao ficheiro: ${e.message}'); }
      on FormatException catch (e) { stderr.writeln('Formato inválido: ${e.message}'); }
      catch (e) { stderr.writeln('Erro: $e'); }
  }

  String _ask(String label) { stdout.write('$label: '); return stdin.readLineSync()?.trim() ?? ''; }

  String _normalizePath(String value) {
    var path = value.trim();
    if (path.length >= 2 &&
        ((path.startsWith('"') && path.endsWith('"')) ||
         (path.startsWith("'") && path.endsWith("'")))) {
      path = path.substring(1, path.length - 1);
    }
    return path;
  }

  Future<List<Contact>> _readContacts(String path, String label) async {
    if (path.isEmpty) throw FormatException('O caminho da $label está vazio.');
    final file = File(path);
    if (!await file.exists()) throw FileSystemException('Ficheiro da $label não encontrado', path);
    final extension = path.toLowerCase();
    if (extension.endsWith('.json')) return service.readJson(path);
    if (extension.endsWith('.vcf')) return service.readVcf(path);
    throw FormatException('O ficheiro da $label deve terminar em .json ou .vcf: $path');
  }
}
