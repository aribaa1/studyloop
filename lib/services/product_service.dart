import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');

  CollectionReference<Map<String, dynamic>> get _favs =>
      _db.collection('users').doc(uid).collection('favourites');

  // All ads, newest first.
  Stream<List<Product>> allProducts() {
    return _products
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Product.fromDoc(d)).toList());
  }

  // Only the logged-in user's ads (sorted here to avoid needing an index).
  Stream<List<Product>> myProducts() {
    return _products.where('sellerId', isEqualTo: uid).snapshots().map((s) {
      final list = s.docs.map((d) => Product.fromDoc(d)).toList();
      list.sort((a, b) {
        final ad = a.createdAt;
        final bd = b.createdAt;
        if (ad == null && bd == null) return 0;
        if (ad == null) return -1;
        if (bd == null) return 1;
        return bd.compareTo(ad);
      });
      return list;
    });
  }

  Future<Map<String, dynamic>> currentUserProfile() async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data() ?? <String, dynamic>{};
  }

  Future<void> addProduct({
    required String title,
    required double price,
    required String category,
    required String condition,
    required String description,
    required String semester,
    required String imageBase64,
    required String contactNumber,
  }) async {
    final profile = await currentUserProfile();
    await _products.add({
      'title': title,
      'price': price,
      'category': category,
      'condition': condition,
      'description': description,
      'semester': semester,
      'imageBase64': imageBase64,
      'contactNumber': contactNumber,
      'sellerId': uid,
      'sellerName': profile['name'] ?? '',
      'university': profile['university'] ?? '',
      'sellerDepartment': profile['department'] ?? '',
      'status': 'available',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) {
    return _products.doc(id).update(data);
  }

  Future<void> deleteProduct(String id) => _products.doc(id).delete();

  Future<void> setSold(String id, bool sold) {
    return _products.doc(id).update({'status': sold ? 'sold' : 'available'});
  }

  // Favourites
  Stream<Set<String>> favouriteIds() {
    return _favs.snapshots().map((s) => s.docs.map((d) => d.id).toSet());
  }

  Future<void> toggleFavourite(String productId, bool currentlyFav) async {
    if (currentlyFav) {
      await _favs.doc(productId).delete();
    } else {
      await _favs.doc(productId).set({
        'productId': productId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
