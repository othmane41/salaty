class Mosque {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String address;
  final String addedBy;
  final DateTime createdAt;

  const Mosque({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.addedBy,
    required this.createdAt,
  });

  factory Mosque.fromMap(Map<String, dynamic> map, {required String id}) {
    return Mosque(
      id: id,
      name: map['name'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String,
      addedBy: map['addedBy'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'addedBy': addedBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Mosque copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    String? address,
    String? addedBy,
    DateTime? createdAt,
  }) {
    return Mosque(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      addedBy: addedBy ?? this.addedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
