class CarCategory {
  final String id;
  final String name;
  final String displayName;
  final String imageUrl;
  final String description;
  final double baseFare;
  final double pricePerKm;
  final double pricePerMinute;
  final int capacity;

  CarCategory({
    required this.id,
    required this.name,
    required this.displayName,
    required this.imageUrl,
    required this.description,
    required this.baseFare,
    required this.pricePerKm,
    required this.pricePerMinute,
    required this.capacity,
  });

  factory CarCategory.fromJson(Map<String, dynamic> json) {
    return CarCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      displayName: json['display_name'] ?? json['name'] ?? '',
      imageUrl: json['image_url'] ?? '',
      description: json['description'] ?? '',
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      pricePerKm: (json['price_per_km'] ?? 0).toDouble(),
      pricePerMinute: (json['price_per_minute'] ?? 0).toDouble(),
      capacity: json['capacity'] ?? 4,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'display_name': displayName,
      'image_url': imageUrl,
      'description': description,
      'base_fare': baseFare,
      'price_per_km': pricePerKm,
      'price_per_minute': pricePerMinute,
      'capacity': capacity,
    };
  }
}
