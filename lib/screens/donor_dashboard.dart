import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'rewards_screen.dart';
import 'dashboard_screen.dart';
import 'add_food_screen.dart';// 📊 ADD THIS

class DonorDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("My Donations"),

        // 🎁 + 📊 BOTH BUTTONS
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddFoodScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.card_giftcard),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RewardsScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.dashboard),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DashboardScreen()),
              );
            },
          ),
        ],
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .where('donorId', isEqualTo: user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return Center(child: Text("No donations yet"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var d = data[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 3,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🍱 Food Name
                      Text(
                        d['foodName'] ?? '',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 5),

                      // 📦 Quantity
                      Text("Quantity: ${d['quantity']}"),

                      // 📊 Status
                      Text(
                        "Status: ${d['status']}",
                        style: TextStyle(
                          color: getStatusColor(d['status']),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 🎨 Status color helper
  Color getStatusColor(String status) {
    switch (status) {
      case 'posted':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'picked':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      default:
        return Colors.black;
    }
  }
}