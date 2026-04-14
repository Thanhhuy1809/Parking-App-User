class ParkingReservationDto {
  final int id;
  final String bookingCode;
  final String licensePlate;
  final String? spotNumber;
  final String? zone;
  final String? location;
  final String? note;
  final DateTime? arrivalTime;
  final int durationHours;
  final int estimatedFee;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ParkingReservationDto({
    required this.id,
    required this.bookingCode,
    required this.licensePlate,
    required this.spotNumber,
    required this.zone,
    required this.location,
    required this.note,
    required this.arrivalTime,
    required this.durationHours,
    required this.estimatedFee,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParkingReservationDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int fallback = 0}) {
      if (value == null) return fallback;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? fallback;
    }

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return ParkingReservationDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: (json['booking_code'] ?? '').toString(),
      licensePlate: (json['license_plate'] ?? '').toString(),
      spotNumber: json['spot_number']?.toString(),
      zone: json['zone']?.toString(),
      location: json['location']?.toString(),
      note: json['note']?.toString(),
      arrivalTime: parseDate(json['arrival_time']),
      durationHours: parseInt(json['duration_hours'], fallback: 1),
      estimatedFee: parseInt(json['estimated_fee'], fallback: 0),
      status: (json['status'] ?? '').toString(),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
}
