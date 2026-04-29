class Booking {
  final int? id;
  final int userId;
  final String courtId;
  final String courtName;
  final DateTime date;
  final String timeSlot; // ex: "10:00 - 11:00"
  final double totalPrice;
  final String status; // 'confirmed' | 'pending' | 'cancelled'
  final DateTime createdAt;

  Booking({
    this.id,
    required this.userId,
    required this.courtId,
    required this.courtName,
    required this.date,
    required this.timeSlot,
    required this.totalPrice,
    this.status = 'confirmed',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'court_id': courtId,
      'court_name': courtName,
      'date': date.toIso8601String(),
      'time_slot': timeSlot,
      'total_price': totalPrice,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      courtId: map['court_id'] as String,
      courtName: map['court_name'] as String,
      date: DateTime.parse(map['date'] as String),
      timeSlot: map['time_slot'] as String,
      totalPrice: (map['total_price'] as num).toDouble(),
      status: map['status'] as String? ?? 'confirmed',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Booking copyWith({
    int? id,
    int? userId,
    String? courtId,
    String? courtName,
    DateTime? date,
    String? timeSlot,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      courtId: courtId ?? this.courtId,
      courtName: courtName ?? this.courtName,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
