import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/session_controller.dart';
import 'core/status_labels.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';

class DSystemApp extends StatelessWidget {
  const DSystemApp({super.key, required this.sessionController});

  final SessionController sessionController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sessionController,
      builder: (context, _) {
        return MaterialApp(
          title: Brand.product,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: sessionController.isLoggedIn
              ? MainShell(
                  session: sessionController.session!,
                  onLogout: sessionController.logout,
                )
              : LoginScreen(onLogin: sessionController.login),
        );
      },
    );
  }
}
