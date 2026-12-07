import '../lib/cli.dart';
import '../lib/services/contact_service.dart';

Future<void> main() => ContactCli(ContactService()).run();
