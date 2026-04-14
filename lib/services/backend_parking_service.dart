import '../models/backend/parking_session_dto.dart';
import '../models/backend/parking_reservation_dto.dart';
import '../models/backend/reservation_payment_dto.dart';
import 'backend_http_client.dart';

class CreateReservationResult {
  final ParkingReservationDto reservation;
  final ReservationPaymentDto? payment;
  final SlotOverviewDto? slotOverview;

  const CreateReservationResult({
    required this.reservation,
    this.payment,
    this.slotOverview,
  });
}

class ReservationPaymentStatusResult {
  final String status;
  final ReservationPaymentDto? payment;

  const ReservationPaymentStatusResult({required this.status, this.payment});
}

class SlotOverviewDto {
  final int totalSlots;
  final int availableSlots;
  final int inParkingCount;
  final int reservedCount;
  final int occupiedTotal;
  final int occupancyRate;
  final bool isFull;

  const SlotOverviewDto({
    required this.totalSlots,
    required this.availableSlots,
    required this.inParkingCount,
    required this.reservedCount,
    required this.occupiedTotal,
    required this.occupancyRate,
    required this.isFull,
  });

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  factory SlotOverviewDto.fromJson(Map<String, dynamic> json) {
    return SlotOverviewDto(
      totalSlots: _parseInt(json['total_slots']),
      availableSlots: _parseInt(json['available_slots']),
      inParkingCount: _parseInt(json['in_parking_count']),
      reservedCount: _parseInt(json['reserved_count']),
      occupiedTotal: _parseInt(json['occupied_total']),
      occupancyRate: _parseInt(json['occupancy_rate']),
      isFull:
          (json['is_full'] == true) || _parseInt(json['available_slots']) <= 0,
    );
  }
}

class BackendParkingService {
  final BackendHttpClient _client = BackendHttpClient.instance;

  List<Map<String, dynamic>> _extractJsonList(dynamic body) {
    if (body is! Map<String, dynamic>) return const [];

    final data = body['data'];
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }

    if (data is Map<String, dynamic>) {
      final candidates = [
        data['reservations'],
        data['items'],
        data['list'],
        data['sessions'],
      ];

      for (final candidate in candidates) {
        if (candidate is List) {
          return candidate.whereType<Map<String, dynamic>>().toList();
        }
      }
    }

    return const [];
  }

  String _toIso8601WithOffset(DateTime value) {
    final local = value.toLocal();
    final base = local.toIso8601String();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    final hours = abs.inHours.toString().padLeft(2, '0');
    final minutes = (abs.inMinutes % 60).toString().padLeft(2, '0');
    return '$base$sign$hours:$minutes';
  }

  String _normalizeStatus(dynamic rawStatus) {
    return (rawStatus ?? '').toString().trim().toLowerCase();
  }

  Future<List<ParkingSessionDto>> getSessions({
    String? licensePlate,
    String? status,
    int limit = 100,
  }) async {
    final response = await _client.get(
      '/parking/sessions',
      queryParameters: {
        if (licensePlate != null && licensePlate.isNotEmpty)
          'license_plate': licensePlate,
        if (status != null && status.isNotEmpty) 'status': status,
        'limit': limit,
      },
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi danh sach session khong hop le');
    }

    final rawList = body['data'];
    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ParkingSessionDto.fromJson)
        .toList();
  }

  Future<List<ParkingReservationDto>> listReservations({
    String? licensePlate,
    String? status,
    int limit = 200,
  }) async {
    final response = await _client.get(
      '/parking/reservations',
      queryParameters: {
        if (licensePlate != null && licensePlate.trim().isNotEmpty)
          'license_plate': licensePlate.trim(),
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        'limit': limit,
      },
    );

    final rawList = _extractJsonList(response.data);
    return rawList.map(ParkingReservationDto.fromJson).toList();
  }

  Future<SlotOverviewDto> getAppSlotOverview() async {
    final response = await _client.get(
      '/parking/reservations/slots/overview/app',
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tong quan slot khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tong quan slot khong hop le');
    }

    final slotOverview = data['slot_overview'];
    if (slotOverview is! Map<String, dynamic>) {
      throw const BackendException('Khong tim thay thong tin slot overview');
    }

    return SlotOverviewDto.fromJson(slotOverview);
  }

  Future<CreateReservationResult> createReservation({
    required String licensePlate,
    required DateTime arrivalTime,
    required int durationHours,
    required int estimatedFee,
    String? note,
  }) async {
    final response = await _client.post(
      '/parking/reservations',
      data: {
        'license_plate': licensePlate,
        // Send local datetime with explicit offset to avoid timezone drift
        // between mobile app and backend/web dashboards.
        'arrival_time': _toIso8601WithOffset(arrivalTime),
        'duration_hours': durationHours,
        'estimated_fee': estimatedFee,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi dat cho khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi dat cho khong hop le');
    }

    final reservation = data['reservation'];
    if (reservation is! Map<String, dynamic>) {
      throw const BackendException('Khong tim thay thong tin dat cho');
    }

    final paymentRaw = data['payment'];
    ReservationPaymentDto? payment;
    if (paymentRaw is Map<String, dynamic>) {
      payment = ReservationPaymentDto.fromJson(paymentRaw);
    }

    final slotOverviewRaw = data['slot_overview'];
    SlotOverviewDto? slotOverview;
    if (slotOverviewRaw is Map<String, dynamic>) {
      slotOverview = SlotOverviewDto.fromJson(slotOverviewRaw);
    }

    return CreateReservationResult(
      reservation: ParkingReservationDto.fromJson(reservation),
      payment: payment,
      slotOverview: slotOverview,
    );
  }

  Future<ReservationPaymentDto> createReservationPayment({
    required int reservationId,
  }) async {
    final response = await _client.post(
      '/parking/reservations/$reservationId/payment',
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tao thanh toan khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tao thanh toan khong hop le');
    }

    final payment = data['payment'];
    if (payment is! Map<String, dynamic>) {
      throw const BackendException('Khong tim thay thong tin thanh toan');
    }

    return ReservationPaymentDto.fromJson(payment);
  }

  Future<ReservationPaymentDto> createSessionPayment({
    required int sessionId,
  }) async {
    final response = await _client.post(
      '/payment/create',
      data: {'session_id': sessionId},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tao thanh toan khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi tao thanh toan khong hop le');
    }

    return ReservationPaymentDto.fromJson(data);
  }

  Future<ReservationPaymentStatusResult> checkReservationPaymentStatus({
    required String paymentCode,
  }) async {
    final response = await _client.get(
      '/parking/reservations/payment/status/$paymentCode',
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi kiem tra thanh toan khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi kiem tra thanh toan khong hop le');
    }

    final status = _normalizeStatus(data['status']);

    final paymentRaw = data['payment'];
    final payment = (paymentRaw is Map<String, dynamic>)
        ? ReservationPaymentDto.fromJson(paymentRaw)
        : null;

    return ReservationPaymentStatusResult(status: status, payment: payment);
  }

  Future<ReservationPaymentStatusResult> verifyReservationPaymentStatus({
    required String paymentCode,
  }) async {
    final response = await _client.post(
      '/parking/reservations/payment/verify',
      data: {'payment_code': paymentCode},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi xac minh thanh toan khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi xac minh thanh toan khong hop le');
    }

    final status = _normalizeStatus(data['status']);
    final paymentRaw = data['payment'];
    final payment = (paymentRaw is Map<String, dynamic>)
        ? ReservationPaymentDto.fromJson(paymentRaw)
        : null;

    return ReservationPaymentStatusResult(status: status, payment: payment);
  }

  Future<ReservationPaymentStatusResult> checkSessionPaymentStatus({
    required String paymentCode,
  }) async {
    final response = await _client.get('/payment/status/$paymentCode');

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi kiem tra thanh toan khong hop le');
    }

    final status = _normalizeStatus(body['status']);

    final paymentRaw = body['payment'];
    final payment = (paymentRaw is Map<String, dynamic>)
        ? ReservationPaymentDto.fromJson(paymentRaw)
        : null;

    return ReservationPaymentStatusResult(status: status, payment: payment);
  }

  Future<ReservationPaymentStatusResult> verifySessionPaymentStatus({
    required String paymentCode,
  }) async {
    final response = await _client.post(
      '/payment/verify',
      data: {'payment_code': paymentCode},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi xac minh thanh toan khong hop le');
    }

    final status = _normalizeStatus(body['status']);

    final data = body['data'];
    final payment = (data is Map<String, dynamic>)
        ? ReservationPaymentDto.fromJson(data)
        : null;

    return ReservationPaymentStatusResult(status: status, payment: payment);
  }
}
