import '../../../deals/domain/entities/deal_entity.dart';
import '../../domain/entities/meetup_entity.dart';
import '../../domain/entities/safe_spot_entity.dart';
import '../../domain/repositories/meetup_repository.dart';
import '../datasources/meetup_remote_datasource.dart';

class MeetupRepositoryImpl implements MeetupRepository {
  final MeetupRemoteDataSource remoteDataSource;

  MeetupRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<SafeSpotEntity>> fetchSafeSpots() =>
      remoteDataSource.fetchSafeSpots();

  @override
  Future<MeetupEntity> proposeMeetup(
    int dealId, {
    required String placeName,
    required String address,
    required double lat,
    required double lng,
    required DateTime scheduledAt,
    String? note,
    int? safeSpotId,
  }) =>
      remoteDataSource.proposeMeetup(
        dealId,
        placeName: placeName,
        address: address,
        lat: lat,
        lng: lng,
        scheduledAt: scheduledAt,
        note: note,
        safeSpotId: safeSpotId,
      );

  @override
  Future<MeetupEntity> acceptMeetup(int meetupId) =>
      remoteDataSource.acceptMeetup(meetupId);

  @override
  Future<MeetupEntity> declineMeetup(int meetupId) =>
      remoteDataSource.declineMeetup(meetupId);

  @override
  Future<DealEntity> markArrived(int dealId) =>
      remoteDataSource.markArrived(dealId);

  @override
  Future<HandshakeCodeEntity> generateHandshake(int dealId) =>
      remoteDataSource.generateHandshake(dealId);

  @override
  Future<DealEntity> completeDeal(int dealId, {required String code}) =>
      remoteDataSource.completeDeal(dealId, code: code);
}
