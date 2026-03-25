import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_screen.dart';
import 'volunteer_screen.dart';
import 'notification_screen.dart';

class NgoHomeScreen extends StatelessWidget {

  // 🔥 SMART MATCHING FUNCTION
  bool isRecommended(Map<String, dynamic> item) {
    String quantity = item['quantity'].toString().toLowerCase();

    if (quantity.contains('kg')) return true;

    int number =
        int.tryParse(RegExp(r'\d+').stringMatch(quantity) ?? '') ?? 0;

    return number >= 20;
  }

  void updateStatus(String id, String status) {
    FirebaseFirestore.instance.collection('donations').doc(id).update({
      'status': status,
    });
  }

  void acceptDonation(String id, BuildContext context) {
    TextEditingController volunteerController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Assign Volunteer"),
          content: TextField(
            controller: volunteerController,
            decoration: InputDecoration(
              hintText: "Enter volunteer name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                String volunteerName = volunteerController.text.trim();

                if (volunteerName.isEmpty) return;

                await FirebaseFirestore.instance
                    .collection('donations')
                    .doc(id)
                    .update({
                  'status': 'accepted',
                  'volunteer': volunteerName,
                });

                Navigator.pop(context);
              },
              child: Text("Assign"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("NGO Dashboard"),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationScreen()),
              );
            },
          ),
        ],
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return Center(child: Text("No donations available"));
          }

          // 🔥 SORT: Recommended first
          data.sort((a, b) {
            var aData = a.data() as Map<String, dynamic>;
            var bData = b.data() as Map<String, dynamic>;

            bool aRec = isRecommended(aData);
            bool bRec = isRecommended(bData);

            if (aRec && !bRec) return -1;
            if (!aRec && bRec) return 1;

            return 0;
          });

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var d = data[index];
              var item = d.data() as Map<String, dynamic>;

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

                      // ⭐ RECOMMENDED BADGE
                      if (isRecommended(item))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text(
                            "⭐ Recommended",
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      if (item['imageUrl'] != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            item['imageUrl'],
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),

                      // 🍱 Food Name
                      Text(
                        item['foodName'] ?? '',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 5),

                      // 📦 Quantity
                      Text("Quantity: ${item['quantity']}"),
                      if (item.containsKey('expiry') &&
                          item['expiry'] != null &&
                          item['expiry'] != "")
                        Text(
                          "Expiry: ${item['expiry']} ⏰",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (item['expiry'].toString().contains('1') ||
                          item['expiry'].toString().contains('2'))
                        Text(
                          "⚠ Urgent",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      // 📊 Status
                      Text("Status: ${item['status']}"),

                      // 🚚 Volunteer
                      if (item.containsKey('volunteer') &&
                          item['volunteer'] != null &&
                          item['volunteer'] != "")
                        Text(
                          "Volunteer: ${item['volunteer']}",
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                      SizedBox(height: 10),

                      // 🔘 Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (item['status'] == 'posted')
                            ElevatedButton(
                              onPressed: () =>
                                  acceptDonation(d.id, context),
                              child: Text("Accept"),
                            ),

                          if (item['status'] == 'accepted')
                            ElevatedButton(
                              onPressed: () =>
                                  updateStatus(d.id, 'picked'),
                              child: Text("Picked"),
                            ),

                          if (item['status'] == 'picked')
                            ElevatedButton(
                              onPressed: () =>
                                  updateStatus(d.id, 'delivered'),
                              child: Text("Delivered"),
                            ),
                        ],
                      )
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
}