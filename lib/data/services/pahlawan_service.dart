// lib/data/services/pahlawan_service.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/pahlawan_model.dart';
import '../models/api_response_model.dart';
import '../../core/constants/api_constants.dart';

class PahlawanService {
  PahlawanService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ApiResponse<List<PahlawanModel>>> getPahlawans({String search = ''}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.pahlawan}')
        .replace(queryParameters: search.isNotEmpty ? {'search': search} : null);

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final List<dynamic> jsonList = dataMap['pahlawans'] as List<dynamic>;
      final pahlawans = jsonList
          .map((e) => PahlawanModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: pahlawans,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<PahlawanModel>> getPahlawanById(String id) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.pahlawanById(id)}');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final pahlawan = PahlawanModel.fromJson(dataMap['pahlawan'] as Map<String, dynamic>);
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: pahlawan,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  // POST /pahlawan — multipart/form-data
  // Mobile : gunakan imageFile (File)
  // Web    : gunakan imageBytes (Uint8List)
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
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.pahlawan}');

    final request = http.MultipartRequest('POST', uri)
      ..fields['nama'] = nama
      ..fields['asalDaerah'] = asalDaerah
      ..fields['deskripsi'] = deskripsi
      ..fields['perjuanganUtama'] = perjuanganUtama
      ..fields['masaHidup'] = masaHidup;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Pahlawan berhasil ditambahkan.',
        data: dataMap['pahlawanId'] as String,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  // PUT /pahlawan/:id — multipart/form-data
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
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.pahlawanById(id)}');

    final request = http.MultipartRequest('PUT', uri)
      ..fields['nama'] = nama
      ..fields['asalDaerah'] = asalDaerah
      ..fields['deskripsi'] = deskripsi
      ..fields['perjuanganUtama'] = perjuanganUtama
      ..fields['masaHidup'] = masaHidup;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Pahlawan berhasil diperbarui.',
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<void>> deletePahlawan(String id) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.pahlawanById(id)}');
    final response = await _client.delete(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Pahlawan berhasil dihapus.',
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  String _parseErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['message'] as String? ?? 'Terjadi kesalahan.';
    } catch (_) {
      return 'Terjadi kesalahan (${response.statusCode}).';
    }
  }
}