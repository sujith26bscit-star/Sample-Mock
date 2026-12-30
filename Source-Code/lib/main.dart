import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/services/auth_service.dart';
import 'state/mendora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = FirebaseAuthService();
  await authService.initialize();

  final controller = MendoraController(authService: authService);
  runApp(MendoraApp(controller: controller));
}
