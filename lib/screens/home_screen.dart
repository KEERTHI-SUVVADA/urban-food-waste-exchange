import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'add_food_screen.dart';
import 'ngo_home_screen.dart';
import 'donor_dashboard.dart';

class HomeScreen extends StatelessWidget {
  Future<String> getRole() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc['role'];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getRole(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        String role = snapshot.data as String;

        if (role == "donor") {
          return DonorDashboard(); // 🔥 FIX
        } else {
          return NgoHomeScreen();
        }
      },
    );
  }
}