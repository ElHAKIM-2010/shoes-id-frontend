import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/shoe.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../services/shoe_service.dart';
import '../../widgets/brand_mark.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/message_state.dart';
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
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk lagi untuk melanjutkan pemesanan.',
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return RefreshIndicator(
              color: AppColors.sepatu,
              onRefresh: _loadShoes,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _HomeHeader(auth: auth, onLogout: _confirmLogout),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Cari sepatu kesukaanmu',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Hapus pencarian',
                                      onPressed: _searchController.clear,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final category in _categories)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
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
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Expanded(
                                child: Text(
                                  'DROP TERBARU',
                                  style: TextStyle(
                                    color: AppColors.darkBrown,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              if (!_isLoading && _errorMessage == null)
                                Text(
                                  '${visibleShoes.length} sepatu',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  if (_isLoading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.sepatu,
                        ),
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
                        message:
                            'Coba kata kunci lain atau pilih "Semua" ya.',
                        actionLabel: 'Reset filter',
                        onAction: _resetFilter,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      sliver: SliverList.separated(
                        itemCount: visibleShoes.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: AppColors.line,
                        ),
                        itemBuilder: (context, index) => ShoeListTile(
                          shoe: visibleShoes[index],
                          onTap: () => _openDetail(visibleShoes[index]),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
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
      padding: const EdgeInsets.fromLTRB(20, 14, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: BrandMark(iconSize: 39)),
              IconButton(
                tooltip: 'Keluar',
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded),
                color: AppColors.sepatu,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              color: AppColors.darkBrown,
              borderRadius: BorderRadius.circular(8),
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
                          color: AppColors.cream.withValues(alpha: 0.72),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'STEP UP\nYOUR GAME',
                        style: TextStyle(
                          color: AppColors.paper,
                          fontSize: 30,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Sneakers Nike ori, harga bersahabat.',
                        style: TextStyle(
                          color: AppColors.cream.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/shoes.jpg',
                    width: 112,
                    height: 132,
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

class ShoeListTile extends StatelessWidget {
  final ShoeItem shoe;
  final VoidCallback? onTap;

  const ShoeListTile({super.key, required this.shoe, this.onTap});

  @override
  Widget build(BuildContext context) {
    final Widget image = shoe.imageUrl == null
        ? Image.asset(
            'assets/images/shoes.jpg',
            width: 84,
            height: 84,
            fit: BoxFit.cover,
          )
        : Image.network(
            shoe.imageUrl!,
            width: 84,
            height: 84,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Image.asset(
              'assets/images/shoes.jpg',
              width: 84,
              height: 84,
              fit: BoxFit.cover,
            ),
          );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: image,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${shoe.brand} • ${shoe.category.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shoe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.darkBrown,
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ukuran ${shoe.sizes.take(3).join('/')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        formatRupiah(shoe.price),
                        style: const TextStyle(
                          color: AppColors.sepatu,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (shoe.isAvailable)
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
