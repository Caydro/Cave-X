import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_entity.dart';

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  final CartEntity? previousCart;
  const CartLoading({this.previousCart});

  @override
  List<Object?> get props => [previousCart];
}

class CartLoaded extends CartState {
  final CartEntity cart;
  final String? message;

  const CartLoaded({
    required this.cart,
    this.message,
  });

  @override
  List<Object?> get props => [cart, message];
}

class CartError extends CartState {
  final String message;
  final CartEntity? previousCart;

  const CartError({
    required this.message,
    this.previousCart,
  });

  @override
  List<Object?> get props => [message, previousCart];
}
