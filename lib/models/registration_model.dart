class RegistrationModel {
  final int? id;
  final int participantId;
  final int eventId;
  final DateTime registeredAt;
  final String? participantName;
  final String? eventName;

  RegistrationModel({
    this.id,
    required this.participantId,
    required this.eventId,
    required this.registeredAt,
    this.participantName,
    this.eventName,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      id: json['id'] as int?,
      participantId: json['participantId'] as int,
      eventId: json['eventId'] as int,
      registeredAt: DateTime.parse(json['registeredAt'] as String),
      participantName: json['participantName'] as String?,
      eventName: json['eventName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'participantId': participantId,
      'eventId': eventId,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }
}

