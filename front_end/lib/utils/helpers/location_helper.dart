import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../constants/colors.dart';

class LocationHelper {
  static Future<Position?> getCurrentLocation() async {
    try {
      // Verificar se o serviço de localização está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'Localização Desabilitada',
          'Por favor, habilite o GPS para usar esta funcionalidade',
          backgroundColor: ConsColors.orange,
          colorText: ConsColors.white,
        );
        return null;
      }

      // Verificar permissões
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'Permissão Negada',
            'Permissão de localização é necessária para esta funcionalidade',
            backgroundColor: ConsColors.red,
            colorText: ConsColors.white,
          );
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Permissão Permanentemente Negada',
          'Vá em Configurações > Aplicativos > Permissões para habilitar localização',
          backgroundColor: ConsColors.red,
          colorText: ConsColors.white,
          duration: const Duration(seconds: 5),
        );
        return null;
      }

      // Obter localização atual
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      Get.snackbar(
        'Erro de Localização',
        'Não foi possível obter sua localização: $e',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
      return null;
    }
  }

  static Future<Map<String, double>?> getLocationData() async {
    final position = await getCurrentLocation();
    if (position != null) {
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    }
    return null;
  }

  static double calculateDistance(
    double lat1, double lon1, 
    double lat2, double lon2
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // km
  }
}
