import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/repositories/checkout_repository.dart';
import 'order_tracking_state.dart';

class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  final CheckoutRepository repository;

  OrderTrackingCubit({required this.repository}) : super(const OrderTrackingInitial());

  @override
  void emit(OrderTrackingState state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  Future<void> fetchUserOrders() async {
    emit(const OrderTrackingLoading());
    try {
      final orders = await repository.getOrders();
      emit(OrderListLoaded(orders: orders));
    } on ServerException catch (e) {
      emit(OrderTrackingError(message: e.message));
    } on NetworkException catch (e) {
      emit(OrderTrackingError(message: e.message));
    } catch (_) {
      emit(const OrderTrackingError(message: 'Failed to retrieve order history.'));
    }
  }

  Future<void> fetchOrderDetail(String identifier) async {
    emit(const OrderTrackingLoading());
    try {
      final order = await repository.getOrderDetail(identifier);
      emit(OrderDetailLoaded(order: order));
    } on ServerException catch (e) {
      emit(OrderTrackingError(message: e.message));
    } on NetworkException catch (e) {
      emit(OrderTrackingError(message: e.message));
    } catch (_) {
      emit(const OrderTrackingError(message: 'Failed to load order details.'));
    }
  }
}
