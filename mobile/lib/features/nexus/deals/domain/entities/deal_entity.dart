import 'package:equatable/equatable.dart';

enum DealStatus {
  negotiating('negotiating', 'Negotiating'),
  offerAccepted('offer_accepted', 'Offer Accepted'),
  meetupProposed('meetup_proposed', 'Meetup Proposed'),
  meetupConfirmed('meetup_confirmed', 'Meetup Confirmed'),
  met('met', 'Met'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled'),
  expired('expired', 'Expired'),
  disputed('disputed', 'Disputed');

  final String value;
  final String label;

  const DealStatus(this.value, this.label);

  static DealStatus fromString(String? value) {
    return DealStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => DealStatus.negotiating,
    );
  }

  bool get isTerminal =>
      this == DealStatus.completed ||
      this == DealStatus.cancelled ||
      this == DealStatus.expired;

  bool get canCancel =>
      this == DealStatus.negotiating ||
      this == DealStatus.offerAccepted ||
      this == DealStatus.meetupProposed ||
      this == DealStatus.meetupConfirmed;
}

class DealEntity extends Equatable {
  final int id;
  final int listingId;
  final int buyerId;
  final int sellerId;
  final int? offerId;
  final double agreedPrice;
  final DealStatus status;
  final DateTime? completedAt;
  final int? cancelledBy;
  final String? cancelReason;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const DealEntity({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.sellerId,
    this.offerId,
    required this.agreedPrice,
    required this.status,
    this.completedAt,
    this.cancelledBy,
    this.cancelReason,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isTerminal => status.isTerminal;
  bool get canCancel => status.canCancel;

  DealEntity copyWith({
    DealStatus? status,
    double? agreedPrice,
    DateTime? completedAt,
    int? cancelledBy,
    String? cancelReason,
    DateTime? updatedAt,
  }) {
    return DealEntity(
      id: id,
      listingId: listingId,
      buyerId: buyerId,
      sellerId: sellerId,
      offerId: offerId,
      agreedPrice: agreedPrice ?? this.agreedPrice,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelReason: cancelReason ?? this.cancelReason,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        listingId,
        buyerId,
        sellerId,
        offerId,
        agreedPrice,
        status,
        completedAt,
        cancelledBy,
        cancelReason,
        createdAt,
        updatedAt,
      ];
}
