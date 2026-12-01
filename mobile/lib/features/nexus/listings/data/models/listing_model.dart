import '../../domain/entities/listing_entity.dart';

class ListingSellerModel extends ListingSellerEntity {
  const ListingSellerModel({
    required super.id,
    required super.name,
    super.avatarUrl,
    super.rating,
    super.completedTrades,
  });

  factory ListingSellerModel.fromJson(Map<String, dynamic> json) {
    return ListingSellerModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Unknown Seller',
      avatarUrl: json['avatar_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      completedTrades: (json['completed_trades'] as num?)?.toInt(),
    );
  }
}

class ListingModel extends ListingEntity {
  const ListingModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.category,
    required super.condition,
    required super.status,
    required super.images,
    super.location,
    super.seller,
    required super.createdAt,
    super.isNegotiable,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final imagesList = rawImages is List
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[];

    final sellerJson = json['seller'] ?? json['user'];

    final rawLocation = json['location']?.toString();
    final city = json['city']?.toString() ?? '';
    final governorate = json['governorate']?.toString() ?? '';
    final fallbackLocation = [city, governorate].where((e) => e.isNotEmpty).join(', ');
    final resolvedLocation = (rawLocation != null && rawLocation.isNotEmpty)
        ? rawLocation
        : (fallbackLocation.isNotEmpty ? fallbackLocation : null);

    return ListingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: _parseDouble(json['price']),
      category: _extractEnumValue(json['category'], preferLabel: true) ?? 'Other',
      condition: ListingCondition.fromString(_extractEnumValue(json['condition'])),
      status: ListingStatus.fromString(_extractEnumValue(json['status'])),
      images: imagesList,
      location: resolvedLocation,
      seller: sellerJson is Map<String, dynamic>
          ? ListingSellerModel.fromJson(sellerJson)
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      isNegotiable: json['is_negotiable'] as bool? ?? true,
    );
  }

  static String? _extractEnumValue(dynamic raw, {bool preferLabel = false}) {
    if (raw == null) return null;
    if (raw is String) return raw;
    if (raw is Map) {
      if (preferLabel && raw['label'] != null) return raw['label'].toString();
      if (raw['value'] != null) return raw['value'].toString();
      if (raw['label'] != null) return raw['label'].toString();
    }
    return raw.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'condition': condition.value,
      'images': images,
      if (location != null && location!.isNotEmpty) 'location': location,
      'is_negotiable': isNegotiable,
    };
  }
}

class PaginatedListingsModel extends PaginatedListingsEntity {
  const PaginatedListingsModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory PaginatedListingsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final list = data is List ? data : <dynamic>[];
    final meta = json['meta'] as Map<String, dynamic>? ?? json;

    return PaginatedListingsModel(
      items: list
          .whereType<Map<String, dynamic>>()
          .map(ListingModel.fromJson)
          .toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? list.length,
    );
  }
}
