class SessionModel {
  final int? id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final int eventId;
  final int speakerId;
  final String? eventName;
  final String? speakerName;

  SessionModel({
    this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.eventId,
    required this.speakerId,
    this.eventName,
    this.speakerName,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] as int?,
      title: json['title'] as String,
      description: json['description'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      eventId: json['eventId'] as int,
      speakerId: json['speakerId'] as int,
      eventName: json['eventName'] as String?,
      speakerName: json['speakerName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'eventId': eventId,
      'speakerId': speakerId,
    };
  }
}

