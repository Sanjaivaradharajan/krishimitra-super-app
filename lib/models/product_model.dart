import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single marketplace listing stored in the `products`
/// Firestore collection.
class ProductModel {
  final String id;
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final String name;
  final String category;
  final double price;
  final double quantity;
  final String unit;
  final String description;
  final String location;
  final List<String> imageUrls;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.description,
    required this.location,
    required this.imageUrls,
    required this.createdAt,
  });

  String get primaryImageUrl => imageUrls.isNotEmpty ? imageUrls.first : '';

  factory ProductModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ProductModel(
      id: doc.id,
      sellerId: (data['sellerId'] as String?) ?? '',
      sellerName: (data['sellerName'] as String?) ?? '',
      sellerPhone: (data['sellerPhone'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Other',
      price: ((data['price'] as num?) ?? 0).toDouble(),
      quantity: ((data['quantity'] as num?) ?? 0).toDouble(),
      unit: (data['unit'] as String?) ?? 'kg',
      description: (data['description'] as String?) ?? '',
      location: (data['location'] as String?) ?? '',
      imageUrls: (data['imageUrls'] as List<dynamic>?)?.cast<String>() ?? const [],
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhone': sellerPhone,
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'description': description,
      'location': location,
      'imageUrls': imageUrls,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
