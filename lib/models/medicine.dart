import 'dart:convert';

class Medicine {
  final String id;
  final String name;
  final String dose;
  final int hour;
  final int minute;

  Medicine({
    required this.id,
    required this.name,
    required this.dose,
    required this.hour,
    required this.minute,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dose': dose,
      'hour': hour,
      'minute': minute,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      name: map['name'],
      dose: map['dose'],
      hour: map['hour'],
      minute: map['minute'],
    );
  }

  String toJson() => json.encode(toMap());
  factory Medicine.fromJson(String source) => Medicine.fromMap(json.decode(source));
}