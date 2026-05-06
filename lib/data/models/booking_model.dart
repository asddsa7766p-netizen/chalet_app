import 'chalet_model.dart';

class BookingModel {
  final String id;
  final String chaletId;
  final ChaletModel chalet;
  final String guestId;
  final String guest; // full_name
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalPrice;
  final String status;
  final String paymentMethod;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.chaletId,
    required this.chalet,
    required this.guestId,
    required this.guest,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] ?? '',
      chaletId: json['chalet_id'] ?? '',
      chalet: ChaletModel.fromJson(json['chalets'] ?? {}),
      guestId: json['guest_id'] ?? '',
      guest: json['guest']['full_name'] ?? '',
      checkIn: DateTime.parse(json['check_in'] ?? ''),
      checkOut: DateTime.parse(json['check_out'] ?? ''),
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentMethod: json['payment_method'] ?? 'cash',
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chalet_id': chaletId,
      'guest_id': guestId,
      'check_in': checkIn.toIso8601String(),
      'check_out': checkOut.toIso8601String(),
      'total_price': totalPrice,
      'status': status,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
