// lib/features/pahlawan/pahlawans_edit_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/models/pahlawan_model.dart';
import '../../providers/pahlawan_provider.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class PahlawansEditScreen extends StatefulWidget {
  const PahlawansEditScreen({super.key, required this.pahlawanId});

  final String pahlawanId; // UUID

  @override
  State<PahlawansEditScreen> createState() => _PahlawansEditScreenState();
}

class _PahlawansEditScreenState extends State<PahlawansEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _asalDaerahController = TextEditingController();
  final _masaHidupController = TextEditingController();
  final _perjuanganController = TextEditingController();
  final _deskripsiController = TextEditingController();

  File? _newImageFile;        // mobile
  Uint8List? _newImageBytes;  // web & preview
  String _newImageFilename = 'image.jpg';
  bool _isLoading = false;
  bool _isInitialized = false;

  bool get _hasNewImage => _newImageBytes != null || _newImageFile != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isInitialized) {
        context.read<PahlawanProvider>().loadPahlawanById(widget.pahlawanId);
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _asalDaerahController.dispose();
    _masaHidupController.dispose();
    _perjuanganController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  void _populateForm(PahlawanModel pahlawan) {
    if (_isInitialized) return;
    _namaController.text = pahlawan.nama;
    _asalDaerahController.text = pahlawan.asalDaerah;
    _masaHidupController.text = pahlawan.masaHidup;
    _perjuanganController.text = pahlawan.perjuanganUtama;
    _deskripsiController.text = pahlawan.deskripsi;
    _isInitialized = true;
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _newImageBytes = bytes;
      _newImageFilename = picked.name;
      _newImageFile = kIsWeb ? null : File(picked.path);
    });
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(PahlawanModel original) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await context.read<PahlawanProvider>().editPahlawan(
      id: original.id!,
      nama: _namaController.text.trim(),
      asalDaerah: _asalDaerahController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      perjuanganUtama: _perjuanganController.text.trim(),
      masaHidup: _masaHidupController.text.trim(),
      // null di keduanya = server pertahankan gambar lama
      imageFile: _newImageFile,
      imageBytes: _newImageBytes,
      imageFilename: _newImageFilename,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pahlawan berhasil diperbarui.')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<PahlawanProvider>().errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<PahlawanProvider>(
      builder: (context, provider, _) {
        final pahlawan = provider.selectedPahlawan;

        if (pahlawan != null) _populateForm(pahlawan);

        return Scaffold(
          appBar: const TopAppBarWidget(
            title: 'Edit Pahlawan',
            showBackButton: true,
          ),
          body: pahlawan == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Preview Gambar ──
                  GestureDetector(
                    onTap: _showImageSourceSheet,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Gambar baru (bytes) jika sudah dipilih,
                            // atau gambar lama dari URL API
                            _hasNewImage
                                ? Image.memory(
                                    _newImageBytes!,
                                    fit: BoxFit.cover,
                                  )
                                : (_newImageFile != null
                                    ? Image.file(
                                        _newImageFile!,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.network(
                                        pahlawan.gambar,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.person,
                                          size: 48,
                                          color: colorScheme.primary,
                                        ),
                                      )),
                            // Overlay untuk menunjukkan bisa diubah
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(alpha: 0.8),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: colorScheme.onPrimary,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildField(
                    controller: _namaController,
                    label: 'Nama Pahlawan',
                    hint: 'Contoh: Soekarno',
                    icon: Icons.person_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _asalDaerahController,
                    label: 'Asal Daerah',
                    hint: 'Contoh: Jawa Timur',
                    icon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _masaHidupController,
                    label: 'Masa Hidup',
                    hint: 'Contoh: 1901 - 1945',
                    icon: Icons.history_edu_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _perjuanganController,
                    label: 'Perjuangan Utama',
                    hint: 'Contoh: Memperjuangkan kemerdekaan',
                    icon: Icons.flag_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _deskripsiController,
                    label: 'Deskripsi',
                    hint: 'Deskripsikan pahlawan ini...',
                    icon: Icons.description_outlined,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isLoading ? null : () => _submit(pahlawan),
                    icon: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.save_outlined),
                    label: Text(_isLoading ? 'Menyimpan...' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label tidak boleh kosong.';
        }
        return null;
      },
    );
  }
}