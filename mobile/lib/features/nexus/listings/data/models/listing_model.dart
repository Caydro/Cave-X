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

    return ListingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: _parseDouble(json['price']),
      category: json['category'] as String? ?? 'Other',
      condition: ListingCondition.fromString(json['condition'] as String?),
      status: ListingStatus.fromString(json['status'] as String?),
      images: imagesList,
      location: json['location'] as String?,
      seller: sellerJson is Map<String, dynamic>
          ? ListingSellerModel.fromJson(sellerJson)
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      isNegotiable: json['is_negotiable'] as bool? ?? true,
    );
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
