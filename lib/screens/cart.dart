import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../theme/index.dart';
import '../widgets/floating_stars.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.scaffoldBg,
      body: Stack(
        children: [
          const FloatingStars(),
          SafeArea(
            child: StreamBuilder<List<CartItem>>(
              stream: CartService.instance.cartStream,
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                return Column(
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          // ── Header ───────────────────────────────
                          SliverToBoxAdapter(
                            child: _CartHeader(itemCount: items.length),
                          ),

                          // ── Items list ───────────────────────────
                          if (items.isNotEmpty)
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (ctx, i) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _CartItemCard(item: items[i]),
                                  ),
                                  childCount: items.length,
                                ),
                              ),
                            ),

                          // ── Empty state ──────────────────────────
                          if (items.isEmpty)
                            SliverFillRemaining(
                              child: _EmptyCart(),
                            ),

                          // ── Order summary (always visible) ───────
                          if (items.isNotEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
                                child: _OrderSummary(items: items),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ── Sticky bottom checkout bar ────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: StreamBuilder<List<CartItem>>(
              stream: CartService.instance.cartStream,
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                if (items.isEmpty) return const SizedBox.shrink();
                return _StickyCheckoutBar(items: items);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Header
// ─────────────────────────────────────────────
class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.itemCount});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chevron_left, color: c.textSecondary, size: 22),
                const SizedBox(width: 4),
                Text('Continue Shopping',
                    style: AppTextStyles.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Title row
          Row(
            children: [
              Icon(Icons.shopping_cart_outlined,
                  color: c.textPrimary, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Shopping Cart',
                      style: AppTextStyles.h2.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    '$itemCount ${itemCount == 1 ? 'item' : 'items'} in your cart',
                    style: AppTextStyles.bodyXs.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Cart item card
// ─────────────────────────────────────────────
class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(color: c.navShadow, blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item.image,
              width: 88,
              height: 88,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 88,
                height: 88,
                color: c.surfaceVariant,
                child: Icon(Icons.image_outlined, color: c.iconMuted),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + delete
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: AppTextStyles.label.copyWith(color: c.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _DeleteButton(itemId: item.id),
                  ],
                ),
                const SizedBox(height: 6),

                // Color / size badges
                if (item.color != null || item.size != null)
                  Wrap(
                    spacing: 6,
                    children: [
                      if (item.color != null) _Badge(item.color!),
                      if (item.size != null)  _Badge('Size ${item.size}'),
                    ],
                  ),
                const SizedBox(height: 10),

                // Price + quantity stepper
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                      style: AppTextStyles.label.copyWith(color: c.textPrimary),
                    ),
                    _QuantityStepper(item: item),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Delete button ─────────────────────────────
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.itemId});
  final String itemId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: () => CartService.instance.removeItem(itemId),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: c.errorBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.delete_outline, size: 16, color: c.error),
      ),
    );
  }
}

// ── Badge (color / size) ──────────────────────
class _Badge extends StatelessWidget {
  const _Badge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: AppTextStyles.bodyXs.copyWith(color: c.textSecondary)),
    );
  }
}

// ── Quantity stepper ──────────────────────────
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: Icons.remove,
            onTap: () => CartService.instance
                .updateQuantity(item.id, item.quantity - 1),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSm.copyWith(color: c.textPrimary),
            ),
          ),
          _StepBtn(
            icon: Icons.add,
            onTap: () => CartService.instance
                .updateQuantity(item.id, item.quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c.inputBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: c.textSecondary),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Order summary card
// ─────────────────────────────────────────────
class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.items});
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final subtotal = items.fold(0.0, (s, i) => s + i.price * i.quantity);
    final shipping  = subtotal >= 100 ? 0.0 : 9.99;
    final total     = subtotal + shipping;
    final remaining = 100 - subtotal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(color: c.navShadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Summary',
              style: AppTextStyles.label.copyWith(color: c.textPrimary)),
          const SizedBox(height: 16),

          // Subtotal
          _SummaryRow(
            label: 'Subtotal',
            value: '\$${subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),

          // Shipping
          _SummaryRow(
            label: 'Shipping',
            value: shipping == 0 ? 'FREE' : '\$${shipping.toStringAsFixed(2)}',
            valueColor: shipping == 0 ? Colors.green : null,
          ),

          // Free shipping hint
          if (subtotal < 100 && subtotal > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_offer_outlined,
                      size: 14, color: c.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Add \$${remaining.toStringAsFixed(2)} more for free shipping',
                    style: AppTextStyles.bodyXs.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          Divider(color: c.divider),
          const SizedBox(height: 12),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: AppTextStyles.label.copyWith(color: c.textPrimary)),
              Text('\$${total.toStringAsFixed(2)}',
                  style: AppTextStyles.label.copyWith(color: c.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySm.copyWith(color: c.textSecondary)),
        Text(
          value,
          style: AppTextStyles.bodySm.copyWith(
            color: valueColor ?? c.textPrimary,
            fontWeight: valueColor != null ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Empty state
// ─────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 72, color: c.iconMuted),
            const SizedBox(height: 16),
            Text('Your cart is empty',
                style: AppTextStyles.label.copyWith(color: c.textPrimary)),
            const SizedBox(height: 6),
            Text(
              'Add some items from our galaxy collection',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Sticky bottom checkout bar
// ─────────────────────────────────────────────
class _StickyCheckoutBar extends StatelessWidget {
  const _StickyCheckoutBar({required this.items});
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final c        = context.colors;
    final subtotal = items.fold(0.0, (s, i) => s + i.price * i.quantity);
    final shipping  = subtotal >= 100 ? 0.0 : 9.99;
    final total     = subtotal + shipping;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20, 12, 20,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: c.border)),
        boxShadow: [
          BoxShadow(
            color: c.navShadow,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Total info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shipping == 0 ? 'Total · Free shipping' : 'Total',
                  style: AppTextStyles.bodyXs.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: AppTextStyles.label.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),

          // Checkout button
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: navigate to checkout screen
              },
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: const Text('Checkout', style: AppTextStyles.button),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
