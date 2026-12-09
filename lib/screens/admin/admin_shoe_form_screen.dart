import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/shoe.dart';
import '../../services/api_exception.dart';
import '../../services/shoe_service.dart';
import '../../widgets/primary_button.dart';

class AdminShoeFormScreen extends StatefulWidget {
  final ShoeItem? shoe;
  final List<String> categories;

  const AdminShoeFormScreen({super.key, this.shoe, this.categories = const []});

  @override
  State<AdminShoeFormScreen> createState() => _AdminShoeFormScreenState();
}

class _AdminShoeFormScreenState extends State<AdminShoeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();
  final _sizesController = TextEditingController();

  bool _isAvailable = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final shoe = widget.shoe;
    if (shoe != null) {
      _nameController.text = shoe.name;
      _descriptionController.text = shoe.description ?? '';
      _priceController.text = shoe.price == shoe.price.roundToDouble()
          ? shoe.price.toStringAsFixed(0)
          : shoe.price.toString();
      _imageUrlController.text = shoe.imageUrl ?? '';
      _categoryController.text = shoe.category;
      _brandController.text = shoe.brand;
      _sizesController.text = shoe.sizes.join(', ');
      _isAvailable = shoe.isAvailable;
    } else {
      _brandController.text = 'Nike';
      _sizesController.text = '40,41,42,43,44';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _categoryController.dispose();
    _brandController.dispose();
    _sizesController.dispose();
    super.dispose();
  }

  double? _parsePrice(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = _parsePrice(_priceController.text);
    if (price == null || !price.isFinite || price < 0) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final shoeService = context.read<ShoeService>();
    final name = _nameController.text;
    final description = _descriptionController.text;
    final imageUrl = _imageUrlController.text;
    final category = _categoryController.text;
    final brand = _brandController.text;
    final sizes = _sizesController.text;

    try {
      final shoe = widget.shoe;
      if (shoe == null) {
        await shoeService.createShoe(
          name: name,
          description: description,
          price: price,
          imageUrl: imageUrl,
          category: category,
          brand: brand,
          sizes: sizes,
          isAvailable: _isAvailable,
        );
      } else {
        await shoeService.updateShoe(
          shoe.id,
          name: name,
          description: description,
          price: price,
          imageUrl: imageUrl,
          category: category,
          brand: brand,
          sizes: sizes,
          isAvailable: _isAvailable,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.shoe != null;
    final suggestions = <String>{
      'Running',
      'Lifestyle',
      'Basketball',
      'Lainnya',
      ...widget.categories,
    }.toList();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Sepatu' : 'Tambah Sepatu',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: const BackButton(color: AppColors.ink),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_errorMessage != null) ...[
                        _ErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 18),
                      ],
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nama sepatu',
                          hintText: 'Contoh: Nike Air Zoom',
                          prefixIcon: Icon(Icons.directions_run_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama sepatu wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _categoryController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          hintText: 'Running, Lifestyle, Basketball',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Kategori wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final category in suggestions)
                            ActionChip(
                              label: Text(category),
                              onPressed: _isSaving
                                  ? null
                                  : () => _categoryController.text = category,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Harga',
                          hintText: 'Contoh: 1500000',
                          prefixText: 'Rp ',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (value) {
                          final price = _parsePrice(value ?? '');
                          if (price == null || !price.isFinite || price < 0) {
                            return 'Harga harus berupa angka tidak negatif';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                          hintText:
                              'Jelaskan bahan, model, atau keunggulan sepatu',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _imageUrlController,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'URL gambar',
                          hintText: 'https://...',
                          helperText:
                              'Tempel tautan file gambar, bukan halaman artikel',
                          helperMaxLines: 2,
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                        validator: (value) {
                          final imageUrl = value?.trim() ?? '';
                          if (imageUrl.isEmpty) return null;

                          final uri = Uri.tryParse(imageUrl);
                          if (uri == null ||
                              !uri.hasAuthority ||
                              (uri.scheme != 'http' && uri.scheme != 'https')) {
                            return 'Gunakan URL lengkap dengan http:// atau https://';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _brandController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Brand',
                          hintText: 'Nike',
                          prefixIcon: Icon(Icons.sell_outlined),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.length > 50) {
                            return 'Brand maksimal 50 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _sizesController,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          labelText: 'Ukuran tersedia (EUR)',
                          hintText: '40,41,42,43,44',
                          helperText:
                              'Pisahkan dengan koma, contoh: 40, 41, 42.5, 43',
                          prefixIcon: Icon(Icons.straighten_outlined),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Ukuran wajib diisi';
                          }
                          final tokens = text
                              .split(',')
                              .map((t) => t.trim())
                              .where((t) => t.isNotEmpty)
                              .toList();
                          if (tokens.isEmpty ||
                              tokens.any(
                                (t) => !RegExp(r'^\d+(\.\d)?$').hasMatch(t),
                              )) {
                            return 'Format ukuran tidak valid, pisahkan dengan koma';
                          }
                          return null;
                        },
                      ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _imageUrlController,
                        builder: (context, value, child) {
                          final imageUrl = value.text.trim();
                          if (imageUrl.isEmpty) return const SizedBox.shrink();

                          final uri = Uri.tryParse(imageUrl);
                          final isValidUrl =
                              uri != null &&
                              uri.hasAuthority &&
                              (uri.scheme == 'http' || uri.scheme == 'https');

                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 176,
                                color: AppColors.ash,
                                child: isValidUrl
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        loadingBuilder:
                                            (context, child, progress) =>
                                                progress == null
                                                ? child
                                                : const _PreviewMessage(
                                                    icon: Icons
                                                        .hourglass_top_rounded,
                                                    title: 'Memuat foto',
                                                    message:
                                                        'Foto sedang diambil dari tautan',
                                                  ),
                                        errorBuilder: (_, _, _) =>
                                            const _PreviewMessage(
                                              icon: Icons.link_off_rounded,
                                              title: 'Foto belum bisa dimuat',
                                              message:
                                                  'Gunakan tautan file gambar, bukan halaman artikel\nKlik kanan foto lalu salin alamat gambar',
                                            ),
                                      )
                                    : const _PreviewMessage(
                                        icon: Icons.link_rounded,
                                        title: 'Lengkapi URL gambar',
                                        message:
                                            'Gunakan alamat lengkap dengan http:// atau https://',
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      Material(
                        color: AppColors.paper,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.fog),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          value: _isAvailable,
                          onChanged: _isSaving
                              ? null
                              : (value) => setState(() => _isAvailable = value),
                          title: const Text(
                            'Tersedia untuk dipesan',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            'Matikan jika sepatu sedang habis.',
                            style: TextStyle(color: AppColors.slate),
                          ),
                          activeThumbColor: AppColors.primary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: isEditing ? 'Simpan' : 'Tambah',
                        icon: Icons.save_outlined,
                        isLoading: _isSaving,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _PreviewMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.slate,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}