// lib/data/models/pahlawan_model.dart

import '../../core/constants/api_constants.dart';

/// Model data untuk pahlawan nasional
/// Menggunakan immutable class (best practice Flutter/Dart)
class PahlawanModel {
  const PahlawanModel({
    this.id,
    required this.nama,
    required this.asalDaerah,
    required this.pathGambar,
    required this.deskripsi,
    required this.perjuanganUtama,
    required this.masaHidup,
  });

  /// UUID dari database, contoh: "550e8400-e29b-41d4-a716-446655440000"
  final String? id;
  final String nama;
  final String asalDaerah;

  /// Path relatif file di server, contoh: "uploads/pahlawan/uuid.png"
  final String pathGambar;

  final String deskripsi;
  final String perjuanganUtama;
  final String masaHidup;

  /// URL publik gambar untuk dibuka di UI.
  String get gambar {
    if (pathGambar.isNotEmpty && pathGambar.startsWith('http')) return pathGambar;
    if (id != null && id!.isNotEmpty) {
      return '${ApiConstants.baseUrl}${ApiConstants.pahlawanImage(id!)}';
    }
    if (pathGambar.isNotEmpty) {
      final normalizedPath = pathGambar.startsWith('/') ? pathGambar : '/$pathGambar';
      return '${ApiConstants.baseUrl}$normalizedPath';
    }
    return '';
  }

  /// Membuat PahlawanModel dari JSON (response API)
  /// Key JSON menggunakan camelCase sesuai response Ktor
  factory PahlawanModel.fromJson(Map<String, dynamic> json) {
    return PahlawanModel(
      id: json['id'] as String?,
      nama: json['nama'] as String? ?? '',
      asalDaerah: json['asalDaerah'] as String? ?? '',
      pathGambar: json['pathGambar'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      perjuanganUtama: json['perjuanganUtama'] as String? ?? '',
      masaHidup: json['masaHidup'] as String? ?? '',
    );
  }

  /// Metode copyWith memudahkan pembuatan objek baru dengan data yang diubah sebagian
  PahlawanModel copyWith({
    String? id,
    String? nama,
    String? asalDaerah,
    String? pathGambar,
    String? deskripsi,
    String? perjuanganUtama,
    String? masaHidup,
  }) {
    return PahlawanModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      asalDaerah: asalDaerah ?? this.asalDaerah,
      pathGambar: pathGambar ?? this.pathGambar,
      deskripsi: deskripsi ?? this.deskripsi,
      perjuanganUtama: perjuanganUtama ?? this.perjuanganUtama,
      masaHidup: masaHidup ?? this.masaHidup,
    );
  }

  /// Mengubah objek menjadi JSON untuk dikirim ke API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'asalDaerah': asalDaerah,
      'pathGambar': pathGambar,
      'deskripsi': deskripsi,
      'perjuanganUtama': perjuanganUtama,
      'masaHidup': masaHidup,
    };
  }

  @override
  String toString() {
    return 'PahlawanModel(id: $id, nama: $nama, asalDaerah: $asalDaerah, pathGambar: $pathGambar, deskripsi: $deskripsi, perjuanganUtama: $perjuanganUtama, masaHidup: $masaHidup)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PahlawanModel &&
        other.id == id &&
        other.nama == nama &&
        other.asalDaerah == asalDaerah &&
        other.pathGambar == pathGambar &&
        other.deskripsi == deskripsi &&
        other.perjuanganUtama == perjuanganUtama &&
        other.masaHidup == masaHidup;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        nama.hashCode ^
        asalDaerah.hashCode ^
        pathGambar.hashCode ^
        deskripsi.hashCode ^
        perjuanganUtama.hashCode ^
        masaHidup.hashCode;
  }
}