import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../../models/product_model.dart';

/// Handles all Firestore + Storage operations for marketplace listings.
class ProductService {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  ProductService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _productsRef =>
      _firestore.collection(AppConstants.productsCollection);

  /// Live stream of all products, newest first. Marketplace screen
  /// listens to this so newly posted listings appear instantly.
  Stream<List<ProductModel>> streamProducts() {
    return _productsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ProductModel.fromFirestore).toList());
  }

  Stream<List<ProductModel>> streamMyProducts(String uid) {
    return _productsRef
        .where('sellerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ProductModel.fromFirestore).toList());
  }

  Future<ProductModel?> getProduct(String id) async {
    final doc = await _productsRef.doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }

  /// Uploads each picked image to Firebase Storage under
  /// `product_images/{uid}/{uuid}.jpg` and returns the download URLs
  /// in the same order the images were picked.
  Future<List<String>> uploadImages({
    required String uid,
    required List<XFile> images,
  }) async {
    final urls = <String>[];
    for (final image in images) {
      final bytes = await image.readAsBytes();
      final path =
          '${AppConstants.productImagesPath}/$uid/${const Uuid().v4()}.jpg';
      final ref = _storage.ref().child(path);
      await _uploadBytes(ref, bytes);
      final url = await ref.getDownloadURL();
      urls.add(url);
    }
    return urls;
  }

  Future<void> _uploadBytes(Reference ref, Uint8List bytes) async {
    final task = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    await task;
  }

  Future<String> createProduct(ProductModel product) async {
    final docRef = await _productsRef.add(product.toFirestore());
    return docRef.id;
  }

  Future<void> deleteProduct(String id) async {
    await _productsRef.doc(id).delete();
  }
}
