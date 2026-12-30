class LocalRepairShop {
  const LocalRepairShop({
    required this.id,
    required this.name,
    required this.categoryIds,
    required this.specialty,
    required this.address,
    required this.neighborhood,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.phone,
    required this.hours,
    required this.isOpenNow,
    this.isVerified = true,
    this.priceRange = '\$\$',
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final List<String> categoryIds;
  final String specialty;
  final String address;
  final String neighborhood;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String phone;
  final String hours;
  final bool isOpenNow;
  final bool isVerified;
  final String priceRange;
  final double? latitude;
  final double? longitude;

  LocalRepairShop copyWith({
    double? distanceKm,
    double? latitude,
    double? longitude,
    bool? isVerified,
  }) {
    return LocalRepairShop(
      id: id,
      name: name,
      categoryIds: categoryIds,
      specialty: specialty,
      address: address,
      neighborhood: neighborhood,
      distanceKm: distanceKm ?? this.distanceKm,
      rating: rating,
      reviewCount: reviewCount,
      phone: phone,
      hours: hours,
      isOpenNow: isOpenNow,
      isVerified: isVerified ?? this.isVerified,
      priceRange: priceRange,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory LocalRepairShop.fromMap(String id, Map<String, dynamic> data) {
    final rawCategories = data['categoryIds'];
    final categories = rawCategories is List
        ? rawCategories.map((e) => e.toString()).toList()
        : const <String>[];

    return LocalRepairShop(
      id: id,
      name: (data['name'] ?? 'Local Repair Shop').toString(),
      categoryIds: categories,
      specialty: (data['specialty'] ?? 'General Repairs').toString(),
      address: (data['address'] ?? '').toString(),
      neighborhood: (data['neighborhood'] ?? '').toString(),
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0.0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      phone: (data['phone'] ?? '').toString(),
      hours: (data['hours'] ?? 'Call for hours').toString(),
      isOpenNow: data['isOpenNow'] == true,
      isVerified: data['isVerified'] != false,
      priceRange: (data['priceRange'] ?? '\$\$').toString(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'categoryIds': categoryIds,
        'specialty': specialty,
        'address': address,
        'neighborhood': neighborhood,
        'distanceKm': distanceKm,
        'rating': rating,
        'reviewCount': reviewCount,
        'phone': phone,
        'hours': hours,
        'isOpenNow': isOpenNow,
        'isVerified': isVerified,
        'priceRange': priceRange,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
