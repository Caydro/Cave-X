import 'package:flutter_test/flutter_test.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/features/nexus/deals/domain/entities/deal_entity.dart';
import 'package:cave_x/features/nexus/meetup/data/models/meetup_model.dart';
import 'package:cave_x/features/nexus/meetup/data/models/safe_spot_model.dart';
import 'package:cave_x/features/nexus/meetup/domain/entities/meetup_entity.dart';
import 'package:cave_x/features/nexus/meetup/domain/entities/safe_spot_entity.dart';
import 'package:cave_x/features/nexus/meetup/domain/repositories/meetup_repository.dart';
import 'package:cave_x/features/nexus/meetup/presentation/cubit/meetup_cubit.dart';
import 'package:cave_x/features/nexus/profile/data/models/seller_profile_model.dart';
import 'package:cave_x/features/nexus/profile/domain/entities/seller_profile_entity.dart';
import 'package:cave_x/features/nexus/profile/domain/repositories/seller_profile_repository.dart';
import 'package:cave_x/features/nexus/profile/presentation/cubit/seller_profile_cubit.dart';
import 'package:cave_x/features/nexus/reviews/data/models/review_model.dart';
import 'package:cave_x/features/nexus/reviews/domain/entities/review_entity.dart';
import 'package:cave_x/features/nexus/reviews/domain/repositories/reviews_repository.dart';
import 'package:cave_x/features/nexus/reviews/presentation/cubit/review_cubit.dart';

class _FakeMeetupRepository implements MeetupRepository {
  bool shouldThrow = false;
  final _now = DateTime(2026, 12, 2, 14, 0);

  MeetupEntity _sampleMeetup({MeetupStatus status = MeetupStatus.proposed}) =>
      MeetupEntity(
        id: 100,
        dealId: 20,
        proposedBy: 2,
        placeName: 'City Stars Mall',
        address: 'Nasr City, Cairo',
        lat: 30.0728,
        lng: 31.3458,
        scheduledAt: _now,
        status: status,
        safeSpotId: 1,
      );

  DealEntity _sampleDeal({DealStatus status = DealStatus.met}) => DealEntity(
        id: 20,
        listingId: 1,
        buyerId: 2,
        sellerId: 3,
        agreedPrice: 9500,
        status: status,
        createdAt: _now,
      );

  @override
  Future<List<SafeSpotEntity>> fetchSafeSpots() async {
    if (shouldThrow) throw const ServerException(message: 'Failed to load safe spots');
    return const [
      SafeSpotEntity(
        id: 1,
        name: 'City Stars Mall',
        address: 'Nasr City, Cairo',
        lat: 30.0728,
        lng: 31.3458,
        type: 'mall',
      ),
    ];
  }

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
  }) async {
    if (shouldThrow) throw const ServerException(message: 'Cannot propose meetup');
    return _sampleMeetup();
  }

  @override
  Future<MeetupEntity> acceptMeetup(int meetupId) async {
    if (shouldThrow) throw const ServerException(message: 'Cannot accept meetup');
    return _sampleMeetup(status: MeetupStatus.accepted);
  }

  @override
  Future<MeetupEntity> declineMeetup(int meetupId) async {
    if (shouldThrow) throw const ServerException(message: 'Cannot decline meetup');
    return _sampleMeetup(status: MeetupStatus.declined);
  }

  @override
  Future<DealEntity> markArrived(int dealId) async {
    if (shouldThrow) throw const NetworkException('Offline');
    return _sampleDeal(status: DealStatus.met);
  }

  @override
  Future<HandshakeCodeEntity> generateHandshake(int dealId) async {
    if (shouldThrow) throw const ServerException(message: 'Only buyer can generate');
    return HandshakeCodeEntity(
      code: '4829',
      expiresAt: _now.add(const Duration(minutes: 30)),
    );
  }

  @override
  Future<DealEntity> completeDeal(int dealId, {required String code}) async {
    if (shouldThrow || code != '4829') {
      throw const ServerException(message: 'Invalid handshake code');
    }
    return _sampleDeal(status: DealStatus.completed);
  }
}

class _FakeReviewsRepository implements ReviewsRepository {
  bool shouldThrow = false;
  final _now = DateTime(2026, 12, 2, 16, 0);

  @override
  Future<ReviewEntity> submitReview(
    int dealId, {
    required int rating,
    String? comment,
    List<String> tags = const [],
  }) async {
    if (shouldThrow) throw const ServerException(message: 'Already reviewed');
    return ReviewEntity(
      id: 50,
      dealId: dealId,
      reviewerId: 2,
      revieweeId: 3,
      rating: rating,
      comment: comment,
      tags: tags,
      createdAt: _now,
    );
  }

  @override
  Future<List<ReviewEntity>> fetchUserReviews(int userId) async {
    if (shouldThrow) throw const ServerException(message: 'Failed to fetch reviews');
    return [
      ReviewEntity(
        id: 50,
        dealId: 20,
        reviewerId: 2,
        revieweeId: userId,
        reviewerName: 'Ahmed',
        rating: 5,
        comment: 'Smooth GPU meetup!',
        tags: const ['On Time'],
        createdAt: _now,
      ),
    ];
  }
}

class _FakeSellerProfileRepository implements SellerProfileRepository {
  bool shouldThrow = false;
  bool blocked = false;

  @override
  Future<SellerProfileEntity> fetchSellerProfile(int userId) async {
    if (shouldThrow) throw const ServerException(message: 'User not found');
    return SellerProfileEntity(
      id: userId,
      name: 'TechSeller',
      rating: 4.9,
      reviewsCount: 1,
      completedDealsCount: 7,
      isBlocked: blocked,
    );
  }

  @override
  Future<void> blockUser(int userId) async {
    if (shouldThrow) throw const ServerException(message: 'Block failed');
    blocked = true;
  }

  @override
  Future<void> unblockUser(int userId) async {
    if (shouldThrow) throw const ServerException(message: 'Unblock failed');
    blocked = false;
  }

  @override
  Future<void> submitReport({
    required String reportableType,
    required int reportableId,
    required ReportReason reason,
    String? details,
  }) async {
    if (shouldThrow) throw const ServerException(message: 'Report failed');
  }
}

void main() {
  group('MeetupCubit', () {
    late _FakeMeetupRepository repo;
    late MeetupCubit cubit;

    setUp(() {
      repo = _FakeMeetupRepository();
      cubit = MeetupCubit(repository: repo);
    });

    tearDown(() => cubit.close());

    test('fetchSafeSpots emits SafeSpotsLoaded', () async {
      await cubit.fetchSafeSpots();
      expect(cubit.state, isA<SafeSpotsLoaded>());
      expect((cubit.state as SafeSpotsLoaded).spots.length, 1);
    });

    test('proposeMeetup emits MeetupProposed', () async {
      await cubit.proposeMeetup(
        20,
        placeName: 'City Stars Mall',
        address: 'Nasr City, Cairo',
        lat: 30.0728,
        lng: 31.3458,
        scheduledAt: DateTime(2026, 12, 2, 14, 0),
        safeSpotId: 1,
      );
      expect(cubit.state, isA<MeetupProposed>());
    });

    test('acceptMeetup & declineMeetup emit MeetupUpdated', () async {
      await cubit.acceptMeetup(100);
      expect(cubit.state, isA<MeetupUpdated>());
      expect(
        (cubit.state as MeetupUpdated).meetup.status,
        MeetupStatus.accepted,
      );

      await cubit.declineMeetup(100);
      expect(cubit.state, isA<MeetupUpdated>());
      expect(
        (cubit.state as MeetupUpdated).meetup.status,
        MeetupStatus.declined,
      );
    });

    test('markArrived, generateHandshake & completeDeal work end-to-end',
        () async {
      await cubit.markArrived(20);
      expect(cubit.state, isA<MeetupArrived>());
      expect((cubit.state as MeetupArrived).deal.status, DealStatus.met);

      await cubit.generateHandshake(20);
      expect(cubit.state, isA<HandshakeGenerated>());
      expect((cubit.state as HandshakeGenerated).handshake.code, '4829');

      await cubit.completeDeal(20, code: '4829');
      expect(cubit.state, isA<DealCompleted>());
      expect(
        (cubit.state as DealCompleted).deal.status,
        DealStatus.completed,
      );
    });

    test('emits MeetupError on failure', () async {
      repo.shouldThrow = true;
      await cubit.completeDeal(20, code: '0000');
      expect(cubit.state, isA<MeetupError>());
    });
  });

  group('ReviewCubit', () {
    late _FakeReviewsRepository repo;
    late ReviewCubit cubit;

    setUp(() {
      repo = _FakeReviewsRepository();
      cubit = ReviewCubit(repository: repo);
    });

    tearDown(() => cubit.close());

    test('submitReview emits ReviewSubmitted', () async {
      await cubit.submitReview(
        20,
        rating: 5,
        comment: 'Great seller',
        tags: const ['On Time'],
      );
      expect(cubit.state, isA<ReviewSubmitted>());
      expect((cubit.state as ReviewSubmitted).review.rating, 5);
    });

    test('fetchUserReviews emits ReviewsLoaded', () async {
      await cubit.fetchUserReviews(3);
      expect(cubit.state, isA<ReviewsLoaded>());
      expect((cubit.state as ReviewsLoaded).reviews.length, 1);
    });
  });

  group('SellerProfileCubit', () {
    late _FakeSellerProfileRepository profileRepo;
    late _FakeReviewsRepository reviewsRepo;
    late SellerProfileCubit cubit;

    setUp(() {
      profileRepo = _FakeSellerProfileRepository();
      reviewsRepo = _FakeReviewsRepository();
      cubit = SellerProfileCubit(
        repository: profileRepo,
        reviewsRepository: reviewsRepo,
      );
    });

    tearDown(() => cubit.close());

    test('fetchProfile loads profile and secondary reviews', () async {
      await cubit.fetchProfile(3);
      expect(cubit.state, isA<SellerProfileLoaded>());
      final loaded = cubit.state as SellerProfileLoaded;
      expect(loaded.profile.name, 'TechSeller');
      expect(loaded.profile.reviews.length, 1);
    });

    test('toggleBlock flips isBlocked state', () async {
      await cubit.fetchProfile(3);
      await cubit.toggleBlock();
      expect((cubit.state as SellerProfileLoaded).profile.isBlocked, isTrue);

      await cubit.toggleBlock();
      expect((cubit.state as SellerProfileLoaded).profile.isBlocked, isFalse);
    });
  });

  group('Phase 4 & 5 Models', () {
    test('SafeSpotModel, MeetupModel, HandshakeCodeModel, ReviewModel, SellerProfileModel parse JSON', () {
      final spot = SafeSpotModel.fromJson({
        'id': 1,
        'name': 'San Stefano Mall',
        'address': 'Alexandria',
        'lat': '31.245',
        'lng': 29.966,
        'type': 'mall',
      });
      expect(spot.lat, 31.245);

      final meetup = MeetupModel.fromJson({
        'id': 9,
        'deal_id': 20,
        'proposed_by': 2,
        'place_name': 'San Stefano Mall',
        'address': 'Alexandria',
        'lat': 31.245,
        'lng': 29.966,
        'scheduled_at': '2026-12-03T15:00:00Z',
        'status': 'accepted',
      });
      expect(meetup.status, MeetupStatus.accepted);

      final handshake = HandshakeCodeModel.fromJson({
        'code': 1234,
        'expires_at': '2026-12-03T15:30:00Z',
      });
      expect(handshake.code, '1234');

      final review = ReviewModel.fromJson({
        'id': 1,
        'deal_id': 20,
        'reviewer_id': 2,
        'reviewee_id': 3,
        'rating': 5,
        'tags': ['On Time'],
        'created_at': '2026-12-03T16:00:00Z',
      });
      expect(review.tags, ['On Time']);

      final profile = SellerProfileModel.fromJson({
        'user': {'id': 3, 'name': 'AlexTech'},
        'rating': 4.8,
        'completed_deals_count': 12,
        'is_blocked': false,
      });
      expect(profile.name, 'AlexTech');
      expect(profile.completedDealsCount, 12);
    });
  });
}
