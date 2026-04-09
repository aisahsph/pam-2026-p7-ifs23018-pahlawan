// lib/core/constants/api_constants.dart

/// Konstanta untuk konfigurasi API
class ApiConstants {
  ApiConstants._();

  /// Base URL API Delcom Plants
  /// Modifikasi username `ifs23018` sesuai dengan username kamu.
  static const String baseUrl =
      'https://pam-2026-p4-ifs23018-be.s1if.site:8080';

  /// Endpoint plants
  static const String plants = '/plants';

  /// Endpoint detail / edit / delete plant by UUID
  static String plantById(String id) => '/plants/$id';

  /// Endpoint gambar plant by UUID
  static String plantImage(String id) => '/plants/$id/image';

  /// Endpoint pahlawan
  static const String pahlawan = '/pahlawan';

  /// Endpoint detail / edit / delete pahlawan by UUID
  static String pahlawanById(String id) => '/pahlawan/$id';

  /// Endpoint gambar pahlawan by UUID
  static String pahlawanImage(String id) => '/pahlawan/$id/image';
}