import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../../deals/domain/entities/deal_entity.dart';
import '../../domain/entities/meetup_entity.dart';
import '../../domain/entities/safe_spot_entity.dart';
import '../../domain/repositories/meetup_repository.dart';

abstract class MeetupState extends Equatable {
  const MeetupState();

  @override
  List<Object?> get props => [];
}

class MeetupInitial extends MeetupState {
  const MeetupInitial();
}

class MeetupLoading extends MeetupState {
  const MeetupLoading();
}

class SafeSpotsLoaded extends MeetupState {
  final List<SafeSpotEntity> spots;

  const SafeSpotsLoaded(this.spots);

  @override
  List<Object?> get props => [spots];
}

class MeetupSubmitting extends MeetupState {
  final int? activeMeetupId;

  const MeetupSubmitting({this.activeMeetupId});

  @override
  List<Object?> get props => [activeMeetupId];
}

class MeetupProposed extends MeetupState {
  final MeetupEntity meetup;

  const MeetupProposed(this.meetup);

  @override
  List<Object?> get props => [meetup];
}

class MeetupUpdated extends MeetupState {
  final MeetupEntity meetup;

  const MeetupUpdated(this.meetup);

  @override
  List<Object?> get props => [meetup];
}

class MeetupArrived extends MeetupState {
  final DealEntity deal;

  const MeetupArrived(this.deal);

  @override
  List<Object?> get props => [deal];
}

class HandshakeGenerated extends MeetupState {
  final HandshakeCodeEntity handshake;

  const HandshakeGenerated(this.handshake);

  @override
  List<Object?> get props => [handshake];
}

class DealCompleted extends MeetupState {
  final DealEntity deal;

  const DealCompleted(this.deal);

  @override
  List<Object?> get props => [deal];
}

class MeetupError extends MeetupState {
  final String message;

  const MeetupError(this.message);

  @override
  List<Object?> get props => [message];
}

class MeetupCubit extends Cubit<MeetupState> {
  final MeetupRepository repository;

  MeetupCubit({required this.repository}) : super(const MeetupInitial());

  Future<void> fetchSafeSpots() async {
    emit(const MeetupLoading());
    try {
      final spots = await repository.fetchSafeSpots();
      if (!isClosed) emit(SafeSpotsLoaded(spots));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> proposeMeetup(
    int dealId, {
    required String placeName,
    required String address,
    required double lat,
    required double lng,
    required DateTime scheduledAt,
    String? note,
    int? safeSpotId,
  }) async {
    emit(const MeetupSubmitting());
    try {
      final meetup = await repository.proposeMeetup(
        dealId,
        placeName: placeName,
        address: address,
        lat: lat,
        lng: lng,
        scheduledAt: scheduledAt,
        note: note,
        safeSpotId: safeSpotId,
      );
      if (!isClosed) emit(MeetupProposed(meetup));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> acceptMeetup(int meetupId) async {
    emit(MeetupSubmitting(activeMeetupId: meetupId));
    try {
      final meetup = await repository.acceptMeetup(meetupId);
      if (!isClosed) emit(MeetupUpdated(meetup));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> declineMeetup(int meetupId) async {
    emit(MeetupSubmitting(activeMeetupId: meetupId));
    try {
      final meetup = await repository.declineMeetup(meetupId);
      if (!isClosed) emit(MeetupUpdated(meetup));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> markArrived(int dealId) async {
    emit(const MeetupSubmitting());
    try {
      final deal = await repository.markArrived(dealId);
      if (!isClosed) emit(MeetupArrived(deal));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> generateHandshake(int dealId) async {
    emit(const MeetupSubmitting());
    try {
      final handshake = await repository.generateHandshake(dealId);
      if (!isClosed) emit(HandshakeGenerated(handshake));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }

  Future<void> completeDeal(int dealId, {required String code}) async {
    emit(const MeetupSubmitting());
    try {
      final deal = await repository.completeDeal(dealId, code: code);
      if (!isClosed) emit(DealCompleted(deal));
    } on NetworkException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } on ServerException catch (e) {
      if (!isClosed) emit(MeetupError(e.message));
    } catch (e) {
      if (!isClosed) emit(MeetupError(e.toString()));
    }
  }
}
