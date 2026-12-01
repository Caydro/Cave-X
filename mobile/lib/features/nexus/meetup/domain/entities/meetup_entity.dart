import 'package:equatable/equatable.dart';

enum MeetupStatus {
  proposed('proposed', 'Proposed'),
  accepted('accepted', 'Accepted'),
  declined('declined', 'Declined'),
  replaced('replaced', 'Replaced'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String label;

  const MeetupStatus(this.value, this.label);

  static MeetupStatus fromString(String? value) {
    return MeetupStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MeetupStatus.proposed,
    );
  }

  bool get isProposed => this == MeetupStatus.proposed;
  bool get isAccepted => this == MeetupStatus.accepted;
}

class MeetupEntity extends Equatable {
  final int id;
  final int dealId;
  final int proposedBy;
  final String placeName;
  final String address;
  final double lat;
  final double lng;
  final DateTime scheduledAt;
  final String? note;
  final MeetupStatus status;
  final int? safeSpotId;
  final DateTime? buyerArrivedAt;
  final DateTime? sellerArrivedAt;
  final DateTime? createdAt;

  const MeetupEntity({
    required this.id,
    required this.dealId,
    required this.proposedBy,
    required this.placeName,
    required this.address,
    required this.lat,
    required this.lng,
    required this.scheduledAt,
    this.note,
    required this.status,
    this.safeSpotId,
    this.buyerArrivedAt,
    this.sellerArrivedAt,
    this.createdAt,
  });

  bool get isBuyerArrived => buyerArrivedAt != null;
  bool get isSellerArrived => sellerArrivedAt != null;

  MeetupEntity copyWith({
    MeetupStatus? status,
    DateTime? buyerArrivedAt,
    DateTime? sellerArrivedAt,
  }) {
    return MeetupEntity(
      id: id,
      dealId: dealId,
      proposedBy: proposedBy,
      placeName: placeName,
      address: address,
      lat: lat,
      lng: lng,
      scheduledAt: scheduledAt,
      note: note,
      status: status ?? this.status,
      safeSpotId: safeSpotId,
      buyerArrivedAt: buyerArrivedAt ?? this.buyerArrivedAt,
      sellerArrivedAt: sellerArrivedAt ?? this.sellerArrivedAt,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        dealId,
        proposedBy,
        placeName,
        address,
        lat,
        lng,
        scheduledAt,
        note,
        status,
        safeSpotId,
        buyerArrivedAt,
        sellerArrivedAt,
        createdAt,
      ];
}

class HandshakeCodeEntity extends Equatable {
  final String code;
  final DateTime? expiresAt;

  const HandshakeCodeEntity({
    required this.code,
    this.expiresAt,
  });

  @override
  List<Object?> get props => [code, expiresAt];
}
