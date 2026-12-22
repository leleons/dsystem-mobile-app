import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/session_controller.dart';
import 'data/persistence/local_persistence.dart';
import 'data/services/erp_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final persistence = SharedPrefsPersistence();
  final erp = ErpController(persistence: persistence);
  await erp.load();
  runApp(
    DSystemApp(
      sessionController: SessionController(),
      erp: erp,
    ),
  );
}
