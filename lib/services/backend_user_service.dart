import '../models/backend/parking_reservation_dto.dart';
import '../models/backend/parking_session_dto.dart';
import '../models/backend/user_profile_dto.dart';
import '../models/backend/user_vehicle_dto.dart';
import 'backend_http_client.dart';

class BackendUserService {
  BackendUserService._();

  static final BackendUserService instance = BackendUserService._();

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

  Future<UserProfileDto> getMyProfile() async {
    final response = await _client.get('/auth/profile');

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi ho so khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi ho so khong hop le');
    }

    return UserProfileDto.fromJson(data);
  }

  Future<List<UserVehicleDto>> listVehicles() async {
    final response = await _client.get('/auth/vehicles');

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi danh sach bien so khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi danh sach bien so khong hop le');
    }

    final rawList = data['vehicles'];
    if (rawList is! List) return const [];

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(UserVehicleDto.fromJson)
        .toList();
  }

  Future<UserVehicleDto> addVehicle({
    required String licensePlate,
    String vehicleType = 'motorbike',
  }) async {
    final response = await _client.post(
      '/auth/vehicles',
      data: {'licensePlate': licensePlate, 'vehicleType': vehicleType},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi them bien so khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi them bien so khong hop le');
    }

    final vehicle = data['vehicle'];
    if (vehicle is! Map<String, dynamic>) {
      throw const BackendException('Khong tim thay bien so vua tao');
    }

    return UserVehicleDto.fromJson(vehicle);
  }

  Future<void> deleteVehicle(int id) async {
    await _client.delete('/auth/vehicles/$id');
  }

  Future<UserVehicleDto> setDefaultVehicle(int id) async {
    final response = await _client.post('/auth/vehicles/$id/default');

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi cap nhat mac dinh khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi cap nhat mac dinh khong hop le');
    }

    final vehicle = data['vehicle'];
    if (vehicle is! Map<String, dynamic>) {
      throw const BackendException('Khong tim thay bien so da cap nhat');
    }

    return UserVehicleDto.fromJson(vehicle);
  }

  Future<List<ParkingSessionDto>> listMySessions({
    String? status,
    int limit = 200,
  }) async {
    final response = await _client.get(
      '/auth/sessions',
      queryParameters: {
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        'limit': limit,
      },
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi danh sach session khong hop le');
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackendException('Phan hoi danh sach session khong hop le');
    }

    final rawList = data['sessions'];
    if (rawList is! List) return const [];

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ParkingSessionDto.fromJson)
        .toList();
  }

  Future<List<ParkingReservationDto>> listMyReservations({
    String? licensePlate,
    String? status,
    int limit = 200,
  }) async {
    final response = await _client.get(
      '/auth/reservations',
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
}
