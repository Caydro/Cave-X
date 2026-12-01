import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../domain/entities/deal_entity.dart';
import '../../domain/repositories/deals_repository.dart';

abstract class DealState extends Equatable {
  const DealState();

  @override
  List<Object?> get props => [];
}

class DealInitial extends DealState {
  const DealInitial();
}

class DealLoading extends DealState {
  const DealLoading();
}

class DealLoaded extends DealState {
  final DealEntity deal;

  const DealLoaded(this.deal);

  @override
  List<Object?> get props => [deal];
}

class DealCancelling extends DealState {
  final DealEntity deal;

  const DealCancelling(this.deal);

  @override
  List<Object?> get props => [deal];
}

class DealCancelled extends DealState {
  final DealEntity deal;

  const DealCancelled(this.deal);

  @override
  List<Object?> get props => [deal];
}

class DealError extends DealState {
  final String message;

  const DealError(this.message);

  @override
  List<Object?> get props => [message];
}

class DealCubit extends Cubit<DealState> {
  final DealsRepository repository;

  DealCubit({required this.repository}) : super(const DealInitial());

  Future<void> fetchDeal(int dealId) async {
    emit(const DealLoading());
    try {
      final deal = await repository.getDeal(dealId);
      emit(DealLoaded(deal));
    } on NetworkException catch (e) {
      emit(DealError(e.message));
    } on ServerException catch (e) {
      emit(DealError(e.message));
    } catch (e) {
      emit(DealError(e.toString()));
    }
  }

  void setDeal(DealEntity deal) {
    emit(DealLoaded(deal));
  }

  Future<void> cancelDeal(int dealId, {required String reason}) async {
    final currentDeal = switch (state) {
      DealLoaded(:final deal) => deal,
      DealCancelling(:final deal) => deal,
      _ => null,
    };
    if (currentDeal != null) {
      emit(DealCancelling(currentDeal));
    } else {
      emit(const DealLoading());
    }

    try {
      final updated = await repository.cancelDeal(dealId, reason: reason);
      emit(DealCancelled(updated));
    } on NetworkException catch (e) {
      emit(DealError(e.message));
    } on ServerException catch (e) {
      emit(DealError(e.message));
    } catch (e) {
      emit(DealError(e.toString()));
    }
  }
}
