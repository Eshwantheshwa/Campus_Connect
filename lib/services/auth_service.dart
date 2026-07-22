import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  late final FirebaseAuth _auth;
  late final FirebaseFirestore _db;
  bool _isTestMode = false;

  // Offline mock state
  final Map<String, Map<String, dynamic>> _mockUsers = {};
  Map<String, dynamic>? _mockCurrentUser;

  AuthService() {
    try {
      _auth = FirebaseAuth.instance;
      _db = FirebaseFirestore.instance;
      _auth.userChanges().listen((_) => notifyListeners());
    } catch (_) {
      _isTestMode = true;
    }
  }

  User? get currentUser {
    if (_isTestMode) {
      if (_mockCurrentUser == null) return null;
      return MockUser(
        uid: _mockCurrentUser!['uid'] as String,
        email: _mockCurrentUser!['email'] as String?,
      );
    }
    return _auth.currentUser;
  }

  /// Sign in with Google.
  /// Returns {'isNewUser': bool} on success, {'error': String} on failure.
  Future<Map<String, dynamic>> signInWithGoogle() async {
    if (_isTestMode) {
      const email = 'google_test@gmail.com';
      final isNew = !_mockUsers.containsKey(email);
      if (isNew) {
        _mockUsers[email] = {
          'uid': 'mock_uid_google',
          'name': 'Google Test User',
          'email': email,
          'studentId': '',
          'department': '',
          'role': 'student',
          'points': 0,
          'eventsAttended': 0,
          'authProvider': 'google',
        };
      }
      _mockCurrentUser = _mockUsers[email];
      notifyListeners();
      return {'isNewUser': isNew};
    }
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // Web: use Firebase popup — no client ID needed in index.html
        final googleProvider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        // Native (Android / iOS / Windows / macOS)
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return {'error': 'Google sign-in was cancelled.'};
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = userCredential.user!;
      final docSnap = await _db.collection('users').doc(user.uid).get();
      final isNewUser = !docSnap.exists;

      if (isNewUser) {
        // Create base document; role/dept will be completed on next screen
        await _db.collection('users').doc(user.uid).set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'photoUrl': user.photoURL ?? '',
          'studentId': '',
          'department': '',
          'role': 'student',
          'points': 0,
          'eventsAttended': 0,
          'authProvider': 'google',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      notifyListeners();
      return {'isNewUser': isNewUser};
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return {'error': 'Sign-in popup was closed.'};
      }
      return {'error': e.message ?? 'Google sign-in failed.'};
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Update role + profile details after first-time Google sign-in
  Future<String?> completeGoogleProfile({
    required String role,
    required String studentId,
    required String department,
  }) async {
    if (_isTestMode) {
      if (_mockCurrentUser != null) {
        _mockCurrentUser!['role'] = role;
        _mockCurrentUser!['studentId'] = studentId;
        _mockCurrentUser!['department'] = department;
      }
      notifyListeners();
      return null;
    }
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 'Not signed in.';
      await _db.collection('users').doc(uid).update({
        'role': role,
        'studentId': studentId,
        'department': department,
      });
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String studentId,
    required String department,
    required String role,
  }) async {
    if (_isTestMode) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (_mockUsers.containsKey(email)) {
        return 'EMAIL_ALREADY_EXISTS';
      }
      final uid = 'mock_uid_${email.hashCode}';
      final userData = {
        'uid': uid,
        'name': name,
        'email': email,
        'studentId': studentId,
        'department': department,
        'role': role,
        'points': 0,
        'eventsAttended': 0,
      };
      _mockUsers[email] = userData;
      _mockCurrentUser = userData;
      notifyListeners();
      return null;
    }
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
        'authProvider': 'email',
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
    if (_isTestMode) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (email == 'test@example.com' && !_mockUsers.containsKey(email)) {
        _mockUsers[email] = {
          'uid': 'mock_uid_test',
          'name': 'Test Student',
          'email': 'test@example.com',
          'studentId': 'CS1023',
          'department': 'Computer Science',
          'role': 'student',
          'points': 320,
          'eventsAttended': 14,
        };
      }
      if (!_mockUsers.containsKey(email)) {
        return 'No account found with this email.';
      }
      _mockCurrentUser = _mockUsers[email];
      notifyListeners();
      return null;
    }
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
    if (_isTestMode) {
      return null;
    }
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
    if (_isTestMode) {
      return _mockCurrentUser;
    }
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
    if (_isTestMode) {
      return _mockCurrentUser?['role'] as String?;
    }
    try {
      final data = await getUserData();
      return data?['role'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    if (_isTestMode) {
      _mockCurrentUser = null;
      notifyListeners();
      return;
    }
    
    // Fire and forget without await, as it can hang indefinitely on Flutter web.
    GoogleSignIn().signOut().catchError((_) => null);
    
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> updateUserData({
    required String name,
    required String studentId,
    required String department,
  }) async {
    if (_isTestMode) {
      if (_mockCurrentUser != null) {
        _mockCurrentUser!['name'] = name;
        _mockCurrentUser!['studentId'] = studentId;
        _mockCurrentUser!['department'] = department;
        final email = _mockCurrentUser!['email'] as String?;
        if (email != null && _mockUsers.containsKey(email)) {
          _mockUsers[email]!['name'] = name;
          _mockUsers[email]!['studentId'] = studentId;
          _mockUsers[email]!['department'] = department;
        }
      }
      notifyListeners();
      return;
    }
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _db.collection('users').doc(uid).update({
          'name': name,
          'studentId': studentId,
          'department': department,
        });
        notifyListeners();
      }
    } catch (_) {}
  }
}

class MockUser implements User {
  @override
  final String uid;
  @override
  final String? email;

  MockUser({required this.uid, this.email});

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}