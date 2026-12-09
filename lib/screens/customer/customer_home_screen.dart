import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/shoe.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../services/shoe_service.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/message_state.dart';
import '../../widgets/shoe_card.dart';
import '../shoe_detail_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  late final ShoeService _shoeService;
  final _searchController = TextEditingController();

  List<ShoeItem> _shoes = [];
  String _query = '';
  String _selectedCategory = 'Semua';
  bool _isLoading = true;
  String? _errorMessage;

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

  Future<void> _confirmLogout() async {
    final auth = context.read<AuthProvider>();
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
          'Kamu perlu masuk lagi untuk melanjutkan pemesanan.',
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

    if (confirmed ?? false) {
      await auth.logout();
    }
  }

  void _resetFilter() {
    _searchController.clear();
    setState(() => _selectedCategory = 'Semua');
  }

  Future<void> _openDetail(ShoeItem shoe) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ShoeDetailScreen(shoe: shoe)),
    );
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
                child: _HomeHeader(auth: auth, onLogout: _confirmLogout),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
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
                              'DROP TERBARU',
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
                    title: 'Belum ada sepatu nih',
                    message: 'Admin belum upload sepatu. Refresh aja nanti ya.',
                    actionLabel: 'Refresh',
                    onAction: _loadShoes,
                  ),
                )
              else if (visibleShoes.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageState(
                    icon: Icons.search_off_rounded,
                    title: 'Gak ketemu',
                    message: 'Coba kata kunci lain atau pilih "Semua" ya.',
                    actionLabel: 'Reset filter',
                    onAction: _resetFilter,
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
                    itemBuilder: (context, index) => ShoeCard(
                      shoe: visibleShoes[index],
                      showLike: true,
                      onTap: () => _openDetail(visibleShoes[index]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final AuthProvider auth;
  final VoidCallback onLogout;

  const _HomeHeader({required this.auth, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 11
        ? 'Selamat pagi'
        : hour < 15
        ? 'Selamat siang'
        : hour < 19
        ? 'Selamat sore'
        : 'Selamat malam';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: BrandMark(iconSize: 36)),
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
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting, ${auth.user?.firstName ?? 'Kamu'}.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'STEP UP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sneakers Nike ori, harga bersahabat.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/shoes.jpg',
                    width: 100,
                    height: 118,
                    fit: BoxFit.cover,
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
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Cari sepatu kesukaanmu',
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