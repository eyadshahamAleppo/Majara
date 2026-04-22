import 'package:flutter/material.dart';

/// All text styles used across the app.
/// They are intentionally colour-free so they compose cleanly
/// with `AppColors` values in each widget.
class AppTextStyles {
  AppTextStyles._();

  // ── Display / Hero ───────────────────────────
  static const brandLogo = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.2,
  );

  // ── Headings ─────────────────────────────────
  static const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.bold);
  static const h2 = TextStyle(fontSize: 24, fontWeight: FontWeight.w600);
  static const h3 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.75,
  );

  // ── Body ─────────────────────────────────────
  static const bodyLg = TextStyle(fontSize: 16, height: 1.5);
  static const body   = TextStyle(fontSize: 15);
  static const bodySm = TextStyle(fontSize: 14);
  static const bodyXs = TextStyle(fontSize: 13);

  // ── Labels ───────────────────────────────────
  static const labelLg = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);
  static const label   = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);
  static const labelSm = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  static const labelXs = TextStyle(fontSize: 13, fontWeight: FontWeight.w500);

  // ── Buttons ──────────────────────────────────
  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  static const buttonLg = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // ── Product cards ────────────────────────────
  static const productName = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const productPrice = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Color(0xFF2563EB),
  );
  static const badge = TextStyle(
    color: Colors.white,
    fontSize: 9,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  // ── Nav bar ──────────────────────────────────
  static const navLabel = TextStyle(
    fontSize: 7,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  // ── Misc ─────────────────────────────────────
  static const sectionTag = TextStyle(
    color: Color(0xFFBFDBFE),
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
  );
  static const heroTitle = TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );
}
