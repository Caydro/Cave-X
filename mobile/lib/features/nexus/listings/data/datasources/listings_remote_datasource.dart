import 'package:dio/dio.dart';
import 'package:cave_x/core/network/api_client.dart';

import '../../domain/entities/listing_entity.dart';
import '../models/listing_model.dart';

abstract class ListingsRemoteDataSource {
  Future<PaginatedListingsModel> getListings({
    int page = 1,
    String? search,
    String? category,
    ListingCondition? condition,
    double? minPrice,
    double? maxPrice,
  });

  Future<ListingModel> getListingDetail(int id);

  Future<ListingModel> createListing({
    required String title,
    required String description,
    required double price,
    required String category,
    required ListingCondition condition,
    List<String> images = const [],
    String? location,
    bool isNegotiable = true,
  });

  Future<ListingModel> updateListing(
    int id, {
    String? title,
    String? description,
    double? price,
    String? category,
    ListingCondition? condition,
    ListingStatus? status,
    List<String>? images,
    String? location,
    bool? isNegotiable,
  });

  Future<void> deleteListing(int id);

  Future<List<ListingModel>> getMyListings();

  Future<String> uploadListingImage(String filePath);
}

class ListingsRemoteDataSourceImpl implements ListingsRemoteDataSource {
  final ApiClient apiClient;

  ListingsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PaginatedListingsModel> getListings({
    int page = 1,
    String? search,
    String? category,
    ListingCondition? condition,
    double? minPrice,
    double? maxPrice,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (category != null && category.isNotEmpty && category != 'All')
        'category': category,
      if (condition != null) 'condition': condition.value,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
    };

    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/listings',
      queryParameters: queryParams,
    );
    final body = response.data ?? <String, dynamic>{};
    return PaginatedListingsModel.fromJson(body);
  }

  Map<String, dynamic> _extractDataMap(Map<String, dynamic>? body) {
    if (body == null) return <String, dynamic>{};
    final inner = body['data'];
    if (inner is Map<String, dynamic>) {
      return inner;
    }
    if (inner is Map) {
      return Map<String, dynamic>.from(inner);
    }
    return body;
  }

  @override
  Future<ListingModel> getListingDetail(int id) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/listings/$id',
    );
    return ListingModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<ListingModel> createListing({
    required String title,
    required String description,
    required double price,
    required String category,
    required ListingCondition condition,
    List<String> images = const [],
    String? location,
    bool isNegotiable = true,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/listings',
      data: {
        'title': title,
        'description': description,
        'price': price,
        'category': category,
        'condition': condition.value,
        'images': images,
        if (location != null && location.isNotEmpty) 'location': location,
        'is_negotiable': isNegotiable,
      },
    );
    return ListingModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<ListingModel> updateListing(
    int id, {
    String? title,
    String? description,
    double? price,
    String? category,
    ListingCondition? condition,
    ListingStatus? status,
    List<String>? images,
    String? location,
    bool? isNegotiable,
  }) async {
    final payload = <String, dynamic>{
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
      if (category != null) 'category': category,
      if (condition != null) 'condition': condition.value,
      if (status != null) 'status': status.value,
      if (images != null) 'images': images,
      if (location != null) 'location': location,
      if (isNegotiable != null) 'is_negotiable': isNegotiable,
    };

    final response = await apiClient.put<Map<String, dynamic>>(
      'nexus/listings/$id',
      data: payload,
    );
    return ListingModel.fromJson(_extractDataMap(response.data));
  }

  @override
  Future<void> deleteListing(int id) async {
    await apiClient.delete<dynamic>('nexus/listings/$id');
  }

  @override
  Future<List<ListingModel>> getMyListings() async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/my-listings',
    );
    final body = response.data ?? <String, dynamic>{};
    final data = body['data'];
    final list = data is List ? data : <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ListingModel.fromJson)
        .toList();
  }

  @override
  Future<String> uploadListingImage(String filePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    final response = await apiClient.dio.post<Map<String, dynamic>>(
      'nexus/upload-image',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final data = _extractDataMap(response.data);
    return data['url']?.toString() ?? '';
  }
}
