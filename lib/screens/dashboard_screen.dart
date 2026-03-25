import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalDonations = 0;
  int deliveredDonations = 0;
  int totalMeals = 0;
  int totalQuantity = 0;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  void loadStats() async {
    final snapshot =
    await FirebaseFirestore.instance.collection('donations').get();

    int donations = snapshot.docs.length;
    int delivered = 0;
    int meals = 0;
    int quantity = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data();

      if (data['status'] == 'delivered') {
        delivered++;
      }

      // simple meal estimate (1 quantity = 5 meals)
      int qty = int.tryParse(data['quantity'].toString()) ?? 1;
      meals += qty * 5;
      quantity += qty;
    }

    setState(() {
      totalDonations = donations;
      deliveredDonations = delivered;
      totalMeals = meals;
      totalQuantity = quantity;
    });
  }

  Widget buildCard(String title, int value, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Colors.green),
            SizedBox(height: 10),
            Text(
              value.toString(),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Impact Dashboard 📊"),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            buildCard("Total Donations", totalDonations, Icons.fastfood),
            buildCard("Meals Saved", totalMeals, Icons.restaurant),
            buildCard("Delivered", deliveredDonations, Icons.check_circle),
            buildCard("Food Quantity", totalQuantity, Icons.scale),
          ],
        ),
      ),
    );
  }
}