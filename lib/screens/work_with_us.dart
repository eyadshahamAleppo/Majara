import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/floating_stars.dart';

class WorkWithUsScreen extends StatefulWidget {
  const WorkWithUsScreen({super.key});

  @override
  State<WorkWithUsScreen> createState() => _WorkWithUsScreenState();
}

class _WorkWithUsScreenState extends State<WorkWithUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _bankNumberController = TextEditingController();
  final _idNumberController = TextEditingController();
  String _selectedNationality = 'Egyptian';
  bool _agreedToTerms = false;
  bool _isLoading = false;

  bool get _isDarkMode => Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyAddressController.dispose();
    _phoneController.dispose();
    _fullNameController.dispose();
    _bankNumberController.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the terms and conditions')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('seller_requests').add({
        'userId': user?.uid,
        'userEmail': user?.email,
        'fullName': _fullNameController.text.trim(),
        'companyName': _companyNameController.text.trim(),
        'companyAddress': _companyAddressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'bankNumber': _bankNumberController.text.trim(),
        'nationality': _selectedNationality,
        'idNumber': _idNumberController.text.trim(),
        'idType': _selectedNationality == 'Egyptian' ? 'National ID' : 'Passport',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() => _isLoading = false);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.hourglass_top_rounded,
                      color: Color(0xFF2563EB), size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  'Request Submitted!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _isDarkMode ? Colors.white : const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your request is under review. We will get back to you as soon as possible.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: _isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF);
    final cardColor = isDark ? const Color(0xFF1E293B).withOpacity(0.8) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF1E293B) : const Color(0xFFE5E7EB);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280);
    final labelColor = isDark ? Colors.white70 : const Color(0xFF374151);
    final hintColor = isDark ? Colors.white30 : const Color(0xFF9CA3AF);
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF9FAFB);
    final inputBorder = isDark ? Colors.white10 : const Color(0xFFE5E7EB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: titleColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Work With Us',
          style: TextStyle(color: titleColor, fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          const FloatingStars(),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.storefront_outlined,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Become a Seller',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Fill in your details and we\'ll review your request',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Full Name', labelColor),
                        _buildTextField(
                          controller: _fullNameController,
                          hint: 'e.g. John Michael Doe',
                          icon: Icons.person_outline,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) => v!.isEmpty ? 'Please enter your full name' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel('Company Name', labelColor),
                        _buildTextField(
                          controller: _companyNameController,
                          hint: 'e.g. My Fashion Store',
                          icon: Icons.business_outlined,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) => v!.isEmpty ? 'Please enter company name' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel('Company Address', labelColor),
                        _buildTextField(
                          controller: _companyAddressController,
                          hint: 'e.g. 123 Main St, Cairo, Egypt',
                          icon: Icons.location_on_outlined,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) => v!.isEmpty ? 'Please enter company address' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel('Phone Number', labelColor),
                        _buildTextField(
                          controller: _phoneController,
                          hint: 'e.g. +20 1234567890',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) => v!.isEmpty ? 'Please enter phone number' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel('Bank Account Number', labelColor),
                        _buildTextField(
                          controller: _bankNumberController,
                          hint: 'e.g. 1234567890123456',
                          icon: Icons.account_balance_outlined,
                          keyboardType: TextInputType.number,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) => v!.isEmpty ? 'Please enter bank account number' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel('Nationality', labelColor),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: inputBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: inputBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedNationality,
                              isExpanded: true,
                              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                              icon: const Icon(Icons.keyboard_arrow_down,
                                  color: Color(0xFF2563EB)),
                              items: ['Egyptian', 'Non-Egyptian'].map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Row(
                                    children: [
                                      Icon(
                                        type == 'Egyptian'
                                            ? Icons.flag_outlined
                                            : Icons.public_outlined,
                                        color: const Color(0xFF2563EB),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(type,
                                          style: TextStyle(
                                              color: titleColor, fontSize: 15)),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) =>
                                  setState(() => _selectedNationality = value!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _buildLabel(
                          _selectedNationality == 'Egyptian'
                              ? 'National ID Number'
                              : 'Passport Number',
                          labelColor,
                        ),
                        _buildTextField(
                          controller: _idNumberController,
                          hint: _selectedNationality == 'Egyptian'
                              ? 'e.g. 29901011234567'
                              : 'e.g. A12345678',
                          icon: _selectedNationality == 'Egyptian'
                              ? Icons.credit_card_outlined
                              : Icons.book_outlined,
                          keyboardType: TextInputType.text,
                          inputBg: inputBg,
                          inputBorder: inputBorder,
                          hintColor: hintColor,
                          titleColor: titleColor,
                          validator: (v) {
                            if (v!.isEmpty) {
                              return _selectedNationality == 'Egyptian'
                                  ? 'Please enter your national ID number'
                                  : 'Please enter your passport number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        GestureDetector(
                          onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: _agreedToTerms
                                      ? const Color(0xFF2563EB)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _agreedToTerms
                                        ? const Color(0xFF2563EB)
                                        : inputBorder,
                                    width: 2,
                                  ),
                                ),
                                child: _agreedToTerms
                                    ? const Icon(Icons.check,
                                        color: Colors.white, size: 14)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                        fontSize: 13, color: subtitleColor),
                                    children: [
                                      const TextSpan(
                                          text: 'I agree to the '),
                                      TextSpan(
                                        text: 'Terms and Conditions',
                                        style: const TextStyle(
                                            color: Color(0xFF2563EB),
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const TextSpan(
                                          text: ' and confirm that all information provided is accurate.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitRequest,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.send_outlined,
                                          color: Colors.white, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Submit Request',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color inputBg,
    required Color inputBorder,
    required Color hintColor,
    required Color titleColor,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: inputBorder),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(color: titleColor, fontSize: 15),
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: hintColor, fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF2563EB), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
    );
  }
}