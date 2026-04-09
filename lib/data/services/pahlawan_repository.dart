// lib/data/services/pahlawan_repository.dart

import 'dart:io';
import 'dart:typed_data';
import '../models/pahlawan_model.dart';
import '../models/api_response_model.dart';
import 'pahlawan_service.dart';

class PahlawanRepository {
  PahlawanRepository({PahlawanService? service})
      : _service = service ?? PahlawanService();

  final PahlawanService _service;

  Future<ApiResponse<List<PahlawanModel>>> getPahlawans({String search = ''}) async {
    try {
      return await _service.getPahlawans(search: search);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<PahlawanModel>> getPahlawanById(String id) async {
    try {
      return await _service.getPahlawanById(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<String>> createPahlawan({
    required String nama,
    required String asalDaerah,
    required String deskripsi,
    required String perjuanganUtama,
    required String masaHidup,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.createPahlawan(
        nama: nama,
        asalDaerah: asalDaerah,
        deskripsi: deskripsi,
        perjuanganUtama: perjuanganUtama,
        masaHidup: masaHidup,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> updatePahlawan({
    required String id,
    required String nama,
    required String asalDaerah,
    required String deskripsi,
    required String perjuanganUtama,
    required String masaHidup,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.updatePahlawan(
        id: id,
        nama: nama,
        asalDaerah: asalDaerah,
        deskripsi: deskripsi,
        perjuanganUtama: perjuanganUtama,
        masaHidup: masaHidup,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> deletePahlawan(String id) async {
    try {
      return await _service.deletePahlawan(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }
}