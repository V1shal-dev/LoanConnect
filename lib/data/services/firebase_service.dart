import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  static CollectionReference get usersCollection => _firestore.collection('users');
  static CollectionReference get contactsCollection => _firestore.collection('contacts');
  static CollectionReference get callsCollection => _firestore.collection('calls');
  static CollectionReference get loanApplicationsCollection => _firestore.collection('loan_applications');
  static CollectionReference get locationsCollection => _firestore.collection('locations');

  // Auth Methods
  static Future<UserCredential> signInWithEmailPassword(
      String email,
      String password,
      ) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  static Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  // Firestore Methods
  static Future<DocumentSnapshot> getDocument(
      String collection,
      String docId,
      ) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  static Future<QuerySnapshot> getCollection(String collection) async {
    return await _firestore.collection(collection).get();
  }

  static Future<void> addDocument(
      String collection,
      Map<String, dynamic> data,
      ) async {
    await _firestore.collection(collection).add(data);
  }

  static Future<void> updateDocument(
      String collection,
      String docId,
      Map<String, dynamic> data,
      ) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  static Future<void> deleteDocument(
      String collection,
      String docId,
      ) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  static Stream<QuerySnapshot> streamCollection(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  static Stream<DocumentSnapshot> streamDocument(
  String collection,
  String docId,) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }
// Query Methods
  static Future<QuerySnapshot> queryCollection(
      String collection, {
        String? field,
        dynamic isEqualTo,
        dynamic isNotEqualTo,
        dynamic isLessThan,
        dynamic isLessThanOrEqualTo,
        dynamic isGreaterThan,
        dynamic isGreaterThanOrEqualTo,
        List<dynamic>? whereIn,
        List<dynamic>? whereNotIn,
        bool? isNull,
        String? orderBy,
        bool descending = false,
        int? limit,
      }) async {
    Query query = _firestore.collection(collection);
    if (field != null) {
      if (isEqualTo != null) {
        query = query.where(field, isEqualTo: isEqualTo);
      }
      if (isNotEqualTo != null) {
        query = query.where(field, isNotEqualTo: isNotEqualTo);
      }
      if (isLessThan != null) {
        query = query.where(field, isLessThan: isLessThan);
      }
      if (isLessThanOrEqualTo != null) {
        query = query.where(field, isLessThanOrEqualTo: isLessThanOrEqualTo);
      }
      if (isGreaterThan != null) {
        query = query.where(field, isGreaterThan: isGreaterThan);
      }
      if (isGreaterThanOrEqualTo != null) {
        query = query.where(field, isGreaterThanOrEqualTo: isGreaterThanOrEqualTo);
      }
      if (whereIn != null) {
        query = query.where(field, whereIn: whereIn);
      }
      if (whereNotIn != null) {
        query = query.where(field, whereNotIn: whereNotIn);
      }
      if (isNull != null) {
        query = query.where(field, isNull: isNull);
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.get();}
// Batch Operations
  static Future<void> batchWrite(
      List<Map<String, dynamic>> operations,
      ) async {
    final batch = _firestore.batch();
    for (var operation in operations) {
      final collection = operation['collection'] as String;
      final docId = operation['docId'] as String?;
      final data = operation['data'] as Map<String, dynamic>;
      final type = operation['type'] as String; // 'set', 'update', 'delete'

      final docRef = docId != null
          ? _firestore.collection(collection).doc(docId)
          : _firestore.collection(collection).doc();

      switch (type) {
        case 'set':
          batch.set(docRef, data);
          break;
        case 'update':
          batch.update(docRef, data);
          break;
        case 'delete':
          batch.delete(docRef);
          break;
      }
    }

    await batch.commit();
  }
}
