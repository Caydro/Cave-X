import 'package:equatable/equatable.dart';
import 'deal_entity.dart';

enum OfferStatus {
  pending('pending', 'Pending'),
  accepted('accepted', 'Accepted'),
  declined('declined', 'Declined'),
  rejected('rejected', 'Declined'),
  countered('countered', 'Countered'),
  withdrawn('withdrawn', 'Withdrawn'),
  expired('expired', 'Expired');

  final String value;
  final String label;

  const OfferStatus(this.value, this.label);

  static OfferStatus fromString(String? value) {
    return OfferStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OfferStatus.pending,
    );
  }

  bool get isPending => this == OfferStatus.pending;
  bool get isAccepted => this == OfferStatus.accepted;
  bool get isDeclined =>
      this == OfferStatus.declined || this == OfferStatus.rejected;
}

class OfferEntity extends Equatable {
  final int id;
  final int listingId;
  final int? conversationId;
  final int buyerId;
  final int? sellerId;
  final int? parentOfferId;
  final double amount;
  final OfferStatus status;
  final String? message;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const OfferEntity({
    required this.id,
    required this.listingId,
    this.conversationId,
    required this.buyerId,
    this.sellerId,
    this.parentOfferId,
    required this.amount,
    required this.status,
    this.message,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isPending => status.isPending;

  OfferEntity copyWith({
    OfferStatus? status,
    double? amount,
    String? message,
    DateTime? updatedAt,
  }) {
    return OfferEntity(
      id: id,
      listingId: listingId,
      conversationId: conversationId,
      buyerId: buyerId,
      sellerId: sellerId,
      parentOfferId: parentOfferId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      message: message ?? this.message,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        listingId,
        conversationId,
        buyerId,
        sellerId,
        parentOfferId,
        amount,
        status,
        message,
        createdAt,
        updatedAt,
      ];
}

class AcceptOfferResult extends Equatable {
  final OfferEntity? offer;
  final DealEntity deal;

  const AcceptOfferResult({
    this.offer,
    required this.deal,
  });

  @override
  List<Object?> get props => [offer, deal];
}
