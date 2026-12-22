import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'app_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final app = AppContainer.production();
  await app.session.restoreHint();
  await app.erp.load();
  runApp(
    DSystemApp(
      sessionController: app.session,
      erp: app.erp,
    ),
  );
}
