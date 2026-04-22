import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login.dart';
import 'account_settings.dart';          // ← new screen
import '../theme/index.dart';
import '../widgets/floating_stars.dart';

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
    final name  = _userName;
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, min(2, name.length)).toUpperCase();
  }

  // ── Menu items ────────────────────────────────
  late final List<Map<String, dynamic>> _menuItems = [
    {
      'icon'    : Icons.inventory_2_outlined,
      'title'   : 'Orders',
      'subtitle': 'View your order history',
      'onTap'   : () {},
    },
    {
      'icon'    : Icons.person_outline,
      'title'   : 'Account Settings',
      'subtitle': 'Edit profile, email, password & address',
      'onTap'   : () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
      ),
    },
    {
      'icon'    : Icons.favorite_border,
      'title'   : 'Favorites',
      'subtitle': 'Your saved items',
      'onTap'   : () {},
    },
    {
      'icon'    : Icons.help_outline,
      'title'   : 'Need Help',
      'subtitle': 'Get support and assistance',
      'onTap'   : () {},
    },
    {
      'icon'    : Icons.work_outline,
      'title'   : 'Work with Us',
      'subtitle': 'Become a supplier',
      'onTap'   : () {},
    },
  ];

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

                  // ── Profile header ───────────────────────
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
                            style: AppTextStyles.h2.copyWith(color: c.textPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(_userName,
                          style: AppTextStyles.h2.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 4),
                      Text(_userEmail,
                          style: AppTextStyles.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // ── Menu items ───────────────────────────
                  Column(
                    children: _menuItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: item['onTap'] as VoidCallback,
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
                                Icon(item['icon'] as IconData,
                                    color: c.iconPrimary, size: 22),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['title'] as String,
                                          style: AppTextStyles.label
                                              .copyWith(color: c.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(item['subtitle'] as String,
                                          style: AppTextStyles.bodyXs
                                              .copyWith(color: c.textSecondary)),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right,
                                    color: c.iconMuted, size: 20),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  // ── Logout button ────────────────────────
                  MouseRegion(
                    onEnter : (_) => setState(() => _isLogoutHovered = true),
                    onExit  : (_) => setState(() => _isLogoutHovered = false),
                    child: GestureDetector(
                      onTapDown  : (_) => setState(() => _isLogoutHovered = true),
                      onTapUp    : (_) => setState(() => _isLogoutHovered = false),
                      onTapCancel: ()  => setState(() => _isLogoutHovered = false),
                      onTap: _handleLogout,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 14),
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
