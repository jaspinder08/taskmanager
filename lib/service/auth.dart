import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> signup(
    String email,
    String password,
    String name,
    String role,
  ) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      // Save user info to Firestore (do not block signup)
      try {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'name': name.trim(),
          'email': email.trim(),
          'role': role.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // Firestore failed but Auth succeeded
        debugPrint('Firestore error: $e');
      }

      return userCredential.user;
    } catch (e) {
      debugPrint('Firestore error: $e');
      ('Signup error: $e');
      return null;
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      return userCredential.user;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    }
  }
}
