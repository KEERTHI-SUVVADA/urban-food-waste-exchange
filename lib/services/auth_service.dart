import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔥 SIGN UP (UPDATED)
  Future<String?> signUp(
      String email, String password, String role, String name) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 🔥 Store extra user data
      await _firestore.collection('users').doc(userCred.user!.uid).set({
        'email': email,
        'role': role,
        'name': name, // ✅ NEW
        'points': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔥 LOGIN
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔥 GET CURRENT USER DATA (VERY USEFUL)
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      DocumentSnapshot doc =
      await _firestore.collection('users').doc(user.uid).get();

      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      print("Error fetching user data: $e");
      return null;
    }
  }

  // 🔥 LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}