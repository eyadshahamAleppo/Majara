import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/theme.dart';
import '../services/cart_service.dart';
import '../theme/index.dart';
import 'profile.dart';
import 'cart.dart';
import '../widgets/floating_stars.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int _selectedCategoryIndex = -1;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Tech', 'icon': Icons.devices_outlined},
    {'name': 'Fashion', 'icon': Icons.checkroom_outlined},
    {'name': 'Beauty', 'icon': Icons.face_outlined},
    {'name': 'Watch', 'icon': Icons.watch_outlined},
    {'name': 'Sport', 'icon': Icons.sports_soccer_outlined},
  ];

  final List<Map<String, dynamic>> _products = [
    {
      'id': 'linear-ceramic-watch',
      'name': 'Linear Ceramic\nWatch',
      'price': 249.00,
      'image':
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400',
      'badge': 'Bestseller',
      'color': 'Silver',
      'size': null,
    },
    {
      'id': 'studio-audio-one',
      'name': 'Studio Audio One',
      'price': 399.00,
      'image':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
      'badge': null,
      'color': 'Black',
      'size': null,
    },
    {
      'id': 'crimson-runner-ii',
      'name': 'Crimson Runner II',
      'price': 120.00,
      'image':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
      'badge': null,
      'color': 'Red',
      'size': '42',
    },
    {
      'id': 'heritage-low-suede',
      'name': 'Heritage Low Suede',
      'price': 85.00,
      'image':
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400',
      'badge': null,
      'color': 'Tan',
      'size': '41',
    },
  ];

  // ── Add to cart helper ────────────────────────
  Future<void> _addToCart(Map<String, dynamic> product) async {
    await CartService.instance.addItem(
      productId: product['id'] as String,
      name: product['name'] as String,
      price: (product['price'] as num).toDouble(),
      image: product['image'] as String,
      color: product['color'] as String?,
      size: product['size'] as String?,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${(product['name'] as String).replaceAll('\n', ' ')} added to cart',
          style: AppTextStyles.bodySm.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final c = context.colors;
    bool isDark = themeProvider.isDark(context);

    return Scaffold(
      backgroundColor: c.scaffoldBg,
      drawer: _buildDrawer(context, isDark),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: false,
                floating: true,
                snap: true,
                backgroundColor: c.surface.withValues(alpha: 0.9),
                elevation: 0,
                title: Text(
                  'MAJARA',
                  style: AppTextStyles.brandLogo.copyWith(color: c.textPrimary),
                ),
                leading: Builder(
                  builder: (ctx) => IconButton(
                    icon: Icon(Icons.menu, color: c.iconMuted),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
                actions: [
                  // Cart icon with badge
                  StreamBuilder<List<CartItem>>(
                    stream: CartService.instance.cartStream,
                    builder: (ctx, snap) {
                      final count =
                          snap.data?.fold<int>(0, (s, i) => s + i.quantity) ??
                          0;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.shopping_bag_outlined,
                              color: c.iconMuted,
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            ),
                          ),
                          if (count > 0)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    count > 9 ? '9+' : '$count',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: c.iconMuted,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildSearchBar(isDark, c),
                    _buildHeroSection(isDark, c),
                    _buildCategoriesSection(isDark, c),
                    _buildTopTrendingSection(isDark, c),
                    _buildNewArrivalsSection(isDark, c),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: _buildBottomNavBar(isDark, c),
          ),
          const FloatingStars(),
        ],
      ),
    );
  }

  // ── Drawer ────────────────────────────────────
  Widget _buildDrawer(BuildContext context, bool isDark) {
    final c = context.colors;
    final User? user = FirebaseAuth.instance.currentUser;
    String displayName = 'Guest User';
    if (user != null) {
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        displayName = user.displayName!;
      } else if (user.email != null) {
        displayName = user.email!.split('@')[0];
      }
    }

    return Drawer(
      backgroundColor: c.drawerBg,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: c.primary),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: c.primary,
                ),
              ),
            ),
            accountName: Text(
              displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              user?.email ?? 'No email found',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          _buildDrawerItem(
            icon: Icons.person_outline_rounded,
            title: 'Profile',
            c: c,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          _buildDrawerItem(
            icon: Icons.shopping_cart_outlined,
            title: 'Cart',
            c: c,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
          _buildDrawerItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
            c: c,
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          Divider(color: c.divider),
          _buildDrawerItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            c: c,
            textColor: c.error,
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (r) => false);
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required AppColors c,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? c.iconPrimary),
      title: Text(
        title,
        style: AppTextStyles.labelLg.copyWith(
          color: textColor ?? c.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }

  // ── Search bar ────────────────────────────────
  Widget _buildSearchBar(bool isDark, AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 55,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: c.navShadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: c.iconMuted),
            const SizedBox(width: 12),
            Text(
              'What are you looking for?',
              style: AppTextStyles.bodySm.copyWith(color: c.iconMuted),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero section ──────────────────────────────
  Widget _buildHeroSection(bool isDark, AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Container(
        height: 500,
        decoration: BoxDecoration(
          color: c.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                opacity: AlwaysStoppedAnimation(isDark ? 0.9 : 1.0),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    c.scaffoldBg.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 32,
              left: 32,
              right: 32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'NEW SEASON',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'The Autumn\nSelection.',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      color: c.textPrimary,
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

  // ── Categories ────────────────────────────────
  Widget _buildCategoriesSection(bool isDark, AppColors c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: AppTextStyles.h2.copyWith(color: c.textPrimary),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'View All',
                    style: AppTextStyles.labelSm.copyWith(color: c.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: _categories.asMap().entries.map((entry) {
                final index = entry.key;
                final category = entry.value;
                final isSelected = _selectedCategoryIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 28),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() {
                          _selectedCategoryIndex = isSelected ? -1 : index;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          width: 75,
                          height: 75,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isSelected
                                ? const RadialGradient(
                                    center: Alignment(-0.3, -0.4),
                                    radius: 0.8,
                                    colors: kNavGradient,
                                    stops: [0.0, 0.5, 1.0],
                                  )
                                : RadialGradient(
                                    center: const Alignment(-0.3, -0.4),
                                    radius: 0.8,
                                    colors: isDark
                                        ? [
                                            const Color(0xFF334155),
                                            const Color(0xFF1E293B),
                                          ]
                                        : [
                                            const Color(0xFFF9FAFB),
                                            const Color(0xFFD1D5DB),
                                          ],
                                  ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? c.primary.withValues(alpha: 0.4)
                                    : c.navShadow,
                                blurRadius: isSelected ? 15 : 10,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            category['icon'] as IconData,
                            color: isSelected ? Colors.white : c.iconPrimary,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        category['name'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                          color: isSelected ? c.primary : c.iconMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Top trending ──────────────────────────────
  Widget _buildTopTrendingSection(bool isDark, AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Trending',
                style: AppTextStyles.h3.copyWith(color: c.textPrimary),
              ),
              Row(
                children: [
                  _buildArrowButton(Icons.arrow_back_ios_new, () {}, c),
                  const SizedBox(width: 8),
                  _buildArrowButton(Icons.arrow_forward_ios, () {}, c),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 24,
              childAspectRatio: 0.62, // slightly taller to fit the Add button
            ),
            itemCount: _products.length,
            itemBuilder: (context, i) =>
                _buildProductCard(_products[i], isDark, c),
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton(IconData icon, VoidCallback onTap, AppColors c) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 12, color: c.textPrimary),
      ),
    );
  }

  // ── Product card ──────────────────────────────
  Widget _buildProductCard(
    Map<String, dynamic> product,
    bool isDark,
    AppColors c,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product['image'] as String,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Favourite button
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.surface.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.favorite_border,
                    size: 16,
                    color: c.textPrimary,
                  ),
                ),
              ),
              // Badge
              if (product['badge'] != null)
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C0F10),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      product['badge'] as String,
                      style: AppTextStyles.badge,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          product['name'] as String,
          style: AppTextStyles.productName.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '\$${(product['price'] as num).toStringAsFixed(2)}',
              style: AppTextStyles.productPrice,
            ),
            // ── Add to Cart button ────────────────
            GestureDetector(
              onTap: () => _addToCart(product),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── New arrivals ──────────────────────────────
  Widget _buildNewArrivalsSection(bool isDark, AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'New Arrivals',
            style: AppTextStyles.h3.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 32),
          _buildArrivalItem(
            imageUrl:
                'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800',
            tag: 'EXCLUSIVES',
            title: 'Elevated Basics',
            height: 400,
            c: c,
            isDark: isDark,
          ),
          const SizedBox(height: 20),
          _buildArrivalItem(
            imageUrl:
                'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800',
            tag: 'INTERIOR',
            title: 'Living Spaces',
            height: 280,
            c: c,
            isDark: isDark,
          ),
          const SizedBox(height: 20),
          _buildArrivalItem(
            imageUrl:
                'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
            tag: 'TECH STYLE',
            title: 'Minimal Gear',
            height: 280,
            c: c,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildArrivalItem({
    required String imageUrl,
    required String tag,
    required String title,
    required double height,
    required AppColors c,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Image.network(
            imageUrl,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            opacity: AlwaysStoppedAnimation(isDark ? 0.9 : 1.0),
          ),
          Container(
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  c.textPrimary.withValues(alpha: 0.5),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tag, style: AppTextStyles.sectionTag),
                const SizedBox(height: 4),
                Text(title, style: AppTextStyles.heroTitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom nav bar ────────────────────────────
  Widget _buildBottomNavBar(bool isDark, AppColors c) {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'HOME'},
      {'icon': Icons.search, 'label': 'SEARCH'},
      {'icon': Icons.favorite_border_rounded, 'label': 'FAVES'},
      {'icon': Icons.shopping_bag_outlined, 'label': 'CART'},
      {'icon': Icons.person_outline, 'label': 'PROFILE'},
    ];

    return Container(
      height: 85,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: c.navBg,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: c.navShadow,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isSelected = _currentIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() => _currentIndex = index);
              if (index == 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              } else if (index == 4) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? const RadialGradient(
                        center: Alignment(-0.3, -0.4),
                        radius: 0.8,
                        colors: kNavGradient,
                        stops: [0.0, 0.5, 1.0],
                      )
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: c.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item['icon'] as IconData,
                    color: isSelected ? Colors.white : c.iconPrimary,
                    size: 20,
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 2),
                    Text(
                      item['label'] as String,
                      style: AppTextStyles.navLabel,
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
