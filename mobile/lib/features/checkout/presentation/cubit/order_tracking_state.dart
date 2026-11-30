import 'package:equatable/equatable.dart';
import '../../domain/entities/order_entity.dart';

abstract class OrderTrackingState extends Equatable {
  const OrderTrackingState();

  @override
  List<Object?> get props => [];
}

class OrderTrackingInitial extends OrderTrackingState {
  const OrderTrackingInitial();
}

class OrderTrackingLoading extends OrderTrackingState {
  const OrderTrackingLoading();
}

class OrderListLoaded extends OrderTrackingState {
  final List<OrderEntity> orders;

  const OrderListLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class OrderDetailLoaded extends OrderTrackingState {
  final OrderEntity order;

  const OrderDetailLoaded({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrderTrackingError extends OrderTrackingState {
  final String message;

  const OrderTrackingError({required this.message});

  @override
  List<Object?> get props => [message];
}
