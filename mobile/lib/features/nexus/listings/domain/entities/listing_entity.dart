import 'package:equatable/equatable.dart';

enum ListingCondition {
  brandNew('new', 'Brand New'),
  likeNew('like_new', 'Like New'),
  good('good', 'Good'),
  fair('fair', 'Fair'),
  forParts('for_parts', 'For Parts');

  final String value;
  final String label;
  const ListingCondition(this.value, this.label);

  static ListingCondition fromString(String? value) {
    return ListingCondition.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ListingCondition.good,
    );
  }
}

enum ListingStatus {
  active('active', 'Active'),
  reserved('reserved', 'Reserved'),
  sold('sold', 'Sold'),
  archived('archived', 'Archived');

  final String value;
  final String label;
  const ListingStatus(this.value, this.label);

  static ListingStatus fromString(String? value) {
    return ListingStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ListingStatus.active,
    );
  }
}

class ListingSellerEntity extends Equatable {
  final int id;
  final String name;
  final String? avatarUrl;
  final double? rating;
  final int? completedTrades;

  const ListingSellerEntity({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.rating,
    this.completedTrades,
  });

  @override
  List<Object?> get props => [id, name, avatarUrl, rating, completedTrades];
}

class ListingEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final ListingCondition condition;
  final ListingStatus status;
  final List<String> images;
  final String? location;
  final ListingSellerEntity? seller;
  final DateTime createdAt;
  final bool isNegotiable;

  const ListingEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.condition,
    required this.status,
    required this.images,
    this.location,
    this.seller,
    required this.createdAt,
    this.isNegotiable = true,
  });

  String? get primaryImage => images.isNotEmpty ? images.first : null;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        price,
        category,
        condition,
        status,
        images,
        location,
        seller,
        createdAt,
        isNegotiable,
      ];
}

class PaginatedListingsEntity extends Equatable {
  final List<ListingEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const PaginatedListingsEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [items, currentPage, lastPage, total];
}
