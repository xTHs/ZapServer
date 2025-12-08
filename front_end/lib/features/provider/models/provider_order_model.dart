import '../../services/models/service_model.dart';

class ProviderOrderModel {
  final ServiceModel service;
  final String clientName;
  final String? clientPhone;
  final String categoryName;

  ProviderOrderModel({
    required this.service,
    required this.clientName,
    this.clientPhone,
    required this.categoryName,
  });

  factory ProviderOrderModel.fromServiceModel(
    ServiceModel service, {
    required String clientName,
    String? clientPhone,
    required String categoryName,
  }) {
    return ProviderOrderModel(
      service: service,
      clientName: clientName,
      clientPhone: clientPhone,
      categoryName: categoryName,
    );
  }

  String getStatusLabel() => service.getStatusLabel();

  bool get isActive => service.status == 'in_progress';
  bool get isCompleted => service.status == 'completed';
  bool get isCancelled => service.status == 'cancelled';

  bool get isAwaitingProviderConfirmation =>
      service.status == 'in_progress' && !service.prestadorConcluiu;

  bool get isAwaitingClientConfirmation =>
      service.status == 'in_progress' && service.prestadorConcluiu && !service.clienteConcluiu;

  bool get canStartService => service.status == 'assigned';
  bool get canCompleteService => service.status == 'in_progress' && !service.prestadorConcluiu;
  bool get canCancelService => service.canCancel();
}
