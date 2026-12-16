import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(DawamApp(state: state));
  // Ask for location after the first frame; Cairo times are used until then.
  state.refreshLocation();
}

class DawamApp extends StatelessWidget {
  const DawamApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'دوّام',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(state.palette),
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          // On the website, keep the phone-width layout centred on wide screens.
          builder: !kIsWeb
              ? null
              : (context, child) => ColoredBox(
                    color: DawamColors.of(context).bg,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: ClipRect(child: child), // hides the page-edge shadow
                      ),
                    ),
                  ),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
