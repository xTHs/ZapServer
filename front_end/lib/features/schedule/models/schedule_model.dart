class TimeSlot {
  final String inicio;
  final String fim;
  final bool isAvailable;

  TimeSlot({
    required this.inicio,
    required this.fim,
    this.isAvailable = true,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      inicio: json['inicio'],
      fim: json['fim'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  String get displayTime => '$inicio - $fim';
}

class ScheduleBooking {
  final int serviceId;
  final int prestadorId;
  final DateTime horarioPrevisto;
  final String status;

  ScheduleBooking({
    required this.serviceId,
    required this.prestadorId,
    required this.horarioPrevisto,
    required this.status,
  });

  factory ScheduleBooking.fromJson(Map<String, dynamic> json) {
    return ScheduleBooking(
      serviceId: json['id'],
      prestadorId: json['prestador_id'] ?? 0,
      horarioPrevisto: DateTime.parse(json['horarioPrevisto']),
      status: json['status'],
    );
  }
}
