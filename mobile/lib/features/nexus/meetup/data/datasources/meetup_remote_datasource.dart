import '../../../../../core/network/api_client.dart';
import '../../../deals/data/models/deal_model.dart';
import '../models/meetup_model.dart';
import '../models/safe_spot_model.dart';

abstract class MeetupRemoteDataSource {
  Future<List<SafeSpotModel>> fetchSafeSpots();

  Future<MeetupModel> proposeMeetup(
    int dealId, {
    required String placeName,
    required String address,
    required double lat,
    required double lng,
    required DateTime scheduledAt,
    String? note,
    int? safeSpotId,
  });

  Future<MeetupModel> acceptMeetup(int meetupId);

  Future<MeetupModel> declineMeetup(int meetupId);

  Future<DealModel> markArrived(int dealId);

  Future<HandshakeCodeModel> generateHandshake(int dealId);

  Future<DealModel> completeDeal(int dealId, {required String code});
}

class MeetupRemoteDataSourceImpl implements MeetupRemoteDataSource {
  final ApiClient apiClient;

  MeetupRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic> _unwrapMap(Map<String, dynamic>? body) {
    if (body == null) return <String, dynamic>{};
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return body;
  }

  List<dynamic> _unwrapList(Map<String, dynamic>? body) {
    if (body == null) return const [];
    final data = body['data'];
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      if (data['safe_spots'] is List) return data['safe_spots'] as List;
      if (data['items'] is List) return data['items'] as List;
    }
    return const [];
  }

  @override
  Future<List<SafeSpotModel>> fetchSafeSpots() async {
    final response = await apiClient.get<Map<String, dynamic>>(
      'nexus/safe-spots',
    );
    final list = _unwrapList(response.data);
    return list
        .whereType<Map<String, dynamic>>()
        .map(SafeSpotModel.fromJson)
        .toList();
  }

  @override
  Future<MeetupModel> proposeMeetup(
    int dealId, {
    required String placeName,
    required String address,
    required double lat,
    required double lng,
    required DateTime scheduledAt,
    String? note,
    int? safeSpotId,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/meetups',
      data: {
        'place_name': placeName,
        'address': address,
        'lat': lat,
        'lng': lng,
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (safeSpotId != null) 'safe_spot_id': safeSpotId,
      },
    );
    final data = _unwrapMap(response.data);
    final meetupJson = data['meetup'] is Map<String, dynamic>
        ? data['meetup'] as Map<String, dynamic>
        : data;
    return MeetupModel.fromJson(meetupJson);
  }

  @override
  Future<MeetupModel> acceptMeetup(int meetupId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/meetups/$meetupId/accept',
    );
    final data = _unwrapMap(response.data);
    final meetupJson = data['meetup'] is Map<String, dynamic>
        ? data['meetup'] as Map<String, dynamic>
        : data;
    return MeetupModel.fromJson(meetupJson);
  }

  @override
  Future<MeetupModel> declineMeetup(int meetupId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/meetups/$meetupId/decline',
    );
    final data = _unwrapMap(response.data);
    final meetupJson = data['meetup'] is Map<String, dynamic>
        ? data['meetup'] as Map<String, dynamic>
        : data;
    return MeetupModel.fromJson(meetupJson);
  }

  @override
  Future<DealModel> markArrived(int dealId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/arrived',
    );
    final data = _unwrapMap(response.data);
    final dealJson = data['deal'] is Map<String, dynamic>
        ? data['deal'] as Map<String, dynamic>
        : data;
    return DealModel.fromJson(dealJson);
  }

  @override
  Future<HandshakeCodeModel> generateHandshake(int dealId) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/handshake',
    );
    final data = _unwrapMap(response.data);
    return HandshakeCodeModel.fromJson(data);
  }

  @override
  Future<DealModel> completeDeal(int dealId, {required String code}) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      'nexus/deals/$dealId/complete',
      data: {'code': code.trim()},
    );
    final data = _unwrapMap(response.data);
    final dealJson = data['deal'] is Map<String, dynamic>
        ? data['deal'] as Map<String, dynamic>
        : data;
    return DealModel.fromJson(dealJson);
  }
}
