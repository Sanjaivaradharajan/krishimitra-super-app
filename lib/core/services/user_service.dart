import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';
import '../../models/user_model.dart';

/// Handles all Firestore reads/writes for the `users` collection.
class UserService {
  final FirebaseFirestore _firestore;

  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(AppConstants.usersCollection);

  /// Creates the initial profile document right after signup.
  Future<void> createUserProfile(UserModel user) {
    return _usersRef.doc(user.uid).set(user.toFirestore());
  }

  /// Fetches a single user's profile. Returns null if it doesn't exist
  /// (e.g. auth account created but Firestore write failed/was interrupted).
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) {
    return _usersRef.doc(uid).update(data);
  }

  /// Live stream of a user's profile — useful for screens that should
  /// reflect profile edits immediately without a manual refresh.
  Stream<UserModel?> watchUserProfile(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }
}
