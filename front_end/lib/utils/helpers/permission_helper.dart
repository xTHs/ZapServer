import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';

class PermissionHelper {
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<bool> requestPhotosPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  static Future<bool> checkAndRequestImagePermissions() async {
    bool photosGranted = await Permission.photos.isGranted;
    if (!photosGranted) {
      photosGranted = await requestPhotosPermission();
    }

    bool storageGranted = await Permission.storage.isGranted;
    if (!storageGranted) {
      storageGranted = await requestStoragePermission();
    }

    if (!photosGranted && !storageGranted) {
      _showPermissionDeniedDialog();
      return false;
    }

    return true;
  }

  static void _showPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Permissões Necessárias'),
        content: const Text(
          'Para adicionar fotos ao seu serviço, precisamos de acesso à galeria. '
          'Vá para Configurações > Aplicativos > ZapServer > Permissões e ative as permissões necessárias.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: const Text(
              'Configurações',
              style: TextStyle(color: ConsColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}