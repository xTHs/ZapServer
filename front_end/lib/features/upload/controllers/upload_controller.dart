import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:front_end/core/base/base_controller.dart';
import 'package:front_end/data/services/upload_service.dart';
import 'package:front_end/utils/helpers/permission_helper.dart';
import 'package:front_end/utils/constants/colors.dart';

class UploadController extends BaseController {
  UploadService get _uploadService => Get.find<UploadService>();
  final ImagePicker _imagePicker = ImagePicker();

  final RxList<File> selectedFiles = <File>[].obs;
  final RxList<Map<String, dynamic>> uploadedFiles = <Map<String, dynamic>>[].obs;
  final RxDouble uploadProgress = 0.0.obs;

  Future<void> pickImages({int maxImages = 5}) async {
    try {
      final hasPermission = await PermissionHelper.checkAndRequestImagePermissions();
      if (!hasPermission) return;

      final List<XFile> images = await _imagePicker.pickMultiImage();
      
      if (images.length > maxImages) {
        Get.snackbar(
          'Aviso', 
          'Máximo de $maxImages imagens permitidas',
          backgroundColor: ConsColors.orange,
          colorText: ConsColors.white,
        );
        return;
      }

      selectedFiles.value = images.map((xFile) => File(xFile.path)).toList();
      
      if (selectedFiles.isNotEmpty) {
        Get.snackbar(
          'Sucesso',
          '${selectedFiles.length} imagem(ns) selecionada(s)',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
      }
    } catch (e) {
      handleError(e, 'Erro ao selecionar imagens');
    }
  }

  Future<void> pickFiles({int maxFiles = 5}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null) {
        if (result.files.length > maxFiles) {
          Get.snackbar('Aviso', 'Máximo de $maxFiles arquivos permitidos',
              snackPosition: SnackPosition.BOTTOM);
          return;
        }

        selectedFiles.value = result.files.map((file) => File(file.path!)).toList();
      }
    } catch (e) {
      handleError(e, 'Erro ao selecionar arquivos');
    }
  }

  Future<void> uploadFiles(int serviceId) async {
    if (selectedFiles.isEmpty) {
      Get.snackbar(
        'Aviso', 
        'Selecione arquivos para enviar',
        backgroundColor: ConsColors.orange,
        colorText: ConsColors.white,
      );
      return;
    }

    try {
      await withLoading(() async {
        final files = await _uploadService.uploadFiles(
          files: selectedFiles,
          serviceId: serviceId,
        );

        uploadedFiles.addAll(files);
        selectedFiles.clear();
        
        Get.snackbar(
          'Sucesso', 
          '${files.length} arquivo(s) enviado(s)',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
      });
    } catch (e) {
      handleError(e, 'Erro ao fazer upload');
    }
  }

  Future<void> loadServiceFiles(int serviceId) async {
    await withLoading(() async {
      final files = await _uploadService.getServiceFiles(serviceId);
      uploadedFiles.value = files;
    });
  }

  Future<void> deleteFile(String fileId, int serviceId) async {
    await withLoading(() async {
      await _uploadService.deleteFile(fileId);
      await loadServiceFiles(serviceId);
      
      Get.snackbar('Sucesso', 'Arquivo removido',
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  void removeSelectedFile(int index) {
    selectedFiles.removeAt(index);
  }

  void clearSelection() {
    selectedFiles.clear();
  }
}
