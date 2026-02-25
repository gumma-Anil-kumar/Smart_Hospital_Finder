class Hospital {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double rating;
  final double distance;
  final List<String> specializations;
  final List<String> governmentSchemes;
  final double latitude;
  final double longitude;

  Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.rating,
    required this.distance,
    required this.specializations,
    required this.governmentSchemes,
    required this.latitude,
    required this.longitude,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      distance: (json['distance'] ?? 0.0).toDouble(),
      specializations: List<String>.from(json['specializations'] ?? []),
      governmentSchemes: List<String>.from(json['governmentSchemes'] ?? []),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'rating': rating,
      'distance': distance,
      'specializations': specializations,
      'governmentSchemes': governmentSchemes,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
