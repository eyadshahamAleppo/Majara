import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/index.dart';
import '../widgets/floating_stars.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  // ── Controllers ───────────────────────────────
  final _nameController            = TextEditingController();
  final _emailController           = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController     = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _streetController          = TextEditingController();
  final _cityController            = TextEditingController();
  final _stateController           = TextEditingController();
  final _zipController             = TextEditingController();
  final _countryController         = TextEditingController();

  // ── Visibility toggles ───────────────────────
  bool _showCurrent = false;
  bool _showNew     = false;
  bool _showConfirm = false;

  bool _isSaving = false;

  // ── Firebase refs ─────────────────────────────
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // ── Init ──────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _nameController.text  = user.displayName ?? '';
    _emailController.text = user.email ?? '';

    // Load address from Firestore
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _streetController.text  = data['street']  ?? '';
        _cityController.text    = data['city']    ?? '';
        _stateController.text   = data['state']   ?? '';
        _zipController.text     = data['zipCode'] ?? '';
        _countryController.text = data['country'] ?? '';
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  // ── Save ──────────────────────────────────────
  Future<void> _handleSave() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      // 1. Update display name
      final newName = _nameController.text.trim();
      if (newName.isNotEmpty && newName != user.displayName) {
        await user.updateDisplayName(newName);
      }

      // 2. Update email
      final newEmail = _emailController.text.trim();
      if (newEmail.isNotEmpty && newEmail != user.email) {
        await user.verifyBeforeUpdateEmail(newEmail);
        _showSnackBar('Verification email sent to $newEmail');
      }

      // 3. Update password (requires current password first)
      final currentPw = _currentPasswordController.text;
      final newPw     = _newPasswordController.text;
      final confirmPw = _confirmPasswordController.text;

      if (newPw.isNotEmpty) {
        if (newPw != confirmPw) {
          _showSnackBar('New passwords do not match', isError: true);
          return;
        }
        if (newPw.length < 6) {
          _showSnackBar('Password must be at least 6 characters', isError: true);
          return;
        }
        // Re-authenticate before password change
        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPw,
        );
        await user.reauthenticateWithCredential(cred);
        await user.updatePassword(newPw);
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }

      // 4. Save address to Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'street' : _streetController.text.trim(),
        'city'   : _cityController.text.trim(),
        'state'  : _stateController.text.trim(),
        'zipCode': _zipController.text.trim(),
        'country': _countryController.text.trim(),
      }, SetOptions(merge: true));

      _showSnackBar('Changes saved successfully ✓');
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? 'An error occurred', isError: true);
    } catch (e) {
      _showSnackBar('Something went wrong', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    final c = context.colors;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message,
          style: AppTextStyles.bodySm.copyWith(color: c.textPrimary)),
      backgroundColor: isError ? c.errorBg : c.surface,
    ));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ──────────────────────────────
                  _Header(onBack: () => Navigator.pop(context)),
                  const SizedBox(height: 24),

                  // ── Profile card ────────────────────────
                  _SectionCard(
                    icon: Icons.person_outline,
                    title: 'Profile Information',
                    child: Column(
                      children: [
                        // Avatar
                        Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _Avatar(
                                displayName: _nameController.text,
                                email: _auth.currentUser?.email ?? '',
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: _CameraButton(onTap: () {
                                  // TODO: image picker
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        _FieldLabel('Full Name'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _nameController,
                          hint: 'Your full name',
                          icon: Icons.person_outline,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Email card ──────────────────────────
                  _SectionCard(
                    icon: Icons.mail_outline,
                    title: 'Email Address',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Email'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _emailController,
                          hint: 'your@email.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Password card ───────────────────────
                  _SectionCard(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Current Password'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _currentPasswordController,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: !_showCurrent,
                          suffixIcon: _EyeToggle(
                            visible: _showCurrent,
                            onToggle: () =>
                                setState(() => _showCurrent = !_showCurrent),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _FieldLabel('New Password'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _newPasswordController,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: !_showNew,
                          suffixIcon: _EyeToggle(
                            visible: _showNew,
                            onToggle: () =>
                                setState(() => _showNew = !_showNew),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _FieldLabel('Confirm New Password'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _confirmPasswordController,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: !_showConfirm,
                          suffixIcon: _EyeToggle(
                            visible: _showConfirm,
                            onToggle: () =>
                                setState(() => _showConfirm = !_showConfirm),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Address card ────────────────────────
                  _SectionCard(
                    icon: Icons.location_on_outlined,
                    title: 'Shipping Address',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Street Address'),
                        const SizedBox(height: 8),
                        _AppTextField(
                          controller: _streetController,
                          hint: '123 Galaxy Street',
                          icon: Icons.home_outlined,
                        ),
                        const SizedBox(height: 16),

                        // City + State row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('City'),
                                  const SizedBox(height: 8),
                                  _AppTextField(
                                    controller: _cityController,
                                    hint: 'Star City',
                                    icon: Icons.location_city_outlined,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('State'),
                                  const SizedBox(height: 8),
                                  _AppTextField(
                                    controller: _stateController,
                                    hint: 'Cosmic State',
                                    icon: Icons.map_outlined,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Zip + Country row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('Zip Code'),
                                  const SizedBox(height: 8),
                                  _AppTextField(
                                    controller: _zipController,
                                    hint: '12345',
                                    icon: Icons.pin_outlined,
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('Country'),
                                  const SizedBox(height: 8),
                                  _AppTextField(
                                    controller: _countryController,
                                    hint: 'Milky Way',
                                    icon: Icons.public_outlined,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Save button ─────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _handleSave,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text('Save Changes',
                              style: AppTextStyles.button),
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

// ─────────────────────────────────────────────
//  Private sub-widgets
// ─────────────────────────────────────────────

/// Back button + title
class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onBack,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chevron_left, color: c.textSecondary, size: 22),
              const SizedBox(width: 4),
              Text('Back to Profile',
                  style: AppTextStyles.bodySm.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Account Settings',
            style: AppTextStyles.h2.copyWith(color: c.textPrimary)),
        const SizedBox(height: 4),
        Text('Manage your personal information',
            style: AppTextStyles.bodySm.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

/// Rounded card with icon + title header
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.navShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Icon(icon, color: c.iconPrimary, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: AppTextStyles.label.copyWith(color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// Consistent field label
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text(text,
        style: AppTextStyles.bodyXs.copyWith(color: c.textSecondary));
  }
}

/// Styled text field that matches the app design system
class _AppTextField extends StatelessWidget {
  const _AppTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: AppTextStyles.body.copyWith(color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.bodySm.copyWith(color: c.textHint),
          prefixIcon: Icon(icon, color: c.primary, size: 20),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

/// Eye icon toggle for password fields
class _EyeToggle extends StatelessWidget {
  const _EyeToggle({required this.visible, required this.onToggle});
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IconButton(
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: c.textHint,
        size: 20,
      ),
      onPressed: onToggle,
    );
  }
}

/// Avatar circle — shows initials if no photo
class _Avatar extends StatelessWidget {
  const _Avatar({required this.displayName, required this.email});
  final String displayName;
  final String email;

  String get _initials {
    if (displayName.isNotEmpty) {
      final parts = displayName.trim().split(' ');
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return displayName.substring(0, displayName.length.clamp(0, 2)).toUpperCase();
    }
    if (email.contains('@')) return email[0].toUpperCase();
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    final c    = context.colors;
    final user = FirebaseAuth.instance.currentUser;
    final photoUrl = user?.photoURL;

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: c.surfaceVariant,
        shape: BoxShape.circle,
        border: Border.all(color: c.border, width: 2),
      ),
      child: photoUrl != null
          ? ClipOval(
              child: Image.network(photoUrl, fit: BoxFit.cover),
            )
          : Center(
              child: Text(
                _initials,
                style: AppTextStyles.h2.copyWith(color: c.textPrimary),
              ),
            ),
    );
  }
}

/// Camera icon button overlaid on avatar
class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: c.surface,
          shape: BoxShape.circle,
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(color: c.navShadow, blurRadius: 4),
          ],
        ),
        child: Icon(Icons.camera_alt_outlined, size: 15, color: c.iconPrimary),
      ),
    );
  }
}
