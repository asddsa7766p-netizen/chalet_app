class ChaletModel {
  final String id;
  final String ownerId;
  final String owner;
  final String name;
  final String description;
  final String location;
  final double pricePerNight;
  final int maxGuests;
  final int bedrooms;
  final int bathrooms;
  final List<String> amenities;
  final List<String> images;
  final bool isApproved;
  final bool isAvailable;
  final DateTime createdAt;

  ChaletModel({
    required this.id,
    required this.ownerId,
    required this.owner,
    required this.name,
    required this.description,
    required this.location,
    required this.pricePerNight,
    required this.maxGuests,
    required this.bedrooms,
    required this.bathrooms,
    required this.amenities,
    required this.images,
    required this.isApproved,
    required this.isAvailable,
    required this.createdAt,
  });

  factory ChaletModel.fromJson(Map<String, dynamic> json) {
    // Safe owner
    String ownerName = 'غير معروف';
    final ownerData = json['owner'];
    if (ownerData != null &&
        ownerData is Map &&
        ownerData['full_name'] != null) {
      ownerName = ownerData['full_name'].toString();
    }

    // Safe amenities - try list first (PostgreSQL array), then map (JSONB)
    List<String> amenitiesList = [];
    final amenitiesRaw = json['amenities'];
    if (amenitiesRaw != null) {
      if (amenitiesRaw is List) {
        amenitiesList = amenitiesRaw.map((e) => e.toString()).toList();
      } else if (amenitiesRaw is Map) {
        amenitiesList =
            (amenitiesRaw as Map).keys.map((k) => k.toString()).toList();
      }
    }

    // Safe images PostgreSQL array
    List<String> imagesList = [];
    final imagesRaw = json['images'];
    if (imagesRaw != null) {
      if (imagesRaw is List) {
        imagesList = imagesRaw.map((e) => e.toString()).toList();
      } else if (imagesRaw is String) {
        imagesList = [imagesRaw];
      }
    }

    return ChaletModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      owner: ownerName,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      pricePerNight:
          double.tryParse(json['price_per_night']?.toString() ?? '0') ?? 0.0,
      maxGuests: int.tryParse(json['max_guests']?.toString() ?? '0') ?? 0,
      bedrooms: int.tryParse(json['bedrooms']?.toString() ?? '0') ?? 0,
      bathrooms: int.tryParse(json['bathrooms']?.toString() ?? '0') ?? 0,
      amenities: amenitiesList,
      images: imagesList,
      isApproved: json['is_approved'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'description': description,
      'location': location,
      'price_per_night': pricePerNight,
      'max_guests': maxGuests,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'amenities': amenities, // Store as list
      'images': images,
      'is_approved': isApproved,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
