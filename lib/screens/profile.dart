import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login.dart';
import 'account_settings.dart';
import 'work_with_us.dart';
import 'seller_dashboard.dart';
import '../theme/index.dart';
import '../widgets/floating_stars.dart';

// ─────────────────────────────────────────────
//  Typed model — replaces Map<String, dynamic>
// ─────────────────────────────────────────────
class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isPending = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap; // null = disabled (shows spinner)
  final bool isPending;
}

// ─────────────────────────────────────────────
//  Screen
// ─────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLogoutHovered = false;

  // ── User helpers ──────────────────────────────
  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    final email = user?.email ?? '';
    if (email.contains('@')) return email.split('@')[0];
    return 'User';
  }

  String get _userEmail => FirebaseAuth.instance.currentUser?.email ?? '';

  String get _userInitials {
    final name = _userName;
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, min(2, name.length)).toUpperCase();
  }

  // ── Seller status stream ──────────────────────
  Stream<String> get _sellerStatusStream {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value('none');

    return FirebaseFirestore.instance
        .collection('sellers')
        .doc(user.uid)
        .snapshots()
        .asyncMap((sellerDoc) async {
          if (sellerDoc.exists) return 'approved';

          final requestSnapshot = await FirebaseFirestore.instance
              .collection('seller_requests')
              .where('userId', isEqualTo: user.uid)
              .limit(1)
              .get();

          if (requestSnapshot.docs.isEmpty) return 'none';

          final doc = requestSnapshot.docs.first;
          final status = doc['status'] as String? ?? 'none';

          if (status == 'approved') {
            await FirebaseFirestore.instance
                .collection('sellers')
                .doc(user.uid)
                .set({
                  ...doc.data(),
                  'approvedAt': FieldValue.serverTimestamp(),
                });
            return 'approved';
          }

          return status;
        });
  }

  // ── Menu builder ──────────────────────────────
  //
  //  Every item has a direct VoidCallback.
  //  To add Orders / Favorites / Help screens later:
  //  just replace () {} with Navigator.push(...)
  //  No index tricks, no special-casing needed.
  //
  List<_MenuItem> _buildMenu(String sellerStatus) => [
    _MenuItem(
      icon: Icons.inventory_2_outlined,
      title: 'Orders',
      subtitle: 'View your order history',
      onTap: () {
        // TODO: Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()));
      },
    ),
    _MenuItem(
      icon: Icons.person_outline,
      title: 'Account Settings',
      subtitle: 'Edit profile, email, password & address',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
      ),
    ),
    _MenuItem(
      icon: Icons.favorite_border,
      title: 'Favorites',
      subtitle: 'Your saved items',
      onTap: () {
        // TODO: Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()));
      },
    ),
    _MenuItem(
      icon: Icons.help_outline,
      title: 'Need Help',
      subtitle: 'Get support and assistance',
      onTap: () {
        // TODO: Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
      },
    ),
    _buildSellerItem(sellerStatus),
  ];

  // ── Seller item — 3 states ────────────────────
  _MenuItem _buildSellerItem(String status) {
    switch (status) {
      case 'approved':
        return _MenuItem(
          icon: Icons.storefront_outlined,
          title: 'Seller Dashboard',
          subtitle: 'Manage your products and orders',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SellerDashboardScreen()),
          ),
        );
      case 'pending':
        return const _MenuItem(
          icon: Icons.hourglass_top_rounded,
          title: 'Request Under Review',
          subtitle: 'We\'ll notify you once your request is reviewed',
          onTap: null, // disabled — spinner shown instead of chevron
          isPending: true,
        );
      default:
        return _MenuItem(
          icon: Icons.work_outline,
          title: 'Work with Us',
          subtitle: 'Become a supplier',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WorkWithUsScreen()),
          ),
        );
    }
  }

  // ── Logout ────────────────────────────────────
  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ── Build ─────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.scaffoldBg,
      body: Stack(
        children: [
          const FloatingStars(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // ── Avatar + name ────────────────────────
                  Column(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: c.surfaceVariant,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _userInitials,
                            style: AppTextStyles.h2.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _userName,
                        style: AppTextStyles.h2.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: AppTextStyles.bodySm.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // ── Menu list ────────────────────────────
                  StreamBuilder<String>(
                    stream: _sellerStatusStream,
                    builder: (context, snapshot) {
                      final sellerStatus = snapshot.data ?? 'none';
                      final items = _buildMenu(sellerStatus);

                      return Column(
                        children: items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              // ✅ item.onTap is already the correct callback
                              //    or null if disabled — no logic needed here
                              onTap: item.onTap,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 200),
                                opacity: item.onTap != null ? 1.0 : 0.6,
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: c.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: c.border),
                                    boxShadow: [
                                      BoxShadow(
                                        color: c.navShadow,
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item.icon,
                                        color: item.isPending
                                            ? const Color(0xFFF59E0B)
                                            : c.iconPrimary,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              style: AppTextStyles.label
                                                  .copyWith(
                                                    color: item.isPending
                                                        ? const Color(
                                                            0xFFF59E0B,
                                                          )
                                                        : c.textPrimary,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.subtitle,
                                              style: AppTextStyles.bodyXs
                                                  .copyWith(
                                                    color: c.textSecondary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (item.isPending)
                                        const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Color(0xFFF59E0B),
                                            strokeWidth: 2,
                                          ),
                                        )
                                      else
                                        Icon(
                                          Icons.chevron_right,
                                          color: c.iconMuted,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // ── Logout ───────────────────────────────
                  MouseRegion(
                    onEnter: (_) => setState(() => _isLogoutHovered = true),
                    onExit: (_) => setState(() => _isLogoutHovered = false),
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _isLogoutHovered = true),
                      onTapUp: (_) => setState(() => _isLogoutHovered = false),
                      onTapCancel: () =>
                          setState(() => _isLogoutHovered = false),
                      onTap: _handleLogout,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: _isLogoutHovered ? c.errorBg : c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _isLogoutHovered
                                ? c.error.withValues(alpha: 0.5)
                                : c.border,
                            width: 2,
                          ),
                        ),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: AppTextStyles.label.copyWith(
                            color: _isLogoutHovered ? c.error : c.textPrimary,
                          ),
                          child: const Text('Logout'),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
