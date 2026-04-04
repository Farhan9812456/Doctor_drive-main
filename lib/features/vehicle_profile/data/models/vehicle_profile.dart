class VehicleProfile {
  final String id;
  final String make;
  final String model;
  final int year;
  final String vin;
  final String engineType;

  VehicleProfile({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.vin,
    required this.engineType,
  });

  VehicleProfile copyWith({
    String? id,
    String? make,
    String? model,
    int? year,
    String? vin,
    String? engineType,
  }) {
    return VehicleProfile(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      vin: vin ?? this.vin,
      engineType: engineType ?? this.engineType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'vin': vin,
      'engineType': engineType,
    };
  }

  factory VehicleProfile.fromJson(Map<String, dynamic> json) {
    return VehicleProfile(
      id: json['id'],
      make: json['make'],
      model: json['model'],
      year: json['year'],
      vin: json['vin'],
      engineType: json['engineType'],
    );
  }
}
