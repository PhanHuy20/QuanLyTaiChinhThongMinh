import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreHelper {
  static Stream<List<T>> safeQuery<T>({
    required Query<T> query,
    required T Function(DocumentSnapshot doc) fromFirestore,
    List<T> Function(List<T> items)? sortItems,
  }) {
    return query
        .snapshots()
        .handleError((error) {
          if (kDebugMode) {
            throw 'Lỗi truy vấn Firestore: $error';
          }

          return <T>[];
        })
        .map((snapshot) {
          List<T> items = snapshot.docs.map(fromFirestore).toList();

          if (sortItems != null) {
            items = sortItems(items);
          }

          return items;
        });
  }

  static Future<T?> safeGetDoc<T>({
    required DocumentReference<T> docRef,
    required T Function(DocumentSnapshot doc) fromFirestore,
  }) async {
    try {
      DocumentSnapshot doc = await docRef.get();
      if (doc.exists) {
        return fromFirestore(doc);
      }
      return null;
    } catch (error) {
      if (kDebugMode) {
        throw 'Lỗi truy vấn tài liệu Firestore: $error';
      }
      return null;
    }
  }

  static Future<void> safeSet<T>({
    required DocumentReference<T> docRef,
    required Map<String, dynamic> data,
  }) async {
    try {
      await docRef.set(data as T);
    } catch (error) {
      if (kDebugMode) {
        print('Firestore set document error: $error');
      }
      rethrow;
    }
  }

  static Future<void> safeUpdate<T>({
    required DocumentReference<T> docRef,
    required Map<String, dynamic> data,
  }) async {
    try {
      await docRef.update(data);
    } catch (error) {
      if (kDebugMode) {
        print('Firestore update document error: $error');
      }
      rethrow;
    }
  }

  static Future<void> safeDelete<T>({
    required DocumentReference<T> docRef,
  }) async {
    try {
      await docRef.delete();
    } catch (error) {
      if (kDebugMode) {
        print('Firestore delete document error: $error');
      }
      rethrow;
    }
  }

  static bool isIndexError(dynamic error) {
    return error.toString().contains('index') ||
        error.toString().contains('failed-precondition');
  }

  static String getErrorMessage(dynamic error) {
    if (isIndexError(error)) {
      return 'Cần tạo index trong Firebase Console. Vui lòng liên hệ admin.';
    } else if (error.toString().contains('permission-denied')) {
      return 'Không có quyền truy cập. Vui lòng kiểm tra cấu hình.';
    } else if (error.toString().contains('network')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet.';
    } else {
      return 'Đã xảy ra lỗi: $error';
    }
  }
}
