import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:taskmanager/admin_dashboard.dart';
import 'package:taskmanager/constants/colors.dart';
import 'package:taskmanager/login.dart';
import 'package:taskmanager/manager_dashboard.dart';
import 'package:taskmanager/user_dashboard.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  User? user;
  String? role;
  String? name;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (mounted) {
        setState(() {
          role = doc.data()?['role'];
          name = doc.data()?['name'];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          role = 'user';
        });
      }
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(color: AppColors.background),
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    return _buildRoleBasedUI();
  }

  Widget _buildRoleBasedUI() {
    switch (role) {
      case 'admin':
        return AdminDashboard(name: name);
      case 'manager':
        return ManagerDashboard(name: name);
      case 'user':
      default:
        return UserDashboard(name: name);
    }
  }
}
