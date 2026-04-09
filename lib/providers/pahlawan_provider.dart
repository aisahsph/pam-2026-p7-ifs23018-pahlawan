// lib/providers/pahlawan_provider.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/pahlawan_model.dart';
import '../data/services/pahlawan_repository.dart';

enum PahlawanStatus { initial, loading, success, error }

class PahlawanProvider extends ChangeNotifier {
  PahlawanProvider({PahlawanRepository? repository})
      : _repository = repository ?? PahlawanRepository();

  final PahlawanRepository _repository;

  PahlawanStatus _status = PahlawanStatus.initial;
  List<PahlawanModel> _pahlawans = [];
  PahlawanModel? _selectedPahlawan;
  String _errorMessage = '';
  String _searchQuery = '';

  PahlawanStatus get status => _status;
  PahlawanModel? get selectedPahlawan => _selectedPahlawan;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<PahlawanModel> get pahlawans {
    if (_searchQuery.isEmpty) return List.unmodifiable(_pahlawans);
    return _pahlawans
        .where((p) => p.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void _setStatus(PahlawanStatus status) {
    _status = status;
    notifyListeners();
  }

  Future<void> loadPahlawans() async {
    _setStatus(PahlawanStatus.loading);
    final result = await _repository.getPahlawans();
    if (result.success && result.data != null) {
      _pahlawans = result.data!;
      _setStatus(PahlawanStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(PahlawanStatus.error);
    }
  }

  Future<void> loadPahlawanById(String id) async {
    _setStatus(PahlawanStatus.loading);
    final result = await _repository.getPahlawanById(id);
    if (result.success && result.data != null) {
      _selectedPahlawan = result.data;
      _setStatus(PahlawanStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(PahlawanStatus.error);
    }
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  Future<bool> addPahlawan({
    required String nama,
    required String asalDaerah,
    required String deskripsi,
    required String perjuanganUtama,
    required String masaHidup,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(PahlawanStatus.loading);
    final result = await _repository.createPahlawan(
      nama: nama,
      asalDaerah: asalDaerah,
      deskripsi: deskripsi,
      perjuanganUtama: perjuanganUtama,
      masaHidup: masaHidup,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadPahlawans();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(PahlawanStatus.error);
    return false;
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  // null di keduanya = server pertahankan gambar lama
  Future<bool> editPahlawan({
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
    _setStatus(PahlawanStatus.loading);
    final result = await _repository.updatePahlawan(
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
    if (result.success) {
      await loadPahlawans();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(PahlawanStatus.error);
    return false;
  }

  Future<bool> deletePahlawan(String id) async {
    _setStatus(PahlawanStatus.loading);
    final result = await _repository.deletePahlawan(id);
    if (result.success) {
      await loadPahlawans();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(PahlawanStatus.error);
    return false;
  }
}