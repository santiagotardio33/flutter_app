class ParticipantModel {
  final int? id;
  final String nombre;
  final String email;
  final String? company;
  final String? phone;
  final DateTime dateNac;

  ParticipantModel({
    this.id,
    required this.nombre,
    required this.email,
    this.company,
    this.phone,
    required this.dateNac,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      id: json['id'] as int?,
      nombre: json['nombre'] as String,
      email: json['email'] as String,
      company: json['company'] as String?,
      phone: json['phone'] as String?,
      dateNac: DateTime.parse(json['dateNac'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'email': email,
      if (company != null) 'company': company,
      if (phone != null) 'phone': phone,
      'dateNac': dateNac.toIso8601String().split('T')[0],
    };
  }
}

