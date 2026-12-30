import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'state/mendora_controller.dart';

class MendoraApp extends StatefulWidget {
  const MendoraApp({super.key, this.controller});

  final MendoraController? controller;

  @override
  State<MendoraApp> createState() => _MendoraAppState();
}

class _MendoraAppState extends State<MendoraApp> {
  late final MendoraController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? MendoraController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: SplashScreen(controller: _controller),
        );
      },
    );
  }
}
