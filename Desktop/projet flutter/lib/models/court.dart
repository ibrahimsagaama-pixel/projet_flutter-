class Court {
  final String id;
  final String name;
  final String location;
  final String type; // 'indoor' | 'outdoor'
  final double pricePerHour;
  final String imageUrl;
  final double rating;
  final bool isAvailable;
  final List<String> amenities;

  Court({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.pricePerHour,
    required this.imageUrl,
    required this.rating,
    required this.isAvailable,
    required this.amenities,
  });

  bool get isOutdoor => type == 'outdoor';

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Terrain inconnu',
      location: json['location'] as String? ?? '',
      type: json['type'] as String? ?? 'indoor',
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      isAvailable: json['isAvailable'] as bool? ?? true,
      amenities: (json['amenities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'type': type,
      'pricePerHour': pricePerHour,
      'imageUrl': imageUrl,
      'rating': rating,
      'isAvailable': isAvailable,
      'amenities': amenities,
    };
  }
}
