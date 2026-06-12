import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AuthService() {
    _auth.userChanges().listen((_) => notifyListeners());
  }

  User? get currentUser => _auth.currentUser;

  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String studentId,
    required String department,
    required String role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'studentId': studentId,
        'department': department,
        'role': role,
        'points': 0,
        'eventsAttended': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'EMAIL_ALREADY_EXISTS';
      }
      if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      }
      if (e.code == 'weak-password') {
        return 'Password is too weak. Use at least 6 characters.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No account found with this email.';
      }
      if (e.code == 'wrong-password') {
        return 'Incorrect password. Please try again.';
      }
      if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      }
      if (e.code == 'invalid-credential') {
        return 'Invalid email or password. Please try again.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No account found with that email.';
      }
      if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (_) {
      return null;
    }
  }

  Future<String?> getUserRole() async {
    try {
      final data = await getUserData();
      return data?['role'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }
}