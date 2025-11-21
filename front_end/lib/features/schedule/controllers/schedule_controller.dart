import 'package:get/get.dart';
import 'package:front_end/core/base/base_controller.dart';
import 'package:front_end/data/services/schedule_service.dart';
import 'package:front_end/features/schedule/models/schedule_model.dart';

class ScheduleController extends BaseController {
  final ScheduleService _scheduleService = ScheduleService();

  final RxList<TimeSlot> availableSlots = <TimeSlot>[].obs;
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final Rx<TimeSlot?> selectedSlot = Rx<TimeSlot?>(null);

  Future<void> checkAvailability({
    required int servicoId,
    required DateTime date,
    String startTime = '08:00',
    String endTime = '18:00',
  }) async {
    selectedDate.value = date;
    
    await withLoading(() async {
      final slots = await _scheduleService.checkAvailability(
        servicoId: servicoId,
        data: date.toIso8601String().split('T')[0],
        janela: {
          'inicio': startTime,
          'fim': endTime,
        },
      );

      availableSlots.value = slots.map((s) => TimeSlot.fromJson(s)).toList();
    });
  }

  Future<ScheduleBooking?> bookService({
    required int servicoId,
    required int prestadorId,
  }) async {
    if (selectedDate.value == null || selectedSlot.value == null) {
      Get.snackbar('Erro', 'Selecione uma data e horário',
          snackPosition: SnackPosition.BOTTOM);
      return null;
    }

    ScheduleBooking? booking;
    
    await withLoading(() async {
      final dateStr = selectedDate.value!.toIso8601String().split('T')[0];
      final timeStr = selectedSlot.value!.inicio;
      final horarioPrevisto = '${dateStr}T$timeStr:00Z';

      final response = await _scheduleService.bookService(
        servicoId: servicoId,
        prestadorId: prestadorId,
        horarioPrevisto: horarioPrevisto,
      );

      booking = ScheduleBooking.fromJson(response['service']);
      
      Get.snackbar('Sucesso', 'Serviço agendado com sucesso',
          snackPosition: SnackPosition.BOTTOM);
    });

    return booking;
  }

  void selectSlot(TimeSlot slot) {
    selectedSlot.value = slot;
  }

  void clearSelection() {
    selectedDate.value = null;
    selectedSlot.value = null;
    availableSlots.clear();
  }
}
