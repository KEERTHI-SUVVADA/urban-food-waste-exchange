import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications 🔔"),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return Center(child: Text("No notifications"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var n = data[index].data();

              return ListTile(
                leading: Icon(Icons.notifications, color: Colors.green),
                title: Text(n['title']),
                subtitle: Text(n['message']),
              );
            },
          );
        },
      ),
    );
  }
}