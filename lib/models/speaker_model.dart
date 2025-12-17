class SpeakerModel {
  final int? id;
  final String nombre;
  final String bio;
  final String email;
  final String? company;
  final DateTime dateNac;

  SpeakerModel({
    this.id,
    required this.nombre,
    required this.bio,
    required this.email,
    this.company,
    required this.dateNac,
  });

  factory SpeakerModel.fromJson(Map<String, dynamic> json) {
    return SpeakerModel(
      id: json['id'] as int?,
      nombre: json['nombre'] as String,
      bio: json['bio'] as String,
      email: json['email'] as String,
      company: json['company'] as String?,
      dateNac: DateTime.parse(json['date_nac'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'bio': bio,
      'email': email,
      if (company != null) 'company': company,
      'date_nac': dateNac.toIso8601String().split('T')[0],
    };
  }
}

