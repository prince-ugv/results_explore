import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _authCollection = 'admin_auth';
  
  /// Initialize default admin credentials if they don't exist
  static Future<void> initializeDefaultCredentials() async {
    try {
      print('Checking if admin credentials exist...');
      
      final snapshot = await _firestore.collection(_authCollection).get();
      
      if (snapshot.docs.isEmpty) {
        print('No admin credentials found. Creating default admin...');
        
        await _firestore.collection(_authCollection).doc('admin').set({
          'username': 'Oxanonymous',
          'password': 'Azinkian1\$',
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
        
        print('Default admin credentials created successfully');
      } else {
        print('Admin credentials already exist');
      }
    } catch (e) {
      print('Error initializing admin credentials: $e');
    }
  }
  
  /// Verify admin login credentials
  static Future<bool> verifyAdminLogin(String username, String password) async {
    try {
      print('Verifying admin login for username: $username');
      
      final querySnapshot = await _firestore
          .collection(_authCollection)
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password)
          .where('isActive', isEqualTo: true)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        print('Admin login successful');
        return true;
      } else {
        print('Admin login failed - invalid credentials');
        return false;
      }
    } catch (e) {
      print('Error verifying admin login: $e');
      return false;
    }
  }
  
  /// Update admin password
  static Future<bool> updateAdminPassword(String username, String newPassword) async {
    try {
      print('Updating admin password for username: $username');
      
      final querySnapshot = await _firestore
          .collection(_authCollection)
          .where('username', isEqualTo: username)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        await _firestore.collection(_authCollection).doc(docId).update({
          'password': newPassword,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('Admin password updated successfully');
        return true;
      } else {
        print('Admin not found');
        return false;
      }
    } catch (e) {
      print('Error updating admin password: $e');
      return false;
    }
  }
  
  /// Add new admin user
  static Future<bool> addAdminUser(String username, String password) async {
    try {
      print('Adding new admin user: $username');
      
      // Check if username already exists
      final existingUser = await _firestore
          .collection(_authCollection)
          .where('username', isEqualTo: username)
          .get();
      
      if (existingUser.docs.isNotEmpty) {
        print('Username already exists');
        return false;
      }
      
      await _firestore.collection(_authCollection).add({
        'username': username,
        'password': password,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
      
      print('New admin user added successfully');
      return true;
    } catch (e) {
      print('Error adding admin user: $e');
      return false;
    }
  }
}
