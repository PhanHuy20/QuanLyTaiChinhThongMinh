import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_constants.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createUserDocument(UserModel userModel) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw 'User not authenticated';
      }

      await Future.delayed(const Duration(milliseconds: 1000));

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userModel.id)
          .set(userModel.toFirestore());
    } catch (e) {
      await Future.delayed(const Duration(seconds: 2));
      try {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(userModel.id)
            .set(userModel.toFirestore());
      } catch (retryError) {
        throw 'Không thể tạo tài liệu người dùng: $retryError';
      }
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateUserData(UserModel userModel) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userModel.id)
          .update(userModel.toFirestore());
    } catch (e) {
      throw 'Không thể cập nhật thông tin người dùng: $e';
    }
  }

  Future<bool> userDocumentExists(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  Future<void> ensureUserDocument(UserModel userModel) async {
    try {
      bool exists = await userDocumentExists(userModel.id);
      if (!exists) {
        await createUserDocument(userModel);
      }
    } catch (e) {
      throw 'Không thể đảm bảo tài liệu người dùng: $e';
    }
  }
}
