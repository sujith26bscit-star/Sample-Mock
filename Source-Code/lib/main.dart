import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/services/auth_service.dart';
import 'data/services/cloud_sync_service.dart';
import 'data/services/local_repair_service.dart';
import 'data/services/location_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/storage_service.dart';
import 'state/mendora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = FirebaseAuthService();
  await authService.initialize();

  final notificationService = FirebaseNotificationService();
  await notificationService.initialize();

  final controller = MendoraController(
    authService: authService,
    localRepairService: const FirestoreLocalRepairService(),
    locationService: const GeolocatorLocationService(),
    notificationService: notificationService,
    cloudSyncService: const FirestoreCloudSyncService(),
    storageService: const FirebaseStorageService(),
  );
  runApp(MendoraApp(controller: controller));
}
