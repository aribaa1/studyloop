import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String title;
  final double price;
  final String category; // Books or Notes
  final String condition; // New or Used
  final String description;
  final String semester;
  final String imageBase64;
  final String contactNumber;
  final String sellerId;
  final String sellerName;
  final String university;
  final String sellerDepartment;
  final String status; // available or sold
  final DateTime? createdAt;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.condition,
    required this.description,
    required this.semester,
    required this.imageBase64,
    required this.contactNumber,
    required this.sellerId,
    required this.sellerName,
    required this.university,
    required this.sellerDepartment,
    required this.status,
    required this.createdAt,
  });

  bool get isSold => status == 'sold';

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Product(
      id: doc.id,
      title: (d['title'] ?? '') as String,
      price: ((d['price'] ?? 0) as num).toDouble(),
      category: (d['category'] ?? 'Books') as String,
      condition: (d['condition'] ?? 'Used') as String,
      description: (d['description'] ?? '') as String,
      semester: (d['semester'] ?? '') as String,
      imageBase64: (d['imageBase64'] ?? '') as String,
      contactNumber: (d['contactNumber'] ?? '') as String,
      sellerId: (d['sellerId'] ?? '') as String,
      sellerName: (d['sellerName'] ?? '') as String,
      university: (d['university'] ?? '') as String,
      sellerDepartment: (d['sellerDepartment'] ?? '') as String,
      status: (d['status'] ?? 'available') as String,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
