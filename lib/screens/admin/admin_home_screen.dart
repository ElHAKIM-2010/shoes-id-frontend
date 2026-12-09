import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/shoe.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../services/shoe_service.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/message_state.dart';
import '../../widgets/brand_mark.dart';
import '../shoe_detail_screen.dart';
import 'admin_shoe_form_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late final ShoeService _shoeService;
  final _searchController = TextEditingController();

  List<ShoeItem> _shoes = [];
  String _query = '';
  String _selectedCategory = 'Semua';
  bool _isLoading = true;
  String? _errorMessage;
  int? _deletingShoeId;

  @override
  void initState() {
    super.initState();
    _shoeService = context.read<ShoeService>();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text);
    });
    _loadShoes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadShoes({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final shoes = await _shoeService.fetchShoes();
      if (!mounted) return;

      setState(() {
        _shoes = shoes;
        _errorMessage = null;
        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = 'Semua';
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<String> get _categories => [
    'Semua',
    ...<String>{for (final shoe in _shoes) shoe.category},
  ];

  List<ShoeItem> get _visibleShoes {
    final query = _query.trim().toLowerCase();

    return _shoes.where((shoe) {
      final matchesCategory =
          _selectedCategory == 'Semua' || shoe.category == _selectedCategory;
      final searchable =
          '${shoe.name} ${shoe.description ?? ''} ${shoe.category}'
              .toLowerCase();
      return matchesCategory && searchable.contains(query);
    }).toList();
  }

  Future<void> _openForm(ShoeItem? shoe) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminShoeFormScreen(
          shoe: shoe,
          categories: _categories
              .where((category) => category != 'Semua')
              .toList(),
        ),
      ),
    );

    if (changed == true && mounted) {
      await _loadShoes(showLoader: false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              shoe == null
                  ? 'Sepatu berhasil ditambahkan'
                  : 'Sepatu berhasil diperbarui',
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  Future<void> _openDetail(ShoeItem shoe) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ShoeDetailScreen(shoe: shoe, isAdmin: true),
      ),
    );

    if (changed == true && mounted) {
      await _loadShoes(showLoader: false);
    }
  }

  Future<void> _confirmDelete(ShoeItem shoe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Hapus sepatu ini?',
          style: headlineStyle(size: 18),
        ),
        content: Text(
          '${shoe.name} bakal dihapus permanen. Yakin?',
          style: const TextStyle(color: AppColors.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingShoeId = shoe.id);
    try {
      await _shoeService.deleteShoe(shoe.id);
      if (!mounted) return;

      setState(() => _shoes.removeWhere((item) => item.id == shoe.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${shoe.name} berhasil dihapus'),
          backgroundColor: AppColors.primary,
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingShoeId = null);
      }
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Keluar dari akun?',
          style: headlineStyle(size: 18),
        ),
        content: const Text(
          'Kamu perlu masuk lagi untuk membuka dashboard admin.',
          style: TextStyle(color: AppColors.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final visibleShoes = _visibleShoes;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadShoes,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _AdminHeader(
                  auth: auth,
                  shoeCount: _shoes.length,
                  availableCount: _shoes
                      .where((shoe) => shoe.isAvailable)
                      .length,
                  onAdd: () => _openForm(null),
                  onLogout: _confirmLogout,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SearchField(controller: _searchController),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final category in _categories)
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: ChoiceChip(
                                  label: Text(category),
                                  selected: _selectedCategory == category,
                                  onSelected: (_) {
                                    setState(
                                      () => _selectedCategory = category,
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Daftar Sepatu',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          if (!_isLoading && _errorMessage == null)
                            Text(
                              '${visibleShoes.length} sepatu',
                              style: const TextStyle(
                                color: AppColors.slate,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (_errorMessage != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Sepatu belum bisa dimuat',
                    message: _errorMessage!,
                    actionLabel: 'Coba lagi',
                    onAction: _loadShoes,
                  ),
                )
              else if (_shoes.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageState(
                    icon: Icons.directions_run_outlined,
                    title: 'Belum ada sepatu',
                    message: 'Tambah sepatu dulu biar customer bisa beli.',
                    actionLabel: 'Tambah',
                    onAction: () => _openForm(null),
                  ),
                )
              else if (visibleShoes.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageState(
                    icon: Icons.search_off_rounded,
                    title: 'Gak ketemu',
                    message: 'Coba kata kunci lain atau pilih "Semua".',
                    actionLabel: 'Reset',
                    onAction: () {
                      _searchController.clear();
                      setState(() => _selectedCategory = 'Semua');
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: visibleShoes.length,
                    itemBuilder: (context, index) {
                      final shoe = visibleShoes[index];
                      return _AdminShoeCard(
                        shoe: shoe,
                        isDeleting: _deletingShoeId == shoe.id,
                        onView: () => _openDetail(shoe),
                        onEdit: _deletingShoeId == null
                            ? () => _openForm(shoe)
                            : null,
                        onDelete: _deletingShoeId == null
                            ? () => _confirmDelete(shoe)
                            : null,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  final AuthProvider auth;
  final int shoeCount;
  final int availableCount;
  final VoidCallback onAdd;
  final VoidCallback onLogout;

  const _AdminHeader({
    required this.auth,
    required this.shoeCount,
    required this.availableCount,
    required this.onAdd,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: BrandMark(iconSize: 36)),
              IconButton(
                tooltip: 'Keluar',
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded),
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: cardDecoration(
              color: AppColors.ink,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${auth.user?.firstName ?? 'Admin'}.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'KELOLA\nSEPATU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tambah, edit, atur ketersediaan sepatu.',
                  style: TextStyle(
                    color: Color(0xB3FFFFFF),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _AdminStat(
                        label: 'Total sepatu',
                        value: '$shoeCount',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminStat(
                        label: 'Tersedia',
                        value: '$availableCount',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.paper,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text(
                    'Tambah',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  final String label;
  final String value;

  const _AdminStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: AppColors.slate,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminShoeCard extends StatelessWidget {
  final ShoeItem shoe;
  final bool isDeleting;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _AdminShoeCard({
    required this.shoe,
    required this.isDeleting,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.fog),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: _AdminShoeImage(shoe: shoe),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.ink.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.remove_red_eye_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                  if (!shoe.isAvailable)
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'HABIS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                shoe.category.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                shoe.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatRupiah(shoe.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: shoe.isAvailable
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      shoe.isAvailable ? 'Tersedia' : 'Habis',
                      style: TextStyle(
                        color: shoe.isAvailable
                            ? AppColors.success
                            : AppColors.danger,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      tooltip: 'Edit ${shoe.name}',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Hapus ${shoe.name}',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outlined, size: 18, color: AppColors.danger),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminShoeImage extends StatelessWidget {
  final ShoeItem shoe;

  const _AdminShoeImage({required this.shoe});

  @override
  Widget build(BuildContext context) {
    if (shoe.imageUrl != null) {
      return Image.network(
        shoe.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Image.asset(
      'assets/images/shoes.jpg',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => ColoredBox(
        color: const Color(0xFFF5F5F5),
        child: Center(
          child: Icon(
            Icons.directions_run_rounded,
            color: AppColors.primary.withValues(alpha: 0.6),
            size: 32,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(
        color: AppColors.paper,
        radius: 16,
        border: Border.all(color: AppColors.fog),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Cari sepatu...',
          hintStyle: const TextStyle(
            color: AppColors.slate,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: AppColors.slate,
                ),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}