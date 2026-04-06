import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  bool _isLoading = false;
  String? _userRole;

  // Getters
  User? get user => _auth.currentUser;
  bool get isLoading => _isLoading;
  String? get userRole => _userRole;

  AuthProvider() {
    // Listen to auth state changes
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _fetchUserRole(user.uid);
      } else {
        _userRole = null;
        notifyListeners();
      }
    });
  }

  /// Fetch user role from Firestore
  Future<void> _fetchUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        _userRole = data?['role'] ?? 'User';
        // Capitalize first letter for display
        if (_userRole == 'employee' || _userRole == 'hospital employee') {
          _userRole = 'Hospital Employee';
        } else if (_userRole == 'user') {
          _userRole = 'User';
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching user role: $e');
      _userRole = 'User';
      notifyListeners();
    }
  }

  /// Reset password - sends password reset email
  Future<bool> resetPassword(String email, BuildContext context) async {
    try {
      _setLoading(true);
      await _auth.sendPasswordResetEmail(email: email.trim());
      _setLoading(false);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent! Check your inbox.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      String message = 'Failed to send reset email';
      
      if (e.code == 'user-not-found') {
        message = 'No account found with this email address';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address';
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    } catch (e) {
      _setLoading(false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Sign up (stores a Firestore user doc under the auth UID)
  Future<void> signUp(
    String email,
    String password,
    String role, [
    BuildContext? context,
  ]) async {
    try {
      _setLoading(true);
      
      // create user in Firebase Auth
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = userCred.user!.uid;
      final emailNormalized = email.trim();
      final roleNormalized = role.trim().toLowerCase();

      // save user doc under uid
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': emailNormalized,
        'role': roleNormalized,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Set user role
      _userRole = role;
      
      debugPrint('✅ signUp: created user doc for uid=$uid role=$roleNormalized');
      _setLoading(false);

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully ✅')),
        );

        // navigate based on role
        if (roleNormalized.contains('employee')) {
          Navigator.pushReplacementNamed(context, '/hospitalForm');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }

      notifyListeners();
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      debugPrint('⚠️ signUp FirebaseAuthException: ${e.code} / ${e.message}');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Signup failed')),
        );
      }
    } catch (e) {
      _setLoading(false);
      debugPrint('⚠️ signUp unexpected error: $e');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Signup failed: $e')),
        );
      }
    }
  }

  /// Sign in with robust Firestore document handling
  Future<void> login(
    String email,
    String password, [
    BuildContext? context,
  ]) async {
    try {
      _setLoading(true);
      
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCred.user!.uid;
      final authEmail = userCred.user!.email ?? email.trim();

      debugPrint('🔐 login: signed in uid=$uid email=$authEmail');

      // Try to get doc at users/{uid}
      DocumentSnapshot<Map<String, dynamic>> doc =
          await _firestore.collection('users').doc(uid).get();

      Map<String, dynamic>? data;
      if (doc.exists) {
        data = doc.data();
        debugPrint('📄 login: found users/$uid doc');
      } else {
        debugPrint('⚠️ login: no users/$uid doc — querying by email');
        // fallback: search by email
        final q = await _firestore
            .collection('users')
            .where('email', isEqualTo: authEmail)
            .limit(1)
            .get();

        if (q.docs.isNotEmpty) {
          data = q.docs.first.data();
          debugPrint('📄 login: found users doc by email, migrating to users/$uid');

          // Migrate / copy to users/{uid}
          await _firestore.collection('users').doc(uid).set({
            ...data,
            'uid': uid,
          }, SetOptions(merge: true));
        } else {
          // Nothing found — create a minimal user doc
          debugPrint('ℹ️ login: no user doc found — creating minimal doc for uid');
          final defaultRole = 'User';
          data = {
            'uid': uid,
            'email': authEmail,
            'role': defaultRole,
            'createdAt': FieldValue.serverTimestamp(),
          };
          await _firestore.collection('users').doc(uid).set(data);
        }
      }

      // Set user role
      final roleRaw = (data?['role'] ?? 'User').toString();
      _userRole = roleRaw;
      
      debugPrint('🔹 login: role = $_userRole');
      _setLoading(false);

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful 🎉')),
        );

        if (roleRaw.toLowerCase().contains('employee')) {
          Navigator.pushReplacementNamed(context, '/hospitalForm');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }

      notifyListeners();
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      debugPrint('⚠️ login FirebaseAuthException: ${e.code} / ${e.message}');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Login failed')),
        );
      }
    } catch (e) {
      _setLoading(false);
      debugPrint('⚠️ login unexpected error: $e');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    }
  }

  /// Sign out
  Future<void> signOut([BuildContext? context]) async {
    try {
      _setLoading(true);
      await _auth.signOut();
      _userRole = null;
      _setLoading(false);
      notifyListeners();
      
      if (context != null && context.mounted) {
        // Navigate to auth screen
        Navigator.pushReplacementNamed(context, '/auth');
      }
    } catch (e) {
      _setLoading(false);
      debugPrint('⚠️ signOut error: $e');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    }
  }
}