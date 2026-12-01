import '../../../deals/domain/entities/deal_entity.dart';
import '../entities/meetup_entity.dart';
import '../entities/safe_spot_entity.dart';

abstract class MeetupRepository {
  Future<List<SafeSpotEntity>> fetchSafeSpots();

  Future<MeetupEntity> proposeMeetup(
    int dealId, {
    required String placeName,
    required String address,
    required double lat,
    required double lng,
    required DateTime scheduledAt,
    String? note,
    int? safeSpotId,
  });

  Future<MeetupEntity> acceptMeetup(int meetupId);

  Future<MeetupEntity> declineMeetup(int meetupId);

  Future<DealEntity> markArrived(int dealId);

  Future<HandshakeCodeEntity> generateHandshake(int dealId);

  Future<DealEntity> completeDeal(int dealId, {required String code});
}
