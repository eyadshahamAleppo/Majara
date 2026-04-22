import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ─────────────────────────────────────────────
//  CartItem model
// ─────────────────────────────────────────────
class CartItem {
  final String id;       // Firestore document ID
  final String name;
  final double price;
  final int quantity;
  final String image;
  final String? color;
  final String? size;

  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
    this.color,
    this.size,
  });

  CartItem copyWith({int? quantity}) => CartItem(
        id       : id,
        name     : name,
        price    : price,
        quantity : quantity ?? this.quantity,
        image    : image,
        color    : color,
        size     : size,
      );

  Map<String, dynamic> toMap() => {
        'name'    : name,
        'price'   : price,
        'quantity': quantity,
        'image'   : image,
        'color'   : color,
        'size'    : size,
      };

  factory CartItem.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CartItem(
      id      : doc.id,
      name    : d['name']     as String,
      price   : (d['price'] as num).toDouble(),
      quantity: (d['quantity'] as num).toInt(),
      image   : d['image']    as String,
      color   : d['color']    as String?,
      size    : d['size']     as String?,
    );
  }
}

// ─────────────────────────────────────────────
//  CartService
// ─────────────────────────────────────────────
class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final _auth      = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Null if not logged in
  CollectionReference<Map<String, dynamic>>? get _cartRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid).collection('cart');
  }

  // ── Stream of cart items (real-time) ─────────
  Stream<List<CartItem>> get cartStream {
    final ref = _cartRef;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map(
          (snap) => snap.docs.map(CartItem.fromDoc).toList(),
        );
  }

  // ── Add or increment item ─────────────────────
  Future<void> addItem({
    required String productId,
    required String name,
    required double price,
    required String image,
    String? color,
    String? size,
  }) async {
    final ref = _cartRef;
    if (ref == null) return;

    final doc = ref.doc(productId);
    final snap = await doc.get();

    if (snap.exists) {
      await doc.update({'quantity': FieldValue.increment(1)});
    } else {
      await doc.set(CartItem(
        id      : productId,
        name    : name,
        price   : price,
        quantity: 1,
        image   : image,
        color   : color,
        size    : size,
      ).toMap());
    }
  }

  // ── Update quantity ───────────────────────────
  Future<void> updateQuantity(String itemId, int newQty) async {
    final ref = _cartRef;
    if (ref == null) return;
    if (newQty < 1) {
      await removeItem(itemId);
    } else {
      await ref.doc(itemId).update({'quantity': newQty});
    }
  }

  // ── Remove item ───────────────────────────────
  Future<void> removeItem(String itemId) async {
    await _cartRef?.doc(itemId).delete();
  }

  // ── Clear entire cart ─────────────────────────
  Future<void> clearCart() async {
    final ref = _cartRef;
    if (ref == null) return;
    final snap = await ref.get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
