class AttendanceModel {
  final int? id;
  final int sessionId;
  final int participantId;
  final DateTime attendedAt;
  final String? sessionTitle;
  final String? participantName;

  AttendanceModel({
    this.id,
    required this.sessionId,
    required this.participantId,
    required this.attendedAt,
    this.sessionTitle,
    this.participantName,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as int?,
      sessionId: json['sessionId'] as int,
      participantId: json['participantId'] as int,
      attendedAt: DateTime.parse(json['attendedAt'] as String),
      sessionTitle: json['sessionTitle'] as String?,
      participantName: json['participantName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'sessionId': sessionId,
      'participantId': participantId,
      'attendedAt': attendedAt.toIso8601String(),
    };
  }
}

