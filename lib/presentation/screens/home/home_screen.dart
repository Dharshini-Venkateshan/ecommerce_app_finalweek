import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../../data/models/product_model.dart';
import '../../../core/theme/app_theme.dart';

// ─── Constants ───────────────────────────────────────────────────────────────
const _banners = [
  {'title': 'MEGA SALE', 'subtitle': 'Up to 50% off Electronics', 'emoji': '⚡', 'category': 'Electronics',
    'color1': 0xFF00C97A, 'color2': 0xFF007A4D},
  {'title': 'NEW DROPS', 'subtitle': 'Fresh fashion picks for you', 'emoji': '✦', 'category': 'Clothing',
    'color1': 0xFF00C8FF, 'color2': 0xFF0060A0},
  {'title': 'BOOK FEST', 'subtitle': 'Expand your mind today', 'emoji': '◈', 'category': 'Books',
    'color1': 0xFF9B5DE5, 'color2': 0xFF5A1FA0},
];

const _categories = [
  {'name': 'All',         'icon': Icons.apps_rounded},
  {'name': 'Electronics', 'icon': Icons.memory_rounded},
  {'name': 'Clothing',    'icon': Icons.checkroom_rounded},
  {'name': 'Books',       'icon': Icons.menu_book_rounded},
  {'name': 'Home & Garden','icon': Icons.weekend_rounded},
];

// ═══════════════════════════════════════════════════════════════════
//  HOME SCREEN
// ═══════════════════════════════════════════════════════════════════
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  String _selectedCategory = 'All';
  int    _currentBanner    = 0;
  String _searchQuery      = '';

  late final PageController _bannerCtrl;
  late final TextEditingController _searchCtrl;
  late final AnimationController _bgCtrl;
  late final AnimationController _auroraCtrl;

  @override
  void initState() {
    super.initState();
    _bannerCtrl  = PageController();
    _searchCtrl  = TextEditingController();
    _bgCtrl      = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _auroraCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();

    Future.microtask(() => ref.read(productsProvider.notifier).loadProducts());
    Future.delayed(const Duration(seconds: 2), _startBannerTimer);
  }

  void _startBannerTimer() {
    if (!mounted) return;
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      final next = (_currentBanner + 1) % _banners.length;
      _bannerCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      _startBannerTimer();
    });
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _searchCtrl.dispose();
    _bgCtrl.dispose();
    _auroraCtrl.dispose();
    super.dispose();
  }

  List<ProductModel> _filtered(List<ProductModel> all) {
    var list = _selectedCategory == 'All'
        ? all
        : all.where((p) => p.categoryName == _selectedCategory).toList();
    if (_searchQuery.isNotEmpty) {
      list = list.where((p) =>
        p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (p.categoryName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
      ).toList();
    }
    return list;
  }

  void _showSearch() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.glassBorder,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            NeonTextField(
              controller: _searchCtrl,
              label: 'Search products...',
              icon: Icons.search_rounded,
              action: TextInputAction.search,
              onFieldSubmitted: (v) {
                setState(() => _searchQuery = v);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() { _searchQuery = ''; _searchCtrl.clear(); });
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                        color: AppColors.surfaceHigh,
                      ),
                      child: const Center(
                        child: Text('Clear', style: TextStyle(
                            color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NeonButton(
                    label: 'Search',
                    height: 48,
                    onTap: () {
                      setState(() => _searchQuery = _searchCtrl.text);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.search_rounded, color: AppColors.bg, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final productsAsync = ref.watch(productsProvider);
    final cartCount = ref.watch(cartCountProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── Aurora bg ──────────────────────────────────────────
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
              painter: AuroraGlowPainter(_auroraCtrl.value), size: size),
          ),
          // ── Grid bg ────────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: GridBgPainter(_bgCtrl.value), size: size),
          ),

          // ── Main scrollable body ───────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // ── Custom AppBar ──────────────────────────────────
                _HomeAppBar(
                  user: user,
                  cartCount: cartCount,
                  searchQuery: _searchQuery,
                  onSearchTap: _showSearch,
                  onClearSearch: () {
                    setState(() { _searchQuery = ''; _searchCtrl.clear(); });
                  },
                  onSignOut: () => ref.read(currentUserProvider.notifier).signOut(),
                  onCartTap: () => context.push('/cart'),
                  onProfileTap: () => context.push('/profile'),
                  onLoginTap: () => context.push('/register'),
                ),

                // ── Scrollable content ─────────────────────────────
                Expanded(
                  child: productsAsync.when(
                    data: (products) {
                      final filtered  = _filtered(products);
                      final featured  = products.where((p) => p.stockQuantity > 30).toList();

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),

                            // ── Banner carousel ──────────────────────
                            _BannerCarousel(
                              controller: _bannerCtrl,
                              current: _currentBanner,
                              onPageChanged: (i) => setState(() => _currentBanner = i),
                              onTap: (cat) => setState(() {
                                _selectedCategory = cat; _searchQuery = '';
                              }),
                            ).animate().fadeIn(duration: 400.ms),

                            const SizedBox(height: 16),

                            // ── Category pills ───────────────────────
                            _CategoryPills(
                              selected: _selectedCategory,
                              onSelect: (c) => setState(() {
                                _selectedCategory = c; _searchQuery = '';
                              }),
                            ),

                            // ── Featured / Top Rated ──────────────────
                            if (featured.isNotEmpty && _searchQuery.isEmpty) ...[
                              const SizedBox(height: 24),
                              _SectionHeader(
                                title: 'Top Rated',
                                icon: Icons.auto_awesome_rounded,
                                onSeeAll: () => setState(() => _selectedCategory = 'All'),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 240,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  itemCount: featured.length,
                                  itemBuilder: (_, i) => _ProductCardHorizontal(
                                    product: featured[i],
                                    onTap: () => context.push('/product/${featured[i].id}'),
                                    onAddToCart: () => _addToCart(featured[i]),
                                  ).animate().fadeIn(delay: (i * 70).ms),
                                ),
                              ),
                            ],

                            const SizedBox(height: 24),

                            // ── All / Filtered products ───────────────
                            _SectionHeader(
                              title: _searchQuery.isNotEmpty
                                  ? 'Results (${filtered.length})'
                                  : (_selectedCategory == 'All' ? 'All Products' : _selectedCategory),
                              icon: _searchQuery.isNotEmpty
                                  ? Icons.search_rounded
                                  : Icons.grid_view_rounded,
                              onSeeAll: _searchQuery.isEmpty
                                  ? () => setState(() => _selectedCategory = 'All')
                                  : null,
                            ),

                            const SizedBox(height: 12),

                            if (filtered.isEmpty)
                              _EmptyState(
                                onClear: _searchQuery.isNotEmpty
                                    ? () => setState(() {
                                          _searchQuery = '';
                                          _searchCtrl.clear();
                                        })
                                    : null,
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.60,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, i) => _ProductCardGrid(
                                    product: filtered[i],
                                    onTap: () => context.push('/product/${filtered[i].id}'),
                                    onAddToCart: () => _addToCart(filtered[i]),
                                  ).animate()
                                      .fadeIn(delay: (i * 55).ms)
                                      .scaleXY(begin: 0.92, end: 1.0, curve: Curves.easeOut),
                                ),
                              ),

                            const SizedBox(height: 100),
                          ],
                        ),
                      );
                    },
                    loading: () => const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.neon, strokeWidth: 2),
                      ),
                    ),
                    error: (e, _) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: AppColors.error, size: 56),
                          const SizedBox(height: 16),
                          const Text('Error loading products',
                              style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 16),
                          NeonButton(
                            label: 'Retry',
                            onTap: () => ref.read(productsProvider.notifier).loadProducts(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Floating Bottom Nav ────────────────────────────────
          Positioned(
            bottom: 16,
            left: 20,
            right: 20,
            child: _FloatingBottomNav(
              cartCount: cartCount,
              isAdmin: user?.role == 'admin',
              onCart: () => context.push('/cart'),
              onProfile: () => context.push('/profile'),
              onAdmin: () => context.push('/admin'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCart(ProductModel product) async {
    try {
      await ref.read(cartProvider.notifier).addToCart(product.id, quantity: 1);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.neon, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text('${product.name} added to cart',
                  style: const TextStyle(color: AppColors.textPrimary))),
            ],
          ),
          action: SnackBarAction(
            label: 'View Cart',
            textColor: AppColors.neon,
            onPressed: () => context.push('/cart'),
          ),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}

// ─── Home AppBar ─────────────────────────────────────────────────────────────
class _HomeAppBar extends StatelessWidget {
  final dynamic user;
  final int cartCount;
  final String searchQuery;
  final VoidCallback onSearchTap;
  final VoidCallback onClearSearch;
  final VoidCallback onSignOut;
  final VoidCallback onCartTap;
  final VoidCallback onProfileTap;
  final VoidCallback onLoginTap; 

  const _HomeAppBar({
    required this.user,
    required this.cartCount,
    required this.searchQuery,
    required this.onSearchTap,
    required this.onClearSearch,
    required this.onSignOut,
    required this.onCartTap,
    required this.onProfileTap,
    required this.onLoginTap, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        children: [
          // ── Brand row ──────────────────────────────────────────
          Row(
            children: [
              // Logo
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.gradientNeon,
                  boxShadow: [BoxShadow(
                    color: AppColors.neon.withValues(alpha: 0.35),
                    blurRadius: 12, spreadRadius: 1,
                  )],
                ),
                child: const Icon(Icons.bolt_rounded, color: AppColors.bg, size: 18),
              ),
              const SizedBox(width: 10),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                child: const Text('NOVA',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900,
                      letterSpacing: 6, color: Colors.white)),
              ),
              const Spacer(),

              // ── Back / Login button — always visible top right ──
              GestureDetector(
                onTap: onLoginTap,
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.glassBorder),
                    color: AppColors.surface,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColors.neon, size: 18),
                ),
              ),

              const SizedBox(width: 8),

              // Cart icon
              Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    onTap: onCartTap,
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                        color: AppColors.surface,
                      ),
                      child: const Icon(Icons.shopping_bag_outlined,
                          color: AppColors.textSecondary, size: 20),
                    ),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      top: -4, right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.neon, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Center(
                          child: Text('$cartCount',
                            style: const TextStyle(color: AppColors.bg,
                                fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 8),

              // Profile icon
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: AppColors.gradientGlass,
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: const Icon(Icons.person_outline_rounded,
                      color: AppColors.neon, size: 20),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Search bar ────────────────────────────────────────
          GestureDetector(
            onTap: onSearchTap,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: searchQuery.isNotEmpty
                      ? AppColors.neon.withValues(alpha: 0.5)
                      : AppColors.glassBorder,
                ),
                color: AppColors.surface,
              ),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 14),
                    child: Icon(Icons.search_rounded,
                        color: AppColors.neonDim, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'Search products, categories...'
                          : 'Searching: $searchQuery',
                      style: TextStyle(
                        color: searchQuery.isEmpty
                            ? AppColors.textMuted
                            : AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: onClearSearch,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        width: 28, height: 28,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceHigh,
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: AppColors.textSecondary, size: 14),
                      ),
                    )
                  else
                    Container(
                      margin: const EdgeInsets.all(6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: AppColors.gradientNeon,
                      ),
                      child: const Text('Search',
                        style: TextStyle(color: AppColors.bg,
                            fontWeight: FontWeight.w700, fontSize: 11)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Banner Carousel ──────────────────────────────────────────────────────────
class _BannerCarousel extends StatelessWidget {
  final PageController controller;
  final int current;
  final void Function(int) onPageChanged;
  final void Function(String) onTap;

  const _BannerCarousel({
    required this.controller, required this.current,
    required this.onPageChanged, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: controller,
            onPageChanged: onPageChanged,
            itemCount: _banners.length,
            itemBuilder: (_, i) {
              final b = _banners[i];
              final c1 = Color(b['color1'] as int);
              final c2 = Color(b['color2'] as int);
              return GestureDetector(
                onTap: () => onTap(b['category'] as String),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [c1.withValues(alpha: 0.25), c2.withValues(alpha: 0.15)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: c1.withValues(alpha: 0.4)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Grid overlay
                        Positioned.fill(
                          child: CustomPaint(painter: _BannerGridPainter(c1)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: c1.withValues(alpha: 0.2),
                                        border: Border.all(color: c1.withValues(alpha: 0.4)),
                                      ),
                                      child: Text('LIMITED TIME',
                                        style: TextStyle(color: c1, fontSize: 9,
                                            fontWeight: FontWeight.w800, letterSpacing: 2)),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(b['title'] as String,
                                      style: const TextStyle(color: AppColors.textPrimary,
                                          fontSize: 22, fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5)),
                                    const SizedBox(height: 3),
                                    Text(b['subtitle'] as String,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 7),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        gradient: LinearGradient(colors: [c1, c2]),
                                        boxShadow: [BoxShadow(
                                          color: c1.withValues(alpha: 0.4),
                                          blurRadius: 10, offset: const Offset(0, 3),
                                        )],
                                      ),
                                      child: const Text('Explore →',
                                        style: TextStyle(color: Colors.white,
                                            fontWeight: FontWeight.w800, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ),
                              Text(b['emoji'] as String,
                                style: const TextStyle(fontSize: 52)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 22 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current ? AppColors.neon : AppColors.textMuted,
              borderRadius: BorderRadius.circular(3),
              boxShadow: i == current ? [BoxShadow(
                color: AppColors.neon.withValues(alpha: 0.5), blurRadius: 6)] : null,
            ),
          )),
        ),
      ],
    );
  }
}

// ─── Category Pills ───────────────────────────────────────────────────────────
class _CategoryPills extends StatelessWidget {
  final String selected;
  final void Function(String) onSelect;

  const _CategoryPills({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final name = cat['name'] as String;
          final icon = cat['icon'] as IconData;
          final isSel = name == selected;

          return GestureDetector(
            onTap: () => onSelect(name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: isSel ? AppColors.gradientNeon : null,
                border: Border.all(
                  color: isSel ? AppColors.neon : AppColors.glassBorder,
                ),
                color: isSel ? null : AppColors.surface,
                boxShadow: isSel ? [BoxShadow(
                  color: AppColors.neon.withValues(alpha: 0.3),
                  blurRadius: 10, offset: const Offset(0, 3),
                )] : null,
              ),
              child: Row(
                children: [
                  Icon(icon,
                    color: isSel ? AppColors.bg : AppColors.textSecondary, size: 14),
                  const SizedBox(width: 6),
                  Text(name,
                    style: TextStyle(
                      color: isSel ? AppColors.bg : AppColors.textSecondary,
                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, required this.icon, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(width: 3, height: 16,
            decoration: BoxDecoration(
              color: AppColors.neon, borderRadius: BorderRadius.circular(2),
              boxShadow: [BoxShadow(color: AppColors.neon.withValues(alpha: 0.5), blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 10),
          Icon(icon, color: AppColors.neon, size: 16),
          const SizedBox(width: 6),
          Text(title,
            style: const TextStyle(color: AppColors.textPrimary,
                fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
          const Spacer(),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.glassBorder),
                  color: AppColors.surface,
                ),
                child: const Text('See all',
                  style: TextStyle(color: AppColors.neon,
                      fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Product Card (Horizontal) ────────────────────────────────────────────────
class _ProductCardHorizontal extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductCardHorizontal({
    required this.product, required this.onTap, required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: AppColors.gradientGlass,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(color: AppColors.surfaceHigh,
                      child: product.imageUrl?.isNotEmpty == true
                          ? CachedNetworkImage(
                              imageUrl: product.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity, height: double.infinity,
                              placeholder: (_, __) => const Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.neon, strokeWidth: 1.5)),
                              errorWidget: (_, __, ___) => const Center(
                                child: Icon(Icons.image_outlined,
                                    color: AppColors.textMuted, size: 36)),
                            )
                          : const Center(
                              child: Icon(Icons.image_outlined,
                                  color: AppColors.textMuted, size: 36)),
                    ),
                    // Stock badge
                    Positioned(
                      top: 8, left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: (product.stockQuantity > 10
                              ? AppColors.neon : AppColors.warning).withValues(alpha: 0.15),
                          border: Border.all(color: (product.stockQuantity > 10
                              ? AppColors.neon : AppColors.warning).withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          product.stockQuantity > 10 ? 'In Stock' : 'Low',
                          style: TextStyle(
                            color: product.stockQuantity > 10
                                ? AppColors.neon : AppColors.warning,
                            fontSize: 9, fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary,
                        fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                    child: Text(product.formattedPrice,
                      style: const TextStyle(color: Colors.white,
                          fontSize: 14, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      height: 28,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: AppColors.gradientNeon,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_shopping_cart_rounded, size: 12, color: AppColors.bg),
                          // ignore: unnecessary_const
                          const SizedBox(width: 4),
                          Text('Add', style: TextStyle(color: AppColors.bg,
                              fontSize: 11, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Product Card (Grid) ──────────────────────────────────────────────────────
class _ProductCardGrid extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductCardGrid({
    required this.product, required this.onTap, required this.onAddToCart,
  });

  @override
  State<_ProductCardGrid> createState() => _ProductCardGridState();
}

class _ProductCardGridState extends State<_ProductCardGrid> {
  bool _wishlisted = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: AppColors.gradientGlass,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: SizedBox(
                height: 130,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(
                      color: AppColors.surfaceHigh,
                      child: widget.product.imageUrl?.isNotEmpty == true
                          ? CachedNetworkImage(
                              imageUrl: widget.product.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity, height: double.infinity,
                              placeholder: (_, __) => const Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.neon, strokeWidth: 1.5)),
                              errorWidget: (_, __, ___) => const Center(
                                child: Icon(Icons.image_outlined,
                                    color: AppColors.textMuted, size: 36)),
                            )
                          : const Center(
                              child: Icon(Icons.image_outlined,
                                  color: AppColors.textMuted, size: 36)),
                    ),
                    // Stock badge
                    Positioned(
                      top: 8, left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: (widget.product.stockQuantity > 10
                              ? AppColors.neon : AppColors.warning).withValues(alpha: 0.15),
                          border: Border.all(color: (widget.product.stockQuantity > 10
                              ? AppColors.neon : AppColors.warning).withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          widget.product.stockQuantity > 10 ? 'In Stock' : 'Low',
                          style: TextStyle(
                            color: widget.product.stockQuantity > 10
                                ? AppColors.neon : AppColors.warning,
                            fontSize: 9, fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    // Wishlist
                    Positioned(
                      top: 6, right: 6,
                      child: GestureDetector(
                        onTap: () => setState(() => _wishlisted = !_wishlisted),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _wishlisted
                                ? AppColors.neon.withValues(alpha: 0.2)
                                : AppColors.surface.withValues(alpha: 0.8),
                            border: Border.all(
                              color: _wishlisted ? AppColors.neon : AppColors.glassBorder,
                            ),
                          ),
                          child: Icon(
                            _wishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _wishlisted ? AppColors.neon : AppColors.textSecondary,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.product.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary,
                        fontSize: 12, fontWeight: FontWeight.w600, height: 1.3)),
                  const SizedBox(height: 3),
                  Text(widget.product.categoryName ?? '',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                  const SizedBox(height: 6),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                    child: Text(widget.product.formattedPrice,
                      style: const TextStyle(color: Colors.white,
                          fontSize: 15, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: widget.onAddToCart,
                    child: Container(
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: AppColors.gradientNeon,
                        boxShadow: [BoxShadow(
                          color: AppColors.neon.withValues(alpha: 0.25),
                          blurRadius: 8, offset: const Offset(0, 3),
                        )],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_shopping_cart_rounded,
                              size: 13, color: AppColors.bg),
                          // ignore: unnecessary_const
                          const SizedBox(width: 5),
                          Text('Add to Cart',
                            style: TextStyle(color: AppColors.bg,
                                fontSize: 11, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Floating Bottom Nav ──────────────────────────────────────────────────────
class _FloatingBottomNav extends StatelessWidget {
  final int cartCount;
  final bool isAdmin;
  final VoidCallback onCart;
  final VoidCallback onProfile;
  final VoidCallback onAdmin;

  const _FloatingBottomNav({
    required this.cartCount, required this.isAdmin,
    required this.onCart, required this.onProfile, required this.onAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [AppColors.surface.withValues(alpha: 0.95),
                   AppColors.surfaceHigh.withValues(alpha: 0.95)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(color: AppColors.neon.withValues(alpha: 0.08),
              blurRadius: 24, offset: const Offset(0, 4)),
          BoxShadow(color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_rounded, label: 'Home', isActive: true, onTap: () {}),
          _NavItem(icon: Icons.shopping_bag_outlined, label: 'Cart',
              badge: cartCount > 0 ? '$cartCount' : null, onTap: onCart),
          _NavItem(icon: Icons.person_outline_rounded, label: 'Profile', onTap: onProfile),
          if (isAdmin)
            _NavItem(icon: Icons.dashboard_outlined, label: 'Admin', onTap: onAdmin),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool isActive;

  const _NavItem({
    required this.icon, required this.label, required this.onTap,
    this.badge, this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isActive ? AppColors.neonSubtle : Colors.transparent,
              border: isActive ? Border.all(color: AppColors.glassBorder) : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon,
                  color: isActive ? AppColors.neon : AppColors.textSecondary, size: 22),
                const SizedBox(height: 2),
                Text(label,
                  style: TextStyle(
                    color: isActive ? AppColors.neon : AppColors.textSecondary,
                    fontSize: 10, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  )),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -2, right: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                    color: AppColors.neon, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Center(
                  child: Text(badge!,
                    style: const TextStyle(color: AppColors.bg,
                        fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback? onClear;
  const _EmptyState({this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 16),
            const Text('No products found',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            if (onClear != null) ...[
              const SizedBox(height: 16),
              NeonButton(label: 'Clear Search', onTap: onClear, height: 44),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Banner Grid Painter ──────────────────────────────────────────────────────
class _BannerGridPainter extends CustomPainter {
  final Color color;
  const _BannerGridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.06)..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_BannerGridPainter o) => o.color != color;
}