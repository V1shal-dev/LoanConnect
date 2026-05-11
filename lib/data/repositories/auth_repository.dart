import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password (DYNAMIC - Auto-creates user doc)
  Future<UserModel?> signIn(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;

        // Check if user document exists
        final userDoc = await _firestore.collection('users').doc(userId).get();

        UserModel userData;

        if (!userDoc.exists) {
          // AUTO-CREATE user document if it doesn't exist
          print('🔄 User document not found. Creating dynamically...');

          userData = UserModel(
            id: userId,
            email: email,
            name: _extractNameFromEmail(email),
            phone: '',
            role: _determineRoleFromEmail(email),
            createdAt: DateTime.now(),
          );

          // Save to Firestore
          await _firestore.collection('users').doc(userId).set(userData.toMap());
          print('✅ User document created successfully!');
        } else {
          // User document exists, load it
          userData = UserModel.fromFirestore(userDoc);
          print('✅ User document loaded from Firestore');
        }

        // Save to local storage
        await _saveUserLocally(userData);

        return userData;
      }
      return null;
    } catch (e) {
      print('❌ Login Error: ${e.toString()}');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Extract name from email (admin@example.com → Admin)
  String _extractNameFromEmail(String email) {
    final username = email.split('@')[0];

    // Capitalize first letter
    if (username.isNotEmpty) {
      return username[0].toUpperCase() + username.substring(1);
    }

    return 'User';
  }

  // Determine role from email (admin@... → admin, else → employee)
  String _determineRoleFromEmail(String email) {
    final lowercaseEmail = email.toLowerCase();

    if (lowercaseEmail.contains('admin')) {
      return 'admin';
    }

    return 'employee';
  }

  // Create new user (Admin creating employee) - DYNAMIC
  Future<UserModel?> createUser({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      // Create auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;

        // Create user document in Firestore (DYNAMIC)
        final user = UserModel(
          id: userId,
          email: email,
          name: name,
          phone: phone,
          role: role,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(userId).set(user.toMap());

        print('✅ New user created: $email ($role)');

        return user;
      }
      return null;
    } catch (e) {
      print('❌ User Creation Error: ${e.toString()}');
      throw Exception('User creation failed: ${e.toString()}');
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        return UserModel.fromFirestore(userDoc);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user: ${e.toString()}');
    }
  }

  // Update user - DYNAMIC
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ User updated: $userId');
    } catch (e) {
      throw Exception('Error updating user: ${e.toString()}');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to: $email');
    } catch (e) {
      throw Exception('Password reset failed: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ User signed out successfully');
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return _auth.currentUser != null;
  }

  // Get locally saved user
  Future<UserModel?> getLocalUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId != null && _auth.currentUser != null) {
        // Fetch fresh data from Firestore
        return await getUserById(userId);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save user locally
  Future<void> _saveUserLocally(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', user.id ?? '');
      await prefs.setString('email', user.email);
      await prefs.setString('name', user.name);
      await prefs.setString('phone', user.phone);
      await prefs.setString('role', user.role);
      print('✅ User saved locally');
    } catch (e) {
      print('⚠️ Error saving user locally: $e');
    }
  }

  // Get all employees (for admin) - DYNAMIC
  Future<List<UserModel>> getAllEmployees() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'employee')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error getting employees: ${e.toString()}');
    }
  }

  // Delete employee (soft delete)
  Future<void> deleteEmployee(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Employee deactivated: $userId');
    } catch (e) {
      throw Exception('Error deleting employee: ${e.toString()}');
    }
  }

  // Reactivate employee
  Future<void> reactivateEmployee(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Employee reactivated: $userId');
    } catch (e) {
      throw Exception('Error reactivating employee: ${e.toString()}');
    }
  }
}