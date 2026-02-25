import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get user => _auth.currentUser;

  /// Sign up (stores a Firestore user doc under the auth UID).
  /// context is optional so callers that don't pass it won't break.
  Future<void> signUp(
    String email,
    String password,
    String role, [
    BuildContext? context,
  ]) async {
    try {
      // create user in Firebase Auth
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = userCred.user!.uid;
      final emailNormalized = email.trim();
      final roleNormalized = role.trim().toLowerCase(); // store lower-case for consistency

      // save user doc under uid
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': emailNormalized,
        'role': roleNormalized,
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ signUp: created user doc for uid=$uid role=$roleNormalized');

      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully ✅')),
        );

        // navigate based on role (use 'employee' token so it's tolerant)
        if (roleNormalized.contains('employee')) {
          Navigator.pushReplacementNamed(context, '/hospitalForm');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }

      notifyListeners();
    } on FirebaseAuthException catch (e) {
      debugPrint('⚠️ signUp FirebaseAuthException: ${e.code} / ${e.message}');
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Signup failed')),
        );
      }
    } catch (e) {
      debugPrint('⚠️ signUp unexpected error: $e');
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Signup failed: $e')),
        );
      }
    }
  }

  /// Sign in. This is robust: if the Firestore doc at UID doesn't exist it:
  /// 1) tries to find a doc by email and migrates it to doc(uid) (merge),
  /// 2) if none found, creates a minimal doc with role = 'user'.
  /// After that it navigates based on role.
  Future<void> login(
    String email,
    String password, [
    BuildContext? context,
  ]) async {
    try {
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
        debugPrint('⚠️ login: no users/$uid doc — trying query by email');
        // fallback: search by email (maybe doc was created with a different id earlier)
        final q = await _firestore
            .collection('users')
            .where('email', isEqualTo: authEmail)
            .limit(1)
            .get();

        if (q.docs.isNotEmpty) {
          data = q.docs.first.data();
          debugPrint('📄 login: found users doc by email (id=${q.docs.first.id}), migrating to users/$uid');

          // Migrate / copy to users/{uid} (merge to avoid overwriting)
          await _firestore.collection('users').doc(uid).set({
            ...data,
            'uid': uid,
          }, SetOptions(merge: true));
        } else {
          // Nothing found — create a minimal user doc so the app can proceed
          debugPrint('ℹ️ login: no user doc found by email — creating minimal doc for uid');
          final defaultRole = 'user';
          data = {
            'uid': uid,
            'email': authEmail,
            'role': defaultRole,
            'createdAt': FieldValue.serverTimestamp(),
          };
          await _firestore.collection('users').doc(uid).set(data);
        }
      }

      // Now we have `data` (guaranteed). Normalize role and decide navigation.
      final roleRaw = (data?['role'] ?? 'user').toString();
      final role = roleRaw.trim().toLowerCase();
      debugPrint('🔹 login: role = $role');

      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful 🎉')),
        );

        if (role.contains('employee')) {
          Navigator.pushReplacementNamed(context, '/hospitalForm');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }

      notifyListeners();
    } on FirebaseAuthException catch (e) {
      debugPrint('⚠️ login FirebaseAuthException: ${e.code} / ${e.message}');
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Login failed')),
        );
      }
    } catch (e) {
      debugPrint('⚠️ login unexpected error: $e');
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    }
  }

  /// signOut — context optional (safe to call without context)
  Future<void> signOut([BuildContext? context]) async {
    try {
      await _auth.signOut();
      notifyListeners();
      // if caller provided context, navigate to auth/login screen
      if (context != null) {
        // ensure you have a route '/auth' or adjust to the correct route in your app
        Navigator.pushReplacementNamed(context, '/auth');
      }
    } catch (e) {
      debugPrint('⚠️ signOut error: $e');
    }
  }
}
